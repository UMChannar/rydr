import 'package:flutter/material.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/app_logo.dart';

/// Logo and Skip. Skip fades out and stops accepting taps on the last slide.
class OnboardingTopBar extends StatelessWidget {
  const OnboardingTopBar({
    super.key,
    required this.skipHidden,
    required this.onSkip,
  });

  final bool skipHidden;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const AppLogo(),
        ExcludeSemantics(
          excluding: skipHidden,
          child: IgnorePointer(
            ignoring: skipHidden,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: skipHidden ? 0 : 1,
              child: TextButton(
                onPressed: onSkip,
                style: TextButton.styleFrom(
                  foregroundColor: context.appColors.muted,
                ),
                child: Text(context.l10n.onboardingSkip),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
