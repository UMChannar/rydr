import 'package:rydr/features/auth/domain/entities/country.dart';

abstract final class Countries {
  static const pakistan = Country(
    isoCode: 'PK',
    dialCode: '+92',
    minLength: 10,
    maxLength: 10,
    exampleNumber: '3001234567',
  );
  static const india = Country(
    isoCode: 'IN',
    dialCode: '+91',
    minLength: 10,
    maxLength: 10,
    exampleNumber: '9876543210',
  );
  static const uae = Country(
    isoCode: 'AE',
    dialCode: '+971',
    minLength: 9,
    maxLength: 9,
    exampleNumber: '501234567',
  );
  static const saudiArabia = Country(
    isoCode: 'SA',
    dialCode: '+966',
    minLength: 9,
    maxLength: 9,
    exampleNumber: '512345678',
  );
  static const unitedKingdom = Country(
    isoCode: 'GB',
    dialCode: '+44',
    minLength: 10,
    maxLength: 10,
    exampleNumber: '7400123456',
  );
  static const unitedStates = Country(
    isoCode: 'US',
    dialCode: '+1',
    minLength: 10,
    maxLength: 10,
    exampleNumber: '2015550123',
  );

  static const all = [
    pakistan,
    india,
    uae,
    saudiArabia,
    unitedKingdom,
    unitedStates,
  ];

  static const defaultCountry = pakistan;
}
