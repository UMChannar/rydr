import 'package:flutter/services.dart';

/// Keeps only digits (at most 13) and formats them as `#####-#######-#`. A
/// dash shows up once a digit follows it. At the end of the text, backspacing
/// over a dash removes the digit before it; mid-text, it only moves the cursor
/// past the dash.
class CnicInputFormatter extends TextInputFormatter {
  const CnicInputFormatter();

  static const _maxDigits = 13;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    final cursor = newValue.selection.isValid
        ? newValue.selection.extentOffset.clamp(0, text.length)
        : text.length;

    final digits = StringBuffer();
    var digitsBeforeCursor = 0;
    for (var i = 0; i < text.length; i++) {
      final unit = text.codeUnitAt(i);
      final isDigit = unit >= 0x30 && unit <= 0x39;
      if (!isDigit || digits.length == _maxDigits) continue;
      digits.write(text[i]);
      if (i < cursor) digitsBeforeCursor++;
    }

    final raw = digits.toString();
    final formatted = StringBuffer(raw.substring(0, _min(raw.length, 5)));
    if (raw.length > 5) {
      formatted
        ..write('-')
        ..write(raw.substring(5, _min(raw.length, 12)));
    }
    if (raw.length > 12) {
      formatted
        ..write('-')
        ..write(raw.substring(12));
    }

    final offset =
        digitsBeforeCursor +
        (digitsBeforeCursor > 5 ? 1 : 0) +
        (digitsBeforeCursor > 12 ? 1 : 0);
    final result = formatted.toString();
    return TextEditingValue(
      text: result,
      selection: TextSelection.collapsed(offset: _min(offset, result.length)),
    );
  }

  int _min(int a, int b) => a < b ? a : b;
}
