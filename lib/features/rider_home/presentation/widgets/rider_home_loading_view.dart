import 'package:flutter/material.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

class RiderHomeLoadingView extends StatelessWidget {
  const RiderHomeLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CircularProgressIndicator(
        semanticsLabel: context.l10n.riderHomeLoadingSemantics,
      ),
    );
  }
}
