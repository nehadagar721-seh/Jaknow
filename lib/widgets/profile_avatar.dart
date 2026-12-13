import 'package:flutter/material.dart';

import '../data/avatars.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// The user's round picture: their chosen avatar (an emoji on a soft
/// circle), or else the first letter of their name on indigo.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.name,
    this.avatar = '',
    this.size = 64,
  });

  final String name;

  /// The chosen avatar's id ('' = show the initial).
  final String avatar;
  final double size;

  @override
  Widget build(BuildContext context) {
    final choice = avatarById(avatar);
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
