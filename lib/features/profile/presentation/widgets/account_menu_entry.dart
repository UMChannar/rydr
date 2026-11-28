import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// One row of the account menu. Tapping it closes the drawer first, so
/// [onTap] only has to navigate.
class AccountMenuEntry extends StatelessWidget {
  const AccountMenuEntry({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      minTileHeight: AppSizes.tapTarget,
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: context.appColors.muted),
      title: Text(label, style: context.textTheme.titleSmall),
      onTap: () {
        Scaffold.maybeOf(context)?.closeDrawer();
        onTap();
      },
    );
  }
}
