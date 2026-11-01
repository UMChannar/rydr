import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

class TokenSwatch extends StatelessWidget {
  const TokenSwatch({required this.color, super.key});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(color: context.colorScheme.outline),
        ),
        child: const SizedBox.square(dimension: 48),
      ),
    );
  }
}
