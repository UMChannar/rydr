import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/utils/extensions/draggable_sheet_extensions.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_event.dart';

/// Makes Back undo the trip step by step: an open trip sheet collapses first,
/// a collapsed one clears the trip. Without a trip Back leaves as usual.
class TripBackScope extends StatelessWidget {
  const TripBackScope({
    super.key,
    required this.hasTrip,
    required this.sheetController,
    required this.collapsedHeight,
    required this.child,
  });

  final bool hasTrip;
  final DraggableScrollableController sheetController;

  /// The collapsed height of the trip sheet in pixels, once it is known.
  final ValueGetter<double?> collapsedHeight;
  final Widget child;

  /// Moves an open trip sheet back to its collapsed height. Returns whether
  /// there was anything to collapse.
  static bool collapse(
    BuildContext context,
    DraggableScrollableController controller,
    double? collapsed,
  ) {
    if (collapsed == null || !controller.isAttached) return false;
    if (controller.pixels <= collapsed + 1) return false;
    controller.moveTo(context, controller.pixelsToSize(collapsed));
    return true;
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !hasTrip,
    onPopInvokedWithResult: (didPop, _) {
      if (didPop) return;
      if (!collapse(context, sheetController, collapsedHeight())) {
        context.read<BookingBloc>().add(const BookingCleared());
      }
    },
    child: child,
  );
}
