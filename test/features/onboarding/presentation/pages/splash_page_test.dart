import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/features/onboarding/presentation/pages/splash_page.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_bloc.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_event.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_state.dart';

import '../../../../helpers/pump_localized.dart';

class _MockUserProfileBloc extends MockBloc<UserProfileEvent, UserProfileState>
    implements UserProfileBloc {}

void main() {
  late _MockUserProfileBloc bloc;

  setUpAll(() => registerFallbackValue(const UserProfileRetryRequested()));
  setUp(() => bloc = _MockUserProfileBloc());

  Future<void> pump(
    WidgetTester tester,
    UserProfileState state, {
    bool dark = false,
    double textScale = 1,
  }) {
    when(() => bloc.state).thenReturn(state);
    return tester.pumpLocalized(
      BlocProvider<UserProfileBloc>.value(
        value: bloc,
        child: const SplashPage(),
      ),
      dark: dark,
      textScale: textScale,
    );
  }

  testWidgets('shows the logo and tagline while loading', (tester) async {
    await pump(
      tester,
      const UserProfileState(status: UserProfileStatus.loading, uid: 'u'),
    );
    await tester.pumpAndSettle();

    expect(find.text('rydr'), findsOneWidget);
    expect(find.text('Your city, on demand.'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('a failure shows its message and a retry that re-requests', (
    tester,
  ) async {
    await pump(
      tester,
      const UserProfileState(
        status: UserProfileStatus.failure,
        uid: 'u',
        failure: CacheFailure(),
      ),
    );

    expect(find.text(const CacheFailure().message), findsOneWidget);
    expect(find.text('Your city, on demand.'), findsNothing);

    await tester.tap(find.text('Try again'));

    verify(
      () => bloc.add(any(that: isA<UserProfileRetryRequested>())),
    ).called(1);
  });

  for (final dark in [false, true]) {
    testWidgets('lays out without overflow at text 1.3, dark=$dark', (
      tester,
    ) async {
      await pump(
        tester,
        const UserProfileState(
          status: UserProfileStatus.failure,
          uid: 'u',
          failure: CacheFailure(),
        ),
        dark: dark,
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);

      await pump(tester, const UserProfileState(), dark: dark, textScale: 1.3);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
