import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/error/auth_error_codes.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/storage/secure_storage_service.dart';
import 'package:rydr/features/auth/data/datasources/simulated_auth_remote_data_source.dart';

import '../../../../helpers/fake_clock.dart';
import '../../../../helpers/fake_secure_storage.dart';

void main() {
  const phone = '+923001234567';
  const key = SecureStorageKeys.simulatedAuthSession;

  late FakeSecureStorage storage;
  late FakeClock clock;

  SimulatedAuthRemoteDataSource create() => SimulatedAuthRemoteDataSource(
    secureStorage: storage,
    clock: clock,
    latency: Duration.zero,
  );

  Matcher authError(String code) =>
      isA<AuthException>().having((e) => e.code, 'code', code);

  setUp(() {
    storage = FakeSecureStorage();
    clock = FakeClock();
  });

  test('sendOtp returns a challenge with the demo code', () async {
    final challenge = await create().sendOtp(phone);

    expect(challenge.demoCode, SimulatedAuthRemoteDataSource.demoCode);
    expect(challenge.verificationId, isNotEmpty);
  });

  test('sendOtp rejects a malformed number', () async {
    expect(
      create().sendOtp('0300'),
      throwsA(authError(AuthErrorCodes.invalidPhoneNumber)),
    );
  });

  test('send + verify persists the session and emits the user', () async {
    final source = create();
    final emitted = <String?>[];
    final sub = source.authStateChanges().listen(
      (u) => emitted.add(u?.phoneNumber),
    );
    await Future<void>.delayed(Duration.zero);

    final challenge = await source.sendOtp(phone);
    final user = await source.verifyOtp(
      verificationId: challenge.verificationId,
      code: '123456',
    );
    await Future<void>.delayed(Duration.zero);

    expect(user.phoneNumber, phone);
    expect(storage.values[key], isNotNull);
    expect(emitted, [null, phone]);
    await sub.cancel();
  });

  test('uid is deterministic per number', () async {
    Future<String> uid() async {
      final source = create();
      final c = await source.sendOtp(phone);
      return (await source.verifyOtp(
        verificationId: c.verificationId,
        code: '123456',
      )).uid;
    }

    expect(await uid(), await uid());
  });

  test('a new instance restores the saved user first', () async {
    final first = create();
    final c = await first.sendOtp(phone);
    await first.verifyOtp(verificationId: c.verificationId, code: '123456');

    final restored = await create().authStateChanges().first;

    expect(restored?.phoneNumber, phone);
  });

  test('no session emits null first', () async {
    expect(await create().authStateChanges().first, isNull);
  });

  test('corrupt session emits null and deletes the key', () async {
    storage.values[key] = '{not json';

    expect(await create().authStateChanges().first, isNull);
    expect(storage.values.containsKey(key), isFalse);
  });

  test('wrongly shaped session emits null and deletes the key', () async {
    storage.values[key] = '[1,2]';

    expect(await create().authStateChanges().first, isNull);
    expect(storage.values.containsKey(key), isFalse);
  });

  test('wrong code gives invalidCode, the 5th gives tooManyRequests', () async {
    final source = create();
    final c = await source.sendOtp(phone);

    for (var i = 0; i < 4; i++) {
      await expectLater(
        source.verifyOtp(verificationId: c.verificationId, code: '000000'),
        throwsA(authError(AuthErrorCodes.invalidCode)),
      );
    }
    await expectLater(
      source.verifyOtp(verificationId: c.verificationId, code: '000000'),
      throwsA(authError(AuthErrorCodes.tooManyRequests)),
    );
    await expectLater(
      source.verifyOtp(verificationId: c.verificationId, code: '123456'),
      throwsA(authError(AuthErrorCodes.tooManyRequests)),
    );
  });

  test('a new challenge resets the attempts', () async {
    final source = create();
    var c = await source.sendOtp(phone);
    for (var i = 0; i < 5; i++) {
      await source
          .verifyOtp(verificationId: c.verificationId, code: '000000')
          .then((_) {}, onError: (_) {});
    }
    c = await source.sendOtp(phone);

    final user = await source.verifyOtp(
      verificationId: c.verificationId,
      code: '123456',
    );

    expect(user.phoneNumber, phone);
  });

  test('expired code gives sessionExpired', () async {
    final source = create();
    final c = await source.sendOtp(phone);
    clock.advance(
      SimulatedAuthRemoteDataSource.codeTtl + const Duration(seconds: 1),
    );

    expect(
      source.verifyOtp(verificationId: c.verificationId, code: '123456'),
      throwsA(authError(AuthErrorCodes.sessionExpired)),
    );
  });

  test('unknown id and no challenge give sessionExpired', () async {
    final source = create();
    await expectLater(
      source.verifyOtp(verificationId: 'x', code: '123456'),
      throwsA(authError(AuthErrorCodes.sessionExpired)),
    );
    await source.sendOtp(phone);
    await expectLater(
      source.verifyOtp(verificationId: 'x', code: '123456'),
      throwsA(authError(AuthErrorCodes.sessionExpired)),
    );
  });

  test('signOut emits null and deletes the key', () async {
    final source = create();
    final c = await source.sendOtp(phone);
    await source.verifyOtp(verificationId: c.verificationId, code: '123456');
    final emitted = <String?>[];
    final sub = source.authStateChanges().listen(
      (u) => emitted.add(u?.phoneNumber),
    );
    await Future<void>.delayed(Duration.zero);

    await source.signOut();
    await Future<void>.delayed(Duration.zero);

    expect(storage.values.containsKey(key), isFalse);
    expect(emitted, [phone, null]);
    await sub.cancel();
  });

  test('a failed first read emits an error, then later sign-ins', () async {
    storage.readError = const CacheException();
    final source = create();
    final events = <Object?>[];
    final sub = source.authStateChanges().listen(
      (u) => events.add(u?.phoneNumber),
      onError: events.add,
    );
    await Future<void>.delayed(Duration.zero);

    final c = await source.sendOtp(phone);
    await source.verifyOtp(verificationId: c.verificationId, code: '123456');
    await Future<void>.delayed(Duration.zero);

    expect(events, [isA<CacheException>(), phone]);
    await sub.cancel();
  });

  test('a failed load is retried by the next subscriber', () async {
    final first = create();
    final c = await first.sendOtp(phone);
    await first.verifyOtp(verificationId: c.verificationId, code: '123456');

    storage
      ..readError = const CacheException()
      ..readCount = 0;
    final source = create();
    await expectLater(
      source.authStateChanges().first,
      throwsA(isA<CacheException>()),
    );

    storage.readError = null;
    final restored = await source.authStateChanges().first;

    expect(restored?.phoneNumber, phone);
    expect(storage.readCount, 2);
  });

  test('concurrent subscribers share a single storage read', () async {
    final gate = Completer<void>();
    storage.readGate = gate.future;
    final source = create();
    final first = source.authStateChanges().first;
    final second = source.authStateChanges().first;
    await Future<void>.delayed(Duration.zero);

    gate.complete();
    await Future.wait([first, second]);

    expect(storage.readCount, 1);
  });

  test('a sign-in during the load wins over the stale read', () async {
    final gate = Completer<void>();
    storage.readGate = gate.future;
    final source = create();
    final emitted = <String?>[];
    final sub = source.authStateChanges().listen(
      (u) => emitted.add(u?.phoneNumber),
    );
    await Future<void>.delayed(Duration.zero);

    final c = await source.sendOtp(phone);
    await source.verifyOtp(verificationId: c.verificationId, code: '123456');
    gate.complete();
    await Future<void>.delayed(Duration.zero);

    expect(emitted, [phone]);
    expect((await source.authStateChanges().first)?.phoneNumber, phone);
    await sub.cancel();
  });

  test('onDispose closes the stream', () async {
    final source = create();
    final done = source.authStateChanges().toList();
    await Future<void>.delayed(Duration.zero);

    await source.onDispose();

    expect(await done, [null]);
  });
}
