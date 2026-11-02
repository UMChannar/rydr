import 'package:flutter/material.dart';
import 'package:rydr/core/services/photo_source.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// Pops with the chosen [PhotoSource].
class PhotoSourceSheet extends StatelessWidget {
  const PhotoSourceSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const padding = EdgeInsets.symmetric(horizontal: AppSpacing.xl);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            contentPadding: padding,
            leading: const Icon(Icons.photo_camera_outlined),
            title: Text(l10n.profilePhotoTake),
            onTap: () => Navigator.of(context).pop(PhotoSource.camera),
          ),
          ListTile(
            contentPadding: padding,
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(l10n.profilePhotoChoose),
            onTap: () => Navigator.of(context).pop(PhotoSource.gallery),
          ),
        ],
      ),
    );
  }
}
