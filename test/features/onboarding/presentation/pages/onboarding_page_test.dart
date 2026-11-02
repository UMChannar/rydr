import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/di/injection.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/router/routes.dart';
import 'package:rydr/core/theme/app_theme.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/onboarding/domain/usecases/complete_onboarding.dart';
import 'package:rydr/features/onboarding/presentation/bloc/onboarding_cubit.dart';
import 'package:rydr/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:rydr/l10n/app_localizations.dart';

import '../../../../helpers/pump_localized.dart';

class _MockCompleteOnboarding extends Mock implements CompleteOnboarding {}

void main() {
  late _MockCompleteOnboarding completeOnboarding;

  setUp(() async {
    completeOnboarding = _MockCompleteOnboarding();
    when(
      () => completeOnboarding(const NoParams()),
    ).thenAnswer((_) async => const Ok(null));
    await sl.reset();
    sl.registerFactory(
      () => OnboardingCubit(completeOnboarding: completeOnboarding),
    );
  });

  tearDown(() => sl.reset());

  Future<void> pumpRouted(WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const OnboardingPage()),
        GoRoute(
          path: Routes.phoneEntry,
          builder: (_, _) => const Text('phone screen'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
  }

  Future<void> goToLastSlide(WidgetTester tester) async {
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
  }

  testWidgets('Next advances the slide and the indicator', (tester) async {
    await pumpRouted(tester);

    expect(find.text('Book a ride in three taps.'), findsOneWidget);
    expect(find.bySemanticsLabel('Slide 1 of 3'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Track every turn, live.'), findsOneWidget);
    expect(find.bySemanticsLabel('Slide 2 of 3'), findsOneWidget);
  });

  testWidgets('swiping advances the slide', (tester) async {
    await pumpRouted(tester);

    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Slide 2 of 3'), findsOneWidget);
  });

  testWidgets('the last slide shows Get started and hides Skip', (
    tester,
  ) async {
    await pumpRouted(tester);
    expect(find.bySemanticsLabel('Skip'), findsOneWidget);

    await goToLastSlide(tester);

    expect(find.text('Get started'), findsOneWidget);
    expect(find.text('Next'), findsNothing);
    expect(find.bySemanticsLabel('Slide 3 of 3'), findsOneWidget);
    final fade = find.ancestor(
      of: find.text('Skip'),
      matching: find.byType(AnimatedOpacity),
    );
    expect(tester.widget<AnimatedOpacity>(fade).opacity, 0);

    await tester.tap(find.text('Skip'), warnIfMissed: false);
    await tester.pump();
    verifyNever(() => completeOnboarding(const NoParams()));
  });

  testWidgets('Skip completes onboarding', (tester) async {
    await pumpRouted(tester);

    await tester.tap(find.text('Skip'));
    await tester.pump();

    verify(() => completeOnboarding(const NoParams())).called(1);
  });

  testWidgets('Get started completes onboarding', (tester) async {
    await pumpRouted(tester);
    await goToLastSlide(tester);

    await tester.tap(find.text('Get started'));
    await tester.pump();

    verify(() => completeOnboarding(const NoParams())).called(1);
  });

  testWidgets('completion navigates to the phone screen', (tester) async {
    await pumpRouted(tester);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('phone screen'), findsOneWidget);
  });

  testWidgets('a failure shows a snackbar and stays on the page', (
    tester,
  ) async {
    when(
      () => completeOnboarding(const NoParams()),
    ).thenAnswer((_) async => const Err(CacheFailure()));
    await pumpRouted(tester);

    await tester.tap(find.text('Skip'));
    await tester.pump();
    await tester.pump();

    expect(find.text(const CacheFailure().message), findsOneWidget);
    expect(find.text('Book a ride in three taps.'), findsOneWidget);
  });

  for (final dark in [false, true]) {
    testWidgets('lays out without overflow at 360dp, text 1.3, dark=$dark', (
      tester,
    ) async {
      await tester.pumpLocalized(
        const OnboardingPage(),
        dark: dark,
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
