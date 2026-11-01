import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/auth/domain/entities/country.dart';
import 'package:rydr/features/auth/domain/services/phone_validation.dart';

class PhoneNumberField extends StatefulWidget {
  const PhoneNumberField({
    super.key,
    required this.country,
    required this.initialValue,
    required this.onChanged,
    required this.onSubmitted,
    this.error,
    this.failureMessage,
    this.enabled = true,
  });

  final Country country;
  final String initialValue;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;
  final PhoneNumberError? error;

  /// Shown instead of [error] when the server rejected the number.
  final String? failureMessage;

  /// When false the text stays visible but cannot be edited.
  final bool enabled;

  @override
  State<PhoneNumberField> createState() => _PhoneNumberFieldState();
}

class _PhoneNumberFieldState extends State<PhoneNumberField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialValue,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // The cap depends on the text itself (a leading 0 earns one extra digit),
  // so a fixed maxLength can't express it. Pasted overflow is truncated.
  TextEditingValue _capToCountryLength(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final max = widget.country.maxInputLength(newValue.text);
    if (newValue.text.length <= max) return newValue;
    final text = newValue.text.substring(0, max);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final error = widget.error;
    return TextField(
      controller: _controller,
      readOnly: !widget.enabled,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.done,
      autofillHints: const [AutofillHints.telephoneNumberNational],
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        TextInputFormatter.withFunction(_capToCountryLength),
      ],
      style: context.textTheme.titleLarge,
      onChanged: widget.onChanged,
      onSubmitted: (_) => widget.onSubmitted(),
      decoration: InputDecoration(
        hintText: widget.country.exampleNumber,
        errorText:
            widget.failureMessage ??
            (error == null ? null : _messageFor(context, error)),
      ),
    );
  }
}

String _messageFor(BuildContext context, PhoneNumberError error) {
  final l10n = context.l10n;
  return switch (error) {
    PhoneNumberError.empty => l10n.phoneErrorEmpty,
    PhoneNumberError.invalidCharacters => l10n.phoneErrorInvalidCharacters,
    PhoneNumberError.tooShort => l10n.phoneErrorTooShort,
    PhoneNumberError.tooLong => l10n.phoneErrorTooLong,
  };
}
