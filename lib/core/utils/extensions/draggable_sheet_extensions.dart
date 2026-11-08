import 'package:flutter/widgets.dart';

extension DraggableSheetMotion on DraggableScrollableController {
  /// Moves an attached sheet to [size] with a short ease, or at once when the
  /// platform asks to reduce motion. Does nothing while no sheet is attached.
  Future<void> moveTo(BuildContext context, double size) {
    if (!isAttached) return Future<void>.value();
    if (MediaQuery.disableAnimationsOf(context)) {
      jumpTo(size);
      return Future<void>.value();
    }
    return animateTo(
      size,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
    );
  }
}
