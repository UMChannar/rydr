import 'dart:io';

import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// Up to two initials from [name], or an empty string.
String profileInitials(String? name) {
  final words = (name ?? '').trim().split(RegExp(r'\s+'))
    ..removeWhere((word) => word.isEmpty);
  return words
      .take(2)
      .map((word) => word.characters.first)
      .join()
      .toUpperCase();
}

/// A round photo, or the initials when there is no photo or it fails to load.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.photoUrl,
    required this.name,
    required this.size,
  });

  final String? photoUrl;
  final String? name;
  final double size;

  ImageProvider? _provider() {
    final url = photoUrl;
    if (url == null) return null;
    final uri = Uri.tryParse(url);
    if (uri == null) return null;
    if (uri.scheme == 'file') return FileImage(File.fromUri(uri));
    if (uri.scheme == 'http' || uri.scheme == 'https') {
      return NetworkImage(url);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final initials = profileInitials(name);
    final provider = _provider();
    final fallback = ColoredBox(
      color: colors.strong,
      child: Center(
        child: initials.isEmpty
            ? Icon(Icons.person_outline, color: colors.onStrongAccent)
            : Text(
                initials,
                style:
                    (size >= AppSizes.avatarInitialsLarge
                            ? context.textTheme.headlineMedium
                            : context.textTheme.titleLarge)
                        ?.copyWith(color: colors.onStrongAccent),
              ),
      ),
    );
    return SizedBox.square(
      dimension: size,
      child: ClipOval(
        child: provider == null
            ? fallback
            : Image(
                image: provider,
                fit: BoxFit.cover,
                gaplessPlayback: true,
                errorBuilder: (context, error, stackTrace) => fallback,
              ),
      ),
    );
  }
}
