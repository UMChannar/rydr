import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_motion.dart';
import 'package:rydr/core/theme/app_opacity.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// A slider that confirms a deliberate action: drag the knob past
/// [confirmThreshold] of the track and [onConfirmed] fires once; let go
/// earlier and it springs back. A null [onConfirmed] disables it. While
/// enabled and idle the knob nudges to hint at the gesture, except under
/// reduced motion. Screen readers get a button that confirms on activation.
///
/// Once confirmed it stays at the end until it is enabled again or
/// [resetToken] changes, either of which resets it, so a failed action can be
/// retried even when the failure arrives before the next frame.
class SlideToConfirm extends StatefulWidget {
  const SlideToConfirm({
    super.key,
    required this.label,
    required this.onConfirmed,
    this.resetToken = 0,
  });

  /// Share of the track the knob must pass to confirm.
  static const double confirmThreshold = 0.85;

  final String label;
  final VoidCallback? onConfirmed;

  /// Springs the knob back whenever this value changes.
  final int resetToken;

  @override
  State<SlideToConfirm> createState() => _SlideToConfirmState();
}

class _SlideToConfirmState extends State<SlideToConfirm>
    with TickerProviderStateMixin {
  static const double _padding = AppSpacing.xs;

  late final AnimationController _progress = AnimationController(vsync: this);
  late final AnimationController _nudge = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  bool _dragging = false;
  bool _confirmed = false;
  bool _reducedMotion = false;

  bool get _enabled => widget.onConfirmed != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reducedMotion = MediaQuery.disableAnimationsOf(context);
    _syncNudge();
  }

  @override
  void didUpdateWidget(SlideToConfirm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((oldWidget.onConfirmed == null && widget.onConfirmed != null) ||
        oldWidget.resetToken != widget.resetToken) {
      _confirmed = false;
      _springBack();
    }
    _syncNudge();
  }

  @override
  void dispose() {
    _progress.dispose();
    _nudge.dispose();
    super.dispose();
  }

  void _syncNudge() {
    final shouldRun = _enabled && !_confirmed && !_dragging && !_reducedMotion;
    if (shouldRun && !_nudge.isAnimating) {
      _nudge.repeat(reverse: true);
    } else if (!shouldRun && _nudge.isAnimating) {
      _nudge.stop();
      _nudge.value = 0;
    }
  }

  void _springBack() {
    if (_reducedMotion) {
      _progress.value = 0;
    } else {
      _progress.animateTo(
        0,
        duration: AppMotion.contentSwitch,
        curve: Curves.easeOutBack,
      );
    }
  }

  void _confirm() {
    final callback = widget.onConfirmed;
    if (callback == null || _confirmed) return;
    _confirmed = true;
    _syncNudge();
    if (_reducedMotion) {
      _progress.value = 1;
    } else {
      _progress.animateTo(1, duration: AppMotion.contentSwitch);
    }
    callback();
  }

  void _onDragStart(DragStartDetails details) {
    if (!_enabled || _confirmed) return;
    _progress.stop();
    _dragging = true;
    _syncNudge();
  }

  void _onDragUpdate(DragUpdateDetails details, double travel) {
    if (!_dragging || travel <= 0) return;
    _progress.value = (_progress.value + details.delta.dx / travel).clamp(
      0.0,
      1.0,
    );
  }

  void _onDragEnd() {
    if (!_dragging) return;
    _dragging = false;
    if (_progress.value >= SlideToConfirm.confirmThreshold) {
      _confirm();
    } else {
      _springBack();
      _syncNudge();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = context.colorScheme;
    final enabled = _enabled;
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: widget.label,
      onTap: enabled ? _confirm : null,
      excludeSemantics: true,
      child: Opacity(
        opacity: enabled ? 1 : AppOpacity.disabled,
        child: SizedBox(
          height: AppSizes.slideToConfirmHeight,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final travel =
                  (constraints.maxWidth - AppSizes.slideKnob - 2 * _padding)
                      .clamp(0.0, double.infinity);
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragStart: _onDragStart,
                onHorizontalDragUpdate: (details) =>
                    _onDragUpdate(details, travel),
                onHorizontalDragEnd: (_) => _onDragEnd(),
                onHorizontalDragCancel: _onDragEnd,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.raised,
                    borderRadius: BorderRadius.circular(
                      AppSizes.slideToConfirmHeight / 2,
                    ),
                  ),
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_progress, _nudge]),
                    builder: (context, _) {
                      final progress = _progress.value;
                      final nudging = !_dragging && progress == 0;
                      final offset =
                          travel * progress +
                          (nudging ? _nudge.value * AppSizes.slideNudge : 0);
                      return Stack(
                        alignment: Alignment.centerLeft,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSizes.slideKnob + _padding * 2,
                            ),
                            child: Center(
                              child: Opacity(
                                opacity: (1 - progress).clamp(0.0, 1.0),
                                child: Text(
                                  widget.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.textTheme.titleSmall?.copyWith(
                                    color: colors.muted,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: _padding + offset,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: scheme.primary,
                                shape: BoxShape.circle,
                              ),
                              child: SizedBox.square(
                                dimension: AppSizes.slideKnob,
                                child: Icon(
                                  Icons.chevron_right,
                                  color: scheme.onPrimary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
