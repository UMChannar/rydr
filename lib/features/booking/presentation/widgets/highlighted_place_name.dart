import 'package:flutter/material.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/booking/domain/services/match_highlighter.dart';

/// A place name with the part that matches [query] in bold.
class HighlightedPlaceName extends StatelessWidget {
  const HighlightedPlaceName({
    super.key,
    required this.name,
    required this.query,
  });

  final String name;
  final String query;

  @override
  Widget build(BuildContext context) {
    final base = context.textTheme.bodyLarge?.copyWith(
      color: context.appColors.ink,
    );
    final match = MatchHighlighter.firstMatch(name, query);
    if (match == null) {
      return Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: base,
      );
    }
    final (start, end) = match;
    return Text.rich(
      TextSpan(
        style: base,
        children: [
          TextSpan(text: name.substring(0, start)),
          TextSpan(
            text: name.substring(start, end),
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          TextSpan(text: name.substring(end)),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
