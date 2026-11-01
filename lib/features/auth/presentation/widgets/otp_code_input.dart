import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/auth/presentation/widgets/otp_digit_box.dart';

/// [length] boxes over one invisible text field that does the real input.
class OtpCodeInput extends StatefulWidget {
  const OtpCodeInput({
    super.key,
    required this.code,
    required this.onChanged,
    required this.length,
    this.hasError = false,
  });

  final String code;
  final ValueChanged<String> onChanged;
  final bool hasError;
  final int length;

  @override
  State<OtpCodeInput> createState() => _OtpCodeInputState();
}

class _OtpCodeInputState extends State<OtpCodeInput> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.code,
  );
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(OtpCodeInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_controller.text != widget.code) {
      _controller.value = TextEditingValue(
        text: widget.code,
        selection: TextSelection.collapsed(offset: widget.code.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final code = widget.code;
    final activeIndex = _focusNode.hasFocus
        ? code.length.clamp(0, widget.length - 1)
        : -1;
    return Stack(
      children: [
        ExcludeSemantics(
          child: IgnorePointer(
            child: Row(
              children: [
                for (var i = 0; i < widget.length; i++) ...[
                  if (i > 0) const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: OtpDigitBox(
                      digit: i < code.length ? code[i] : null,
                      isActive: i == activeIndex,
                      hasError: widget.hasError,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        Positioned.fill(
          child: Opacity(
            opacity: 0,
            alwaysIncludeSemantics: true,
            child: Semantics(
              label: context.l10n.otpCodeSemantics(code.length, widget.length),
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                autofocus: true,
                maxLength: widget.length,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                enableInteractiveSelection: false,
                showCursor: false,
                onChanged: widget.onChanged,
                decoration: const InputDecoration(counterText: ''),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
