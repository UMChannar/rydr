import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/auth/domain/entities/countries.dart';
import 'package:rydr/features/auth/domain/entities/phone_number.dart';

void main() {
  test('e164 joins dial code and national number', () {
    const number = PhoneNumber(
      country: Countries.pakistan,
      nationalNumber: '3001234567',
    );

    expect(number.e164, '+923001234567');
  });

  test('formatted groups digits 3-3-rest', () {
    const number = PhoneNumber(
      country: Countries.pakistan,
      nationalNumber: '3001234567',
    );
    const nine = PhoneNumber(
      country: Countries.uae,
      nationalNumber: '501234567',
    );

    expect(number.formatted, '+92 300 123 4567');
    expect(nine.formatted, '+971 501 234 567');
  });

  test('formatted is plain below 7 digits', () {
    const number = PhoneNumber(
      country: Countries.pakistan,
      nationalNumber: '300123',
    );

    expect(number.formatted, '+92300123');
  });
}
