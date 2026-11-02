import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// A text field with its caption above, styled by the input decoration theme.
/// It owns its controller, seeded from [initialValue]; later changes to
/// [initialValue] are ignored, so the user's typing is never overwritten.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.onChanged,
    this.initialValue = '',
    this.labelSuffix,
    this.errorText,
    this.hintText,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.autofillHints,
    this.enabled = true,
  });

  final String label;

  /// Quieter text after the caption, such as "(optional)".
  final String? labelSuffix;
  final String initialValue;
  final ValueChanged<String> onChanged;
  final String? errorText;
  final String? hintText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;

  /// When false the text stays visible but cannot be edited.
  final bool enabled;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialValue,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = context.textTheme;
    final muted = context.appColors.muted;
    final caption = text.labelMedium?.copyWith(color: muted);
    final suffix = widget.labelSuffix;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Text.rich(
            TextSpan(
              text: widget.label,
              children: [
                if (suffix != null)
                  TextSpan(
                    text: ' $suffix',
                    style: text.bodySmall?.copyWith(
                      color: muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
            style: caption,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Semantics(
          label: widget.label,
          child: TextField(
            controller: _controller,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            textCapitalization: widget.textCapitalization,
            inputFormatters: widget.inputFormatters,
            autofillHints: widget.autofillHints,
            readOnly: !widget.enabled,
            style: text.titleLarge,
            onChanged: widget.onChanged,
            decoration: InputDecoration(
              hintText: widget.hintText,
              errorText: widget.errorText,
              errorMaxLines: 3,
            ),
          ),
        ),
      ],
    );
  }
}
