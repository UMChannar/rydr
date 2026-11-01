import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/auth/domain/entities/countries.dart';
import 'package:rydr/features/auth/presentation/widgets/country_code_button.dart';

import '../../../../helpers/pump_localized.dart';

void main() {
  testWidgets('exposes a tappable button node that opens the picker', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpLocalized(
      Scaffold(
        body: CountryCodeButton(
          country: Countries.pakistan,
          onChanged: (_) {},
        ),
      ),
    );

    final node = tester.getSemantics(find.byType(CountryCodeButton));
    expect(
      node,
      matchesSemantics(
        label: 'Country code: Pakistan +92',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );

    tester.semantics.tap(find.semantics.byAction(SemanticsAction.tap).first);
    await tester.pumpAndSettle();

    expect(find.text(Countries.uae.dialCode), findsWidgets);
    handle.dispose();
  });

  testWidgets('reads as a disabled button with no tap action when locked', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpLocalized(
      Scaffold(
        body: CountryCodeButton(
          country: Countries.pakistan,
          onChanged: (_) {},
          enabled: false,
        ),
      ),
    );

    expect(
      tester.getSemantics(find.byType(CountryCodeButton)),
      matchesSemantics(
        label: 'Country code: Pakistan +92',
        isButton: true,
        hasEnabledState: true,
      ),
    );
    handle.dispose();
  });
}
