import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/features/ride/presentation/widgets/trip_action_tile.dart';
import 'package:rydr/features/ride/presentation/widgets/trip_actions_row.dart';

import '../../../../helpers/pump_localized.dart';
import '../trip_actions_test_helpers.dart';

void main() {
  late MockTripActionsCubit cubit;

  setUp(() => cubit = stubTripActionsCubit());

  Future<void> pump(
    WidgetTester tester, {
    String? phone = '+920000000000',
    String? shareLabel,
    String? shareText,
    bool dark = false,
    double textScale = 1,
  }) => tester.pumpLocalized(
    withTripActions(
      cubit,
      Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: TripActionsRow(
            phone: phone,
            shareLabel: shareLabel,
            shareText: shareText,
          ),
        ),
      ),
    ),
    dark: dark,
    textScale: textScale,
  );

  testWidgets('Call is disabled with a tooltip when there is no phone', (
    tester,
  ) async {
    await pump(tester, phone: null);

    expect(find.byTooltip('Phone number unavailable'), findsOneWidget);
    await tester.tap(find.text('Call'));
    await tester.pump();
    verifyNever(() => cubit.callDriver(any()));
    final node = tester.getSemantics(
      find.bySemanticsLabel('Call. Phone number unavailable'),
    );
    expect(node, isNot(isSemantics(isEnabled: true)));
    expect(node, isSemantics(isButton: true, hasEnabledState: true));
  });

  testWidgets('Call is disabled with a tooltip when the phone is blank', (
    tester,
  ) async {
    await pump(tester, phone: '   ');

    expect(find.byTooltip('Phone number unavailable'), findsOneWidget);
    await tester.tap(find.text('Call'));
    await tester.pump();
    verifyNever(() => cubit.callDriver(any()));
  });

  testWidgets('Call dials the number through the cubit', (tester) async {
    await pump(tester);

    await tester.tap(find.text('Call'));
    await tester.pump();

    verify(() => cubit.callDriver('+920000000000')).called(1);
  });

  testWidgets('Message says chat is coming and starts nothing', (
    tester,
  ) async {
    await pump(tester);

    await tester.tap(find.text('Message'));
    await tester.pump();

    expect(find.text('Chat is coming in the next update'), findsOneWidget);
    verifyNever(() => cubit.callDriver(any()));
    verifyNever(() => cubit.share(any()));
  });

  testWidgets('Share sends the given text through the cubit', (tester) async {
    await pump(tester, shareLabel: 'Share trip', shareText: 'the text');

    await tester.tap(find.text('Share trip'));
    await tester.pump();

    verify(() => cubit.share('the text')).called(1);
  });

  testWidgets('without share text there is no Share tile', (tester) async {
    await pump(tester);

    expect(find.byType(TripActionTile), findsNWidgets(2));
    expect(find.byIcon(Icons.ios_share), findsNothing);
  });

  for (final dark in [false, true]) {
    testWidgets('three tiles fit at 360dp, 1.3 text, 48dp, dark=$dark', (
      tester,
    ) async {
      await pump(
        tester,
        shareLabel: 'Share live trip',
        shareText: 'x',
        dark: dark,
        textScale: 1.3,
      );

      expect(tester.takeException(), isNull);
      for (final tile in tester.widgetList<TripActionTile>(
        find.byType(TripActionTile),
      )) {
        final size = tester.getSize(find.byWidget(tile));
        expect(size.height, greaterThanOrEqualTo(AppSizes.tripActionTile));
        expect(size.width, greaterThanOrEqualTo(AppSizes.tapTarget));
      }
    });
  }
}
