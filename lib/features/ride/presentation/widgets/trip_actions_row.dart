import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/ride/presentation/bloc/trip_actions_cubit.dart';
import 'package:rydr/features/ride/presentation/widgets/trip_action_tile.dart';

/// Call and Message, plus Share when [shareText] is given, side by side. Call
/// is disabled without a [phone]. Message only says chat is not there yet.
class TripActionsRow extends StatelessWidget {
  const TripActionsRow({
    super.key,
    required this.phone,
    this.shareLabel,
    this.shareText,
  }) : assert(
         (shareLabel == null) == (shareText == null),
         'shareLabel and shareText go together',
       );

  final String? phone;
  final String? shareLabel;
  final String? shareText;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<TripActionsCubit>();
    final number = phone?.trim().isEmpty ?? true ? null : phone;
    final text = shareText;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: TripActionTile(
              icon: Icons.call_outlined,
              label: l10n.rideCall,
              tooltip: number == null ? l10n.rideCallUnavailable : null,
              onPressed: number == null ? null : () => cubit.callDriver(number),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: TripActionTile(
              icon: Icons.chat_bubble_outline,
              label: l10n.rideMessage,
              onPressed: () => ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(content: Text(l10n.rideChatComingSoon)),
                ),
            ),
          ),
          if (text != null) ...[
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: TripActionTile(
                icon: Icons.ios_share,
                label: shareLabel!,
                onPressed: () => cubit.share(text),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
