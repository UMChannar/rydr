import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/network/connectivity_service.dart';

class _MockConnectivity extends Mock implements Connectivity {}

void main() {
  late _MockConnectivity connectivity;
  late ConnectivityPlusService service;

  setUp(() {
    connectivity = _MockConnectivity();
    service = ConnectivityPlusService(connectivity);
  });

  Future<bool> onlineFor(List<ConnectivityResult> results) {
    when(() => connectivity.checkConnectivity())
        .thenAnswer((_) async => results);
    return service.isOnline;
  }

  test('none is offline', () async {
    expect(await onlineFor([ConnectivityResult.none]), isFalse);
  });

  test('wifi is online', () async {
    expect(await onlineFor([ConnectivityResult.wifi]), isTrue);
  });

  test('none plus mobile is online', () async {
    expect(
      await onlineFor([ConnectivityResult.none, ConnectivityResult.mobile]),
      isTrue,
    );
  });

  test('status stream is distinct', () async {
    when(() => connectivity.onConnectivityChanged).thenAnswer(
      (_) => Stream.fromIterable([
        [ConnectivityResult.wifi],
        [ConnectivityResult.mobile],
        [ConnectivityResult.none],
        [ConnectivityResult.none],
      ]),
    );

    expect(await service.onStatusChanged.toList(), [true, false]);
  });
}
