import 'package:flutter/material.dart';

import '../data/avatars.dart';
import '../services/backend.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// The user's round picture: their own photo, their chosen avatar (an
/// emoji on a soft circle), or else the first letter of their name on
/// indigo.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.name,
    this.avatar = '',
    this.size = 64,
  });

  final String name;

  /// The chosen avatar's id, a 'photo:…' value, or '' (show the initial).
  final String avatar;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (isPhotoAvatar(avatar)) {
      return FutureBuilder(
        future: Backend.instance.photoBytes(avatar),
        builder: (context, snap) {
          final bytes = snap.data;
          if (bytes == null) return _circle(null);
          return ClipOval(
            child: Image.memory(
              bytes,
              key: const ValueKey('profile-photo'),
              width: size,
              height: size,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => _circle(null),
            ),
          );
        },
      );
    }
    return _circle(avatarById(avatar));
  }

  Widget _circle(AvatarChoice? choice) {
    final initial = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: choice?.background ?? AppColors.indigo,
        shape: BoxShape.circle,
      ),
      child: choice != null
          ? Text(choice.emoji, style: TextStyle(fontSize: size * 0.55))
          : Text(
              initial,
              style: AppTextStyles.display.copyWith(
                fontSize: size * 0.44,
                color: AppColors.white,
              ),
            ),
    );
  }
}
