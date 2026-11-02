import 'package:flutter/material.dart';
import 'package:rydr/core/services/photo_source.dart';
import 'package:rydr/core/theme/app_opacity.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/profile/presentation/widgets/photo_source_sheet.dart';
import 'package:rydr/features/profile/presentation/widgets/profile_avatar.dart';

/// The profile photo with a camera badge. Tapping opens the photo source
/// sheet and reports the chosen source.
class AvatarPicker extends StatelessWidget {
  const AvatarPicker({
    super.key,
    required this.photoUrl,
    required this.name,
    required this.size,
    required this.isBusy,
    this.enabled = true,
    required this.onSourceSelected,
  });

  final String? photoUrl;
  final String? name;
  final double size;
  final bool isBusy;

  /// When false the photo cannot be changed.
  final bool enabled;
  final ValueChanged<PhotoSource> onSourceSelected;

  Future<void> _pick(BuildContext context) async {
    final source = await showModalBottomSheet<PhotoSource>(
      context: context,
      builder: (_) => const PhotoSourceSheet(),
    );
    if (source != null) onSourceSelected(source);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = context.l10n;
    final hasPhoto = photoUrl != null;
    final label = hasPhoto ? l10n.profileChangePhoto : l10n.profileAddPhoto;
    final canPick = enabled && !isBusy;
    final isEmpty = !hasPhoto && profileInitials(name).isEmpty;
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        label: label,
        enabled: canPick,
        onTap: canPick ? () => _pick(context) : null,
        child: ExcludeSemantics(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: canPick ? () => _pick(context) : null,
            child: SizedBox.square(
              dimension: size,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: context.colorScheme.surface,
                        border: Border.all(
                          color: colors.controlBorder,
                          width: AppSizes.borderFocus,
                        ),
                      ),
                      child: isEmpty
                          ? Icon(
                              Icons.person_outline,
                              size: AppSizes.avatarPlaceholderIcon,
                              color: colors.muted,
                            )
                          : Padding(
                              padding: const EdgeInsets.all(
                                AppSizes.borderFocus,
                              ),
                              child: ProfileAvatar(
                                photoUrl: photoUrl,
                                name: name,
                                size: size - AppSizes.borderFocus * 2,
                              ),
                            ),
                    ),
                  ),
                  if (isBusy)
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colors.strong.withValues(
                            alpha: AppOpacity.scrim,
                          ),
                        ),
                        child: Center(
                          child: SizedBox.square(
                            dimension: AppSizes.buttonSpinner,
                            child: CircularProgressIndicator(
                              strokeWidth: AppSizes.borderFocus,
                              color: colors.onStrong,
                            ),
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: AppSizes.avatarBadge,
                      height: AppSizes.avatarBadge,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: context.colorScheme.primary,
                        border: Border.all(
                          color: colors.background,
                          width: AppSizes.avatarBadgeBorder,
                        ),
                      ),
                      child: Icon(
                        Icons.photo_camera_outlined,
                        size: AppSizes.avatarBadgeIcon,
                        color: context.colorScheme.onPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
