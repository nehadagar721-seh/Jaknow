import 'package:flutter/material.dart';

/// All JaKnow colours in one place.
/// Use these (e.g. AppColors.indigo) instead of typing hex codes in screens.
///
/// DARK MODE: most colours have a day and a night value and follow
/// [isDark] (set by `Appearance` in app_theme.dart). [white] is ALWAYS
/// white (text and icons on coloured cards); white CARDS use [card].
/// Dark backgrounds that must stay dark (the Speed round card, a picked
/// chip) use [inkSurface], not [ink] (ink is the main TEXT colour, which
/// turns light at night).
class AppColors {
  AppColors._(); // stops anyone from creating an AppColors object

  /// true = the night colours are used.
  static bool isDark = false;

  static Color _pick(Color day, Color night) => isDark ? night : day;

  /// Always white, day and night: text and icons on coloured backgrounds.
  static const Color white = Color(0xFFFFFFFF);

  /// Text and icons on AMBER backgrounds: always dark, day and night.
  static const Color onAmber = Color(0xFF14162B);

  /// Cards and boxes: white by day, dark grey-blue at night.
  static Color get card => _pick(white, const Color(0xFF1E2033));

  static Color get cream => _pick(
    const Color(0xFFF7F1E3),
    const Color(0xFF111220),
  ); // page background
  static Color get ink =>
      _pick(const Color(0xFF14162B), const Color(0xFFECEDF5)); // main text
  /// A dark card or picked chip (white text on it), day and night.
  static Color get inkSurface =>
      _pick(const Color(0xFF14162B), const Color(0xFF2E3270));
  static Color get indigo => _pick(
    const Color(0xFF3236C4),
    const Color(0xFF6468F0),
  ); // brand / primary
  static Color get amber => const Color(0xFFFFB81F); // accent
  static Color get muted =>
      _pick(const Color(0xFF5B5F78), const Color(0xFFA6AAC4)); // secondary text
  static Color get line => _pick(
    const Color(0xFFCDBF9F),
    const Color(0xFF3B3E5A),
  ); // thin borders on cream
  static Color get creamLight => _pick(
    const Color(0xFFFFFBF2),
    const Color(0xFF111220),
  ); // Home background
  static Color get cardBorder => _pick(
    const Color(0xFFEFE7D7),
    const Color(0xFF2C2F48),
  ); // soft card outlines
  static Color get error => _pick(
    const Color(0xFFD23B3B),
    const Color(0xFFFF6B6B),
  ); // mistakes in forms

  // Quiz answers
  static Color get success =>
      _pick(const Color(0xFF0B6B45), const Color(0xFF34B27A)); // right answer
  static Color get successLight =>
      _pick(const Color(0xFFDDF3E8), const Color(0xFF163A2B));
  static Color get errorLight =>
      _pick(const Color(0xFFFBE4E2), const Color(0xFF45221F)); // wrong answer
  static Color get whatsApp => const Color(0xFF1FA855); // challenge a friend
  static Color get track => _pick(
    const Color(0xFFE8E0CC),
    const Color(0xFF2E3150),
  ); // empty part of a progress bar
  static Color get amberLight => _pick(
    const Color(0xFFFFF1C9),
    const Color(0xFF3A3020),
  ); // "Remember" boxes
  static Color get silver => const Color(0xFFB8BCC8); // leaderboard 2nd place
  static Color get bronze => const Color(0xFFD79A63); // leaderboard 3rd place
  static Color get indigoLight => _pick(
    const Color(0xFFE3E4FA),
    const Color(0xFF2A2D5A),
  ); // avatar backgrounds
  static Color get skyLight =>
      _pick(const Color(0xFFDCEFFB), const Color(0xFF1B3445));
  static Color get pinkLight =>
      _pick(const Color(0xFFFBE3EE), const Color(0xFF43243A));
}
