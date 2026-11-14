import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/profile/domain/entities/driver_public_profile.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/presentation/widgets/ride_status_banner.dart';

import '../../../../helpers/pump_localized.dart';
import '../../../profile/profile_fixtures.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    RideStatus status = RideStatus.driverArrived,
    DriverPublicProfile? profile = sampleDriverPublicProfile,
    Duration? eta,
    bool locationUnavailable = false,
    bool dark = false,
    double textScale = 1,
  }) => tester.pumpLocalized(
    Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: RideStatusBanner(
          status: status,
          pickupName: 'Centaurus Mall',
          profile: profile,
          eta: eta,
          locationUnavailable: locationUnavailable,
        ),
      ),
    ),
    dark: dark,
    textScale: textScale,
  );

  testWidgets('arrived names the driver and the car to look for', (
    tester,
  ) async {
    await pump(tester, eta: const Duration(minutes: 3));

    expect(find.text('Bilal Raza has arrived'), findsOneWidget);
    expect(find.text('Look for a white Cultus'), findsOneWidget);
    expect(find.text('min'), findsNothing);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
  });

  testWidgets('arrived without a card falls back to a plain message', (
    tester,
  ) async {
    await pump(tester, profile: null);

    expect(find.text('Your driver has arrived'), findsOneWidget);
    expect(find.text('Meet at Centaurus Mall'), findsOneWidget);
  });

  testWidgets('arrived ignores a failed location', (tester) async {
    await pump(tester, locationUnavailable: true);

    expect(find.text('Live location unavailable'), findsNothing);
    expect(find.text('Look for a white Cultus'), findsOneWidget);
  });

  testWidgets('on the way keeps the title, meeting point and minutes', (
    tester,
  ) async {
    await pump(
      tester,
      status: RideStatus.driverArriving,
      eta: const Duration(minutes: 2, seconds: 10),
    );

    expect(find.text('Driver is on the way'), findsOneWidget);
    expect(find.text('Meet at Centaurus Mall'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsNothing);
  });

  testWidgets('the live announcement leaves out the minutes', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(
      tester,
      status: RideStatus.driverArriving,
      eta: const Duration(minutes: 3),
    );

    final live = tester.getSemantics(
      find.bySemanticsLabel(RegExp('on the way')),
    );
    expect(live.label, 'Driver is on the way. Meet at Centaurus Mall');
    expect(live.flagsCollection.isLiveRegion, isTrue);
    final eta = tester.getSemantics(
      find.bySemanticsLabel('Arriving in 3 minutes'),
    );
    expect(eta.flagsCollection.isLiveRegion, isFalse);
    handle.dispose();
  });

  for (final (eta, shown) in [
    (Duration.zero, '1'),
    (const Duration(seconds: 20), '1'),
    (const Duration(seconds: 60), '1'),
    (const Duration(seconds: 61), '2'),
  ]) {
    testWidgets('an eta of $eta shows $shown min', (tester) async {
      await pump(tester, status: RideStatus.driverArriving, eta: eta);
      expect(find.text(shown), findsOneWidget);
    });
  }

  for (final dark in [false, true]) {
    testWidgets('arrived has no overflow at 1.3 text, dark=$dark', (
      tester,
    ) async {
      await pump(tester, dark: dark, textScale: 1.3);
      expect(tester.takeException(), isNull);
    });
  }
}
