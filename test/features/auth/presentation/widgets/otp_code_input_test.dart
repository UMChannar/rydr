import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/auth/presentation/widgets/otp_code_input.dart';

import '../../../../helpers/pump_localized.dart';

void main() {
  testWidgets('the hidden field stays reachable by screen readers', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpLocalized(
      Scaffold(
        body: OtpCodeInput(code: '12', length: 6, onChanged: (_) {}),
      ),
    );

    expect(
      tester.getSemantics(find.byType(TextField)),
      matchesSemantics(
        label: 'Verification code, 2 of 6 digits entered',
        isTextField: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
        textDirection: TextDirection.ltr,
        value: '12',
      ),
    );
    handle.dispose();
  });
}
