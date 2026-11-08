import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

/// Lays out like its child and reports a new size after the frame, never
/// during layout, so the listener may call setState.
class RenderMeasureSize extends RenderProxyBox {
  RenderMeasureSize(this.onChange);

  ValueChanged<Size> onChange;

  Size? _reported;
  bool _scheduled = false;

  @override
  void performLayout() {
    super.performLayout();
    if (size == _reported || _scheduled) return;
    _scheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (!attached || size == _reported) return;
      _reported = size;
      onChange(size);
    });
  }
}
