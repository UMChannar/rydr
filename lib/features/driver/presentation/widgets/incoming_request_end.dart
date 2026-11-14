import 'package:flutter/material.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// One end of a request: a small label above the place name.
class IncomingRequestEnd extends StatelessWidget {
  const IncomingRequestEnd({
    super.key,
    required this.label,
    required this.name,
  });

  final String label;
  final String name;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.textTheme.labelMedium?.copyWith(
            color: context.appColors.muted,
          ),
        ),
        Text(
          name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: context.textTheme.titleMedium,
        ),
      ],
    );
  }
}
