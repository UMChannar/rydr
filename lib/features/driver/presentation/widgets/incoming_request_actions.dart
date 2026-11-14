import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_motion.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/app_button.dart';

/// Decline on the left, Accept on the right. While [isSubmitting] Accept shows
/// a spinner and Decline is disabled. Both stay inactive for
/// [AppMotion.tapGuard] after [rideId] first appears, so a tap meant for what
/// was on screen before cannot accept a request the driver has not seen.
class IncomingRequestActions extends StatefulWidget {
  const IncomingRequestActions({
    super.key,
    required this.rideId,
    required this.isSubmitting,
    required this.onAccept,
    required this.onDecline,
  });

  final String rideId;
  final bool isSubmitting;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  State<IncomingRequestActions> createState() => _IncomingRequestActionsState();
}

class _IncomingRequestActionsState extends State<IncomingRequestActions> {
  Timer? _guard;
  bool _armed = false;

  @override
  void initState() {
    super.initState();
    _startGuard();
  }

  @override
  void didUpdateWidget(IncomingRequestActions oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.rideId != widget.rideId) {
      _armed = false;
      _startGuard();
    }
  }

  void _startGuard() {
    _guard?.cancel();
    _guard = Timer(AppMotion.tapGuard, () {
      if (mounted) setState(() => _armed = true);
    });
  }

  @override
  void dispose() {
    _guard?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: AppSizes.buttonHeight,
            child: OutlinedButton(
              onPressed: widget.isSubmitting || !_armed
                  ? null
                  : widget.onDecline,
              child: Text(
                l10n.incomingRequestDecline,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          flex: 2,
          child: AppButton(
            label: l10n.incomingRequestAccept,
            isLoading: widget.isSubmitting,
            onPressed: _armed ? widget.onAccept : null,
          ),
        ),
      ],
    );
  }
}
