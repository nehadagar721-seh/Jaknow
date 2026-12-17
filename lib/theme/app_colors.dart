import 'package:flutter/material.dart';

/// All JaKnow colours in one place.
/// Use these (e.g. AppColors.indigo) instead of typing hex codes in screens.
class AppColors {
  AppColors._(); // stops anyone from creating an AppColors object

  static const Color cream = Color(0xFFF7F1E3); // page background
  static const Color ink = Color(0xFF14162B); // main text
  static const Color indigo = Color(0xFF3236C4); // brand / primary
  static const Color amber = Color(0xFFFFB81F); // accent
  static const Color white = Color(0xFFFFFFFF); // cards
  static const Color muted = Color(0xFF5B5F78); // secondary text
  static const Color line = Color(0xFFCDBF9F); // thin borders on cream
  static const Color creamLight = Color(0xFFFFFBF2); // Home background
  static const Color cardBorder = Color(0xFFEFE7D7); // soft card outlines
  static const Color error = Color(0xFFD23B3B); // mistakes in forms

  // Quiz answers
  static const Color success = Color(0xFF0B6B45); // right answer
  static const Color successLight = Color(0xFFDDF3E8);
  static const Color errorLight = Color(0xFFFBE4E2); // wrong answer
  static const Color whatsApp = Color(0xFF1FA855); // challenge a friend
  static const Color track = Color(0xFFE8E0CC); // empty part of a progress bar
  static const Color amberLight = Color(0xFFFFF1C9); // "Remember" boxes
  static const Color silver = Color(0xFFB8BCC8); // leaderboard 2nd place
  static const Color bronze = Color(0xFFD79A63); // leaderboard 3rd place
  static const Color indigoLight = Color(0xFFE3E4FA); // avatar backgrounds
  static const Color skyLight = Color(0xFFDCEFFB);
  static const Color pinkLight = Color(0xFFFBE3EE);
}
