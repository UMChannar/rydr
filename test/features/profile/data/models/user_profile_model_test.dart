import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/profile/data/models/user_profile_model.dart';
import 'package:rydr/features/profile/domain/entities/user_profile.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';

import '../../profile_fixtures.dart';

void main() {
  test('round trips through a map', () {
    final model = UserProfileModel.fromEntity(testProfileDriver);

    final back = UserProfileModel.fromMap(model.toMap());

    expect(back.toEntity(), testProfileDriver);
  });

  test('a complete driver round trips through a map', () {
    final model = UserProfileModel.fromEntity(completeDriverProfile);

    final back = UserProfileModel.fromMap(model.toMap());

    expect(back.toEntity(), completeDriverProfile);
    expect(model.toMap(), {
      'uid': 'uid-1',
      'role': 'driver',
      'name': 'Imran Khalid',
      'email': null,
      'photoUrl': null,
      'driver': {
        'cnic': '61101-4829173-5',
        'licenceNumber': 'ICT-2019-88214',
        'rideType': 'economy',
        'vehicle': {
          'make': 'Toyota',
          'model': 'Corolla',
          'color': 'white',
          'plate': 'LEB 4821',
        },
      },
    });
  });

  test('a rider with email and photo round trips', () {
    const profile = UserProfile(
      uid: 'uid-1',
      role: UserRole.rider,
      name: 'Sara',
      email: 'sara@example.com',
      photoUrl: 'sara.jpg',
    );

    final back = UserProfileModel.fromMap(
      UserProfileModel.fromEntity(profile).toMap(),
    );

    expect(back.toEntity(), profile);
  });

  test('a legacy map with only uid and role reads', () {
    final model = UserProfileModel.fromMap({'uid': 'u', 'role': 'rider'});

    expect(model.toEntity(), const UserProfile(uid: 'u', role: UserRole.rider));
  });

  test('wrong-typed name, email and photo read as null', () {
    final model = UserProfileModel.fromMap({
      'uid': 'u',
      'name': 5,
      'email': true,
      'photoUrl': <String>[],
    });

    expect(model.name, isNull);
    expect(model.email, isNull);
    expect(model.photoUrl, isNull);
  });

  group('damaged driver details read as null', () {
    final good = UserProfileModel.fromEntity(completeDriverProfile).toMap();
    Map<String, dynamic> driverWith(void Function(Map<String, dynamic>) edit) {
      final map = Map<String, dynamic>.of(good);
      final driver = Map<String, dynamic>.of(
        good['driver'] as Map<String, dynamic>,
      );
      driver['vehicle'] = Map<String, dynamic>.of(
        driver['vehicle'] as Map<String, dynamic>,
      );
      edit(driver);
      map['driver'] = driver;
      return map;
    }

    final cases = <String, Map<String, dynamic>>{
      'not a map': {...good, 'driver': 'oops'},
      'missing cnic': driverWith((d) => d.remove('cnic')),
      'unknown ride type': driverWith((d) => d['rideType'] = 'limo'),
      'unknown colour': driverWith(
        (d) => (d['vehicle'] as Map<String, dynamic>)['color'] = 'pink',
      ),
      'wrong-typed plate': driverWith(
        (d) => (d['vehicle'] as Map<String, dynamic>)['plate'] = 7,
      ),
      'missing vehicle': driverWith((d) => d.remove('vehicle')),
    };
    cases.forEach((label, map) {
      test(label, () {
        final model = UserProfileModel.fromMap(map);

        expect(model.driver, isNull);
        expect(model.name, 'Imran Khalid');
      });
    });
  });

  test('a missing role reads as null', () {
    expect(UserProfileModel.fromMap({'uid': 'u'}).role, isNull);
  });

  test('an unknown role reads as null', () {
    expect(
      UserProfileModel.fromMap({'uid': 'u', 'role': 'admin'}).role,
      isNull,
    );
  });

  test('a known role is parsed', () {
    expect(
      UserProfileModel.fromMap({'uid': 'u', 'role': 'rider'}).role,
      UserRole.rider,
    );
  });

  test('a missing uid throws FormatException', () {
    expect(
      () => UserProfileModel.fromMap({'role': 'rider'}),
      throwsFormatException,
    );
  });

  test('a profile without a role serializes a null role', () {
    expect(
      UserProfileModel.fromEntity(testProfileNoRole).toMap()['role'],
      null,
    );
  });
}
