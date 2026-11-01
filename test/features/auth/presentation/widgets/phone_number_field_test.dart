import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/auth/domain/entities/countries.dart';
import 'package:rydr/features/auth/domain/entities/country.dart';
import 'package:rydr/features/auth/presentation/widgets/phone_number_field.dart';

import '../../../../helpers/pump_localized.dart';

void main() {
  Future<String> typeInto(
    WidgetTester tester,
    Country country,
    String text,
  ) async {
    await tester.pumpLocalized(
      Scaffold(
        body: PhoneNumberField(
          country: country,
          initialValue: '',
          onChanged: (_) {},
          onSubmitted: () {},
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), text);
    await tester.pump();
    return tester.widget<TextField>(find.byType(TextField)).controller!.text;
  }

  testWidgets('caps a Pakistan number at 10 digits', (tester) async {
    expect(
      await typeInto(tester, Countries.pakistan, '30012345678'),
      '3001234567',
    );
  });

  testWidgets('allows one extra digit after a trunk 0', (tester) async {
    expect(
      await typeInto(tester, Countries.pakistan, '030012345678'),
      '03001234567',
    );
  });

  testWidgets('caps a UAE number at 9 digits', (tester) async {
    expect(await typeInto(tester, Countries.uae, '5012345678'), '501234567');
  });
}
