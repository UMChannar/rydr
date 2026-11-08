import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/features/booking/domain/entities/pickup_source.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_state.dart';
import 'package:rydr/features/rider_home/presentation/widgets/trip_camera.dart';

import '../../../booking/booking_fixtures.dart';

void main() {
  group('padding', () {
    test('adds a margin to the controls and the sheet', () {
      final padding = TripCamera.padding(
        mapHeight: 800,
        topOverlay: 80,
        sheetHeight: 280,
      );

      expect(padding.top, 80 + AppSpacing.sm);
      expect(padding.bottom, 280 + AppSpacing.md);
      expect(padding.left, AppSpacing.xxl);
      expect(padding.right, AppSpacing.xxl);
    });

    test('shrinks both sides in proportion to keep a share for the route', () {
      final padding = TripCamera.padding(
        mapHeight: 500,
        topOverlay: 100,
        sheetHeight: 400,
      );

      final limit = 500 * (1 - AppSizes.fitMinRouteShare);
      expect(padding.top + padding.bottom, closeTo(limit, 0.001));
      expect(
        padding.top / padding.bottom,
        closeTo((100 + AppSpacing.sm) / (400 + AppSpacing.md), 0.001),
      );
    });
  });

  group('pinsMoved', () {
    const base = BookingState(dropoff: centaurus);

    test('a new drop-off moves the pins', () {
      expect(
        TripCamera.pinsMoved(base, base.copyWith(dropoff: faisalMosque)),
        isTrue,
      );
    });

    test('a pickup that follows GPS does not', () {
      expect(
        TripCamera.pinsMoved(base, base.copyWith(pickup: faisalMosque)),
        isFalse,
      );
    });

    test('a chosen pickup that changes does', () {
      final chosen = base.copyWith(
        pickup: centaurus,
        pickupSource: PickupSource.chosen,
      );

      expect(
        TripCamera.pinsMoved(chosen, chosen.copyWith(pickup: faisalMosque)),
        isTrue,
      );
    });
  });
}
