import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/features/profile/data/models/driver_public_profile_model.dart';

import '../../profile_fixtures.dart';

void main() {
  final model = DriverPublicProfileModel.fromEntity(sampleDriverPublicProfile);

  test('toEntity round-trips the entity', () {
    expect(model.toEntity(), sampleDriverPublicProfile);
  });

  test('fromMap round-trips toMap', () {
    final parsed = DriverPublicProfileModel.fromMap(
      sampleDriverPublicProfile.id,
      model.toMap(),
    );
    expect(parsed.toEntity(), sampleDriverPublicProfile);
  });

  test('fromMap accepts a missing rating, photo and phone', () {
    final parsed = DriverPublicProfileModel.fromMap('d', {
      ...model.toMap()
        ..remove('rating')
        ..remove('photoUrl')
        ..remove('phone'),
    });
    expect(parsed.rating, isNull);
    expect(parsed.photoUrl, isNull);
    expect(parsed.phone, isNull);
  });

  test('fromMap treats a blank phone as no phone and trims the rest', () {
    for (final blank in ['', '   ']) {
      final parsed = DriverPublicProfileModel.fromMap('d', {
        ...model.toMap(),
        'phone': blank,
      });
      expect(parsed.phone, isNull);
    }
    final padded = DriverPublicProfileModel.fromMap('d', {
      ...model.toMap(),
      'phone': ' +920000000000 ',
    });
    expect(padded.phone, '+920000000000');
  });

  test('fromMap rejects malformed documents', () {
    for (final bad in <Map<String, Object?>>[
      {...model.toMap(), 'name': 3},
      {...model.toMap(), 'rideType': 'rocket'},
      {...model.toMap(), 'vehicle': null},
      {...model.toMap(), 'rating': 'high'},
    ]) {
      expect(
        () => DriverPublicProfileModel.fromMap('d', bad),
        throwsA(isA<ServerException>()),
      );
    }
  });

  test('toString hides the personal fields', () {
    expect(model.toString(), isNot(contains('Bilal')));
    expect(sampleDriverPublicProfile.toString(), isNot(contains('AKD')));
  });
}
