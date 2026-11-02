import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_spacing.dart';

/// Scrolling content with [bottom] pinned to the foot of the screen when the
/// content is short. Same layout as the phone entry screen.
class ProfileSetupLayout extends StatelessWidget {
  const ProfileSetupLayout({
    super.key,
    required this.top,
    required this.bottom,
  });

  final Widget top;
  final Widget bottom;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: constraints.maxHeight - AppSpacing.xl * 2,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              top,
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xl),
                child: bottom,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
