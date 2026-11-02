import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/profile/presentation/widgets/cnic_input_formatter.dart';

void main() {
  const formatter = CnicInputFormatter();

  TextEditingValue format(String oldText, String newText, [int? cursor]) =>
      formatter.formatEditUpdate(
        TextEditingValue(text: oldText),
        TextEditingValue(
          text: newText,
          selection: TextSelection.collapsed(offset: cursor ?? newText.length),
        ),
      );

  test('typing digits inserts dashes only when a digit follows', () {
    expect(format('', '6').text, '6');
    expect(format('6110', '61101').text, '61101');
    expect(format('61101', '611014').text, '61101-4');
    expect(format('61101-482917', '61101-4829173').text, '61101-4829173');
    expect(format('61101-4829173', '61101-48291735').text, '61101-4829173-5');
  });

  test('non-digits are dropped', () {
    expect(format('', '61a1-0 1').text, '61101');
  });

  test('digits beyond 13 are cut off', () {
    expect(format('', '61101482917351234').text, '61101-4829173-5');
  });

  test('a paste with dashes and spaces is reformatted', () {
    expect(format('', '61101 4829173 5').text, '61101-4829173-5');
  });

  test('backspace over a dash removes the digit before it', () {
    // "61101-4" with the 4 deleted leaves "61101-"; the dash disappears.
    expect(format('61101-4', '61101-').text, '61101');
    // Deleting only the dash from "61101-4" leaves five digits plus the 4.
    expect(format('61101-4', '611014').text, '61101-4');
  });

  test('the cursor stays after the digit that was typed', () {
    final value = format('61101', '611014', 6);

    expect(value.text, '61101-4');
    expect(value.selection.baseOffset, 7);
  });

  test('inserting in the middle keeps the cursor after the new digit', () {
    final value = format('61101-4829173', '611019-4829173', 6);

    expect(value.text, '61101-9482917-3');
    expect(value.selection.baseOffset, 7);
  });

  test('an empty value stays empty', () {
    final value = format('1', '');

    expect(value.text, '');
    expect(value.selection.baseOffset, 0);
  });

  test('an invalid selection moves the cursor to the end', () {
    final value = formatter.formatEditUpdate(
      const TextEditingValue(),
      const TextEditingValue(text: '611014'),
    );

    expect(value.text, '61101-4');
    expect(value.selection.baseOffset, 7);
  });
}
