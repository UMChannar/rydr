import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/rider_home/presentation/bloc/location_state.dart';

void main() {
  const point = Coordinates(1, 2);

  test('screenMode table', () {
    final table = <(LocationState, LocationScreenMode)>[
      (const LocationState(), LocationScreenMode.loading),
      (
        const LocationState(status: LocationStatus.checking),
        LocationScreenMode.loading,
      ),
      (
        const LocationState(status: LocationStatus.failure),
        LocationScreenMode.failure,
      ),
      (
        const LocationState(status: LocationStatus.granted),
        LocationScreenMode.map,
      ),
      (
        const LocationState(status: LocationStatus.denied),
        LocationScreenMode.askPermission,
      ),
      (
        const LocationState(status: LocationStatus.deniedForever),
        LocationScreenMode.permissionBlocked,
      ),
      (
        const LocationState(status: LocationStatus.serviceDisabled),
        LocationScreenMode.servicesOff,
      ),
      (
        const LocationState(
          status: LocationStatus.denied,
          promptDismissed: true,
        ),
        LocationScreenMode.map,
      ),
      (
        const LocationState(
          status: LocationStatus.serviceDisabled,
          promptDismissed: true,
        ),
        LocationScreenMode.map,
      ),
      (
        const LocationState(
          status: LocationStatus.failure,
          promptDismissed: true,
        ),
        LocationScreenMode.failure,
      ),
    ];
    for (final (state, mode) in table) {
      expect(state.screenMode, mode, reason: '$state');
    }
  });

  test('showFindingLocation only while granted without a fix', () {
    expect(
      const LocationState(status: LocationStatus.granted).showFindingLocation,
      isTrue,
    );
    expect(
      const LocationState(
        status: LocationStatus.granted,
        position: point,
      ).showFindingLocation,
      isFalse,
    );
    expect(const LocationState().showFindingLocation, isFalse);
  });

  test('showLocationOff for denied, denied forever and services off', () {
    for (final status in LocationStatus.values) {
      final expected =
          status == LocationStatus.denied ||
          status == LocationStatus.deniedForever ||
          status == LocationStatus.serviceDisabled;
      expect(LocationState(status: status).showLocationOff, expected);
    }
  });

  test('hasFix and anchor follow the position', () {
    expect(const LocationState().hasFix, isFalse);
    const withFix = LocationState(position: point);
    expect(withFix.hasFix, isTrue);
    expect(withFix.anchor, point);
  });

  test('copyWith clears failures when omitted and the position on request', () {
    const state = LocationState(position: point);
    expect(state.copyWith(clearPosition: true).position, isNull);
    expect(state.copyWith().position, point);
  });
}
