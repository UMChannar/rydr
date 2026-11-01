import 'package:flutter/material.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// Emoji flag built from the two regional-indicator letters of [isoCode].
class CountryFlag extends StatelessWidget {
  const CountryFlag({super.key, required this.isoCode});

  static const _regionalIndicatorA = 0x1F1E6;

  final String isoCode;

  @override
  Widget build(BuildContext context) {
    final flag = String.fromCharCodes(
      isoCode.toUpperCase().codeUnits.map(
        (c) => _regionalIndicatorA + c - 'A'.codeUnitAt(0),
      ),
    );
    return ExcludeSemantics(
      child: Text(flag, style: context.textTheme.titleLarge),
    );
  }
}
