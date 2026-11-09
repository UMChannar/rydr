import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/utils/extensions/draggable_sheet_extensions.dart';
import 'package:rydr/core/widgets/measure_size.dart';
import 'package:rydr/features/booking/presentation/widgets/confirm_ride_button.dart';
import 'package:rydr/features/booking/presentation/widgets/payment_method_row.dart';
import 'package:rydr/features/booking/presentation/widgets/trip_sheet_details.dart';
import 'package:rydr/features/booking/presentation/widgets/trip_sheet_header.dart';
import 'package:rydr/features/booking/presentation/widgets/trip_sheet_peek.dart';

/// Replaces the "Where to?" sheet once a drop-off is chosen. It rests
/// collapsed, showing the route stats, the selected ride and the confirm
/// button, so the route stays visible; dragging (or tapping the handle) opens
/// the trip ends and every ride type. Place it in a [Stack] that fills the map:
/// the sheet sizes itself as a share of that height.
class TripSummarySheet extends StatefulWidget {
  const TripSummarySheet({
    super.key,
    required this.controller,
    required this.topReserved,
    this.onCollapsedHeightChanged,
  });

  final DraggableScrollableController controller;

  /// Height at the top that the expanded sheet must leave free.
  final double topReserved;

  /// Called with the collapsed height in pixels whenever it changes.
  final ValueChanged<double>? onCollapsedHeightChanged;

  @override
  State<TripSummarySheet> createState() => _TripSummarySheetState();
}

class _TripSummarySheetState extends State<TripSummarySheet> {
  double? _peekHeight;
  double? _footerHeight;
  bool _expanded = false;
  double _collapsed = AppSizes.tripSheetCollapsedFallback;
  double _expandedSize = AppSizes.tripSheetExpandedMax;
  double? _reportedPx;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onSize);
  }

  @override
  void didUpdateWidget(TripSummarySheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onSize);
      widget.controller.addListener(_onSize);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onSize);
    super.dispose();
  }

  void _onSize() {
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => _syncExpanded());
    } else {
      _syncExpanded();
    }
  }

  void _syncExpanded() {
    if (!mounted || !widget.controller.isAttached) return;
    final expanded = widget.controller.size > (_collapsed + _expandedSize) / 2;
    if (expanded != _expanded) setState(() => _expanded = expanded);
  }

  void _expand() => widget.controller.moveTo(context, _expandedSize);

  void _toggle() => widget.controller.moveTo(
    context,
    _expanded ? _collapsed : _expandedSize,
  );

  /// Tells the parent the collapsed height after the frame, once the peek and
  /// the footer are measured, and moves a sheet resting at the old collapsed size to
  /// the new one. A sheet being dragged is left alone.
  void _reportCollapsed(double height) {
    if (_peekHeight == null || _footerHeight == null) return;
    final px = _collapsed * height;
    final reported = _reportedPx;
    if (reported != null && (px - reported).abs() < 0.5) return;
    final fraction = _collapsed;
    final previous = reported == null ? fraction : reported / height;
    _reportedPx = px;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.onCollapsedHeightChanged?.call(px);
      final controller = widget.controller;
      if (controller.isAttached &&
          (controller.size - previous).abs() < 0.002 &&
          (controller.size - fraction).abs() > 0.002) {
        controller.jumpTo(fraction);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.maxHeight;
        final peek = _peekHeight;
        final footer = _footerHeight;
        final collapsedPx = peek == null || footer == null
            ? AppSizes.tripSheetCollapsedFallback * height
            : AppSizes.tapTarget + peek + footer;
        _collapsed = clampDouble(
          collapsedPx / height,
          0,
          AppSizes.tripSheetCollapsedMax,
        );
        _expandedSize = clampDouble(
          (height - widget.topReserved) / height,
          _collapsed,
          AppSizes.tripSheetExpandedMax,
        );
        _reportCollapsed(height);
        return DraggableScrollableSheet(
          controller: widget.controller,
          initialChildSize: _collapsed,
          minChildSize: _collapsed,
          maxChildSize: _expandedSize,
          snap: true,
          builder: (context, scrollController) => Material(
            color: colors.surface,
            elevation: AppSizes.sheetElevation,
            clipBehavior: Clip.antiAlias,
            shape: const RoundedRectangleBorder(
              borderRadius: AppRadius.sheetTop,
            ),
            child: Column(
              children: [
                Expanded(
                  child: CustomScrollView(
                    controller: scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      PinnedHeaderSliver(
                        child: TripSheetHeader(
                          expanded: _expanded,
                          onToggle: _toggle,
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Always laid out, so the collapsed height stays
                            // current while the details are showing.
                            Offstage(
                              child: ExcludeFocus(
                                child: TickerMode(
                                  enabled: false,
                                  child: MeasureSize(
                                    onChange: (size) {
                                      if (mounted) {
                                        setState(
                                          () => _peekHeight = size.height,
                                        );
                                      }
                                    },
                                    child: TripSheetPeek(onExpand: _expand),
                                  ),
                                ),
                              ),
                            ),
                            AnimatedSwitcher(
                              duration: reduceMotion
                                  ? Duration.zero
                                  : const Duration(milliseconds: 200),
                              layoutBuilder: (current, previous) => Stack(
                                fit: StackFit.passthrough,
                                alignment: Alignment.topCenter,
                                children: [...previous, ?current],
                              ),
                              child: _expanded
                                  ? const TripSheetDetails(
                                      key: ValueKey('details'),
                                    )
                                  : TripSheetPeek(
                                      key: const ValueKey('peek'),
                                      onExpand: _expand,
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                MeasureSize(
                  onChange: (size) {
                    if (mounted) setState(() => _footerHeight = size.height);
                  },
                  child: const SafeArea(
                    top: false,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.xl,
                        AppSpacing.sm,
                        AppSpacing.xl,
                        AppSpacing.md,
                      ),
                      // Part of the measured footer, so the collapsed height
                      // and the camera fit include the payment row.
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          PaymentMethodRow(),
                          SizedBox(height: AppSpacing.sm),
                          ConfirmRideButton(),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
