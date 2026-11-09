import 'package:flutter/material.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// One end of a ride: its name, and its address when it has one.
class RideTripEnd extends StatelessWidget {
  const RideTripEnd({super.key, required this.name, required this.address});

  final String name;
  final String address;

  @override
  Widget build(BuildContext context) {
    final text = context.textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: text.titleMedium,
        ),
        if (address.isNotEmpty)
          Text(
            address,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.bodySmall?.copyWith(color: context.appColors.muted),
          ),
      ],
    );
  }
}
