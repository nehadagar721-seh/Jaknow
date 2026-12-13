import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// One built-in profile avatar: a big emoji on a soft coloured circle.
class AvatarChoice {
  const AvatarChoice(this.id, this.emoji, this.background);

  /// Saved in the profile (`profiles.avatar`). Never rename one.
  final String id;
  final String emoji;
  final Color background;
}

/// The avatars a user can pick on Profile (no photo needed).
const List<AvatarChoice> avatarChoices = [
  AvatarChoice('lion', '🦁', AppColors.amberLight),
  AvatarChoice('tiger', '🐯', AppColors.amberLight),
  AvatarChoice('peacock', '🦚', AppColors.successLight),
  AvatarChoice('elephant', '🐘', AppColors.skyLight),
  AvatarChoice('panda', '🐼', AppColors.indigoLight),
  AvatarChoice('owl', '🦉', AppColors.cardBorder),
  AvatarChoice('fox', '🦊', AppColors.amberLight),
  AvatarChoice('dolphin', '🐬', AppColors.skyLight),
  AvatarChoice('rocket', '🚀', AppColors.indigoLight),
  AvatarChoice('star', '🌟', AppColors.amberLight),
  AvatarChoice('books', '📚', AppColors.pinkLight),
  AvatarChoice('cricket', '🏏', AppColors.successLight),
];

/// The avatar with [id], or null ('' or unknown = show the initial).
AvatarChoice? avatarById(String id) {
  for (final a in avatarChoices) {
    if (a.id == id) return a;
  }
  return null;
}
