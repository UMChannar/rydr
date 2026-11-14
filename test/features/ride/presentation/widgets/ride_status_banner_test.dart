import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/profile/domain/entities/driver_public_profile.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/features/ride/presentation/widgets/ride_status_banner.dart';
import 'package:rydr/features/ride/presentation/widgets/sos_button.dart';

import '../../../../helpers/pump_localized.dart';
import '../../../profile/profile_fixtures.dart';

void main() {
  final greenDot = find.byWidgetPredicate(
    (widget) =>
        widget is DecoratedBox &&
        widget.decoration is BoxDecoration &&
        (widget.decoration as BoxDecoration).shape == BoxShape.circle,
  );

  Future<void> pump(
    WidgetTester tester, {
    RideStatus status = RideStatus.driverArrived,
    DriverPublicProfile? profile = sampleDriverPublicProfile,
    Duration? eta,
    bool locationUnavailable = false,
    VoidCallback? onSos,
    bool dark = false,
    double textScale = 1,
  }) => tester.pumpLocalized(
    Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: RideStatusBanner(
          status: status,
          pickupName: 'Centaurus Mall',
          dropoffName: 'Faisal Mosque',
          profile: profile,
          eta: eta,
          locationUnavailable: locationUnavailable,
          onSos: onSos,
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

  testWidgets('trip in progress shows a green dot and the drop-off', (
    tester,
  ) async {
    await pump(
      tester,
      status: RideStatus.inProgress,
      eta: const Duration(minutes: 3),
    );

    expect(find.text('Trip in progress'), findsOneWidget);
    expect(find.text('Faisal Mosque'), findsOneWidget);
    expect(find.text('min'), findsNothing);
    expect(find.byIcon(Icons.check_circle), findsNothing);
    expect(greenDot, findsOneWidget);
  });

  testWidgets('trip in progress says when the position is lost', (
    tester,
  ) async {
    await pump(
      tester,
      status: RideStatus.inProgress,
      locationUnavailable: true,
    );

    expect(find.text('Trip in progress'), findsOneWidget);
    expect(find.text('Live location unavailable'), findsOneWidget);
    expect(find.text('Faisal Mosque'), findsNothing);
  });

  testWidgets('completed says so with a tick and ignores a lost position', (
    tester,
  ) async {
    await pump(
      tester,
      status: RideStatus.completed,
      eta: const Duration(minutes: 3),
      locationUnavailable: true,
    );

    expect(find.text('Trip completed'), findsOneWidget);
    expect(find.text('Faisal Mosque'), findsOneWidget);
    expect(find.text('Live location unavailable'), findsNothing);
    expect(find.text('min'), findsNothing);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(greenDot, findsNothing);
  });

  testWidgets('the trip announcement is the title and drop-off', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pump(tester, status: RideStatus.inProgress);

    final live = tester.getSemantics(
      find.bySemanticsLabel('Trip in progress. Faisal Mosque'),
    );
    expect(live.flagsCollection.isLiveRegion, isTrue);
    handle.dispose();
  });

  for (final status in [RideStatus.inProgress, RideStatus.completed]) {
    for (final dark in [false, true]) {
      testWidgets('$status has no overflow at 1.3 text, dark=$dark', (
        tester,
      ) async {
        await pump(tester, status: status, dark: dark, textScale: 1.3);
        expect(tester.takeException(), isNull);
      });
    }
  }

  for (final dark in [false, true]) {
    testWidgets('arrived has no overflow at 1.3 text, dark=$dark', (
      tester,
    ) async {
      await pump(tester, dark: dark, textScale: 1.3);
      expect(tester.takeException(), isNull);
    });
  }

  group('SOS', () {
    for (final status in RideStatus.values) {
      testWidgets(
        '$status ${status == RideStatus.inProgress ? 'shows' : 'hides'} SOS',
        (
          tester,
        ) async {
          await pump(tester, status: status, onSos: () {});

          expect(
            find.text('SOS'),
            status == RideStatus.inProgress ? findsOneWidget : findsNothing,
          );
        },
      );
    }

    testWidgets('is hidden during the trip when no handler is given', (
      tester,
    ) async {
      await pump(tester, status: RideStatus.inProgress);

      expect(find.text('SOS'), findsNothing);
    });

    testWidgets('tapping it calls the handler', (tester) async {
      var taps = 0;
      await pump(tester, status: RideStatus.inProgress, onSos: () => taps++);

      await tester.tap(find.text('SOS'));

      expect(taps, 1);
    });

    testWidgets('has a tooltip with the number and a 48dp target', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pump(tester, status: RideStatus.inProgress, onSos: () {});

      expect(find.byTooltip('Call emergency services (15)'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Call emergency services (15)'),
        findsOneWidget,
      );
      final size = tester.getSize(find.byType(SosButton));
      expect(size.height, greaterThanOrEqualTo(AppSizes.tapTarget));
      expect(size.width, greaterThanOrEqualTo(AppSizes.tapTarget));
      handle.dispose();
    });

    testWidgets('the live announcement stays the title and drop-off', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pump(tester, status: RideStatus.inProgress, onSos: () {});

      final live = tester.getSemantics(
        find.bySemanticsLabel('Trip in progress. Faisal Mosque'),
      );
      expect(live.label, 'Trip in progress. Faisal Mosque');
      expect(live.flagsCollection.isLiveRegion, isTrue);
      handle.dispose();
    });

    for (final dark in [false, true]) {
      testWidgets('stays within two title lines at 1.3 text, dark=$dark', (
        tester,
      ) async {
        await pump(
          tester,
          status: RideStatus.inProgress,
          onSos: () {},
          dark: dark,
          textScale: 1.3,
        );

        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(find.byType(RideStatusBanner)).height,
          lessThan(150),
        );
      });
    }
  });
}
