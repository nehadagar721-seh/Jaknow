import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jaknow/theme/app_colors.dart';
import 'package:jaknow/theme/appearance.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Appearance.reset();
  });
  tearDown(Appearance.reset);

  test('Same as phone follows the phone; Light and Dark stay put', () async {
    expect(AppColors.isDark, isFalse);
    Appearance.phoneChanged(Brightness.dark);
    expect(AppColors.isDark, isTrue); // follows the phone by default
    await Appearance.choose('light');
    expect(AppColors.isDark, isFalse);
    Appearance.phoneChanged(Brightness.dark);
    expect(AppColors.isDark, isFalse); // Light ignores the phone
    await Appearance.choose('dark');
    expect(AppColors.isDark, isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('appearance'), 'dark'); // saved on the phone
  });

  test('night colours: cards and text flip, white and amber text stay', () {
    final dayCard = AppColors.card, dayInk = AppColors.ink;
    AppColors.isDark = true;
    expect(AppColors.card, isNot(dayCard));
    expect(AppColors.ink, isNot(dayInk));
    expect(AppColors.ink.computeLuminance(), greaterThan(0.7));
    expect(AppColors.cream.computeLuminance(), lessThan(0.05));
    expect(AppColors.white, const Color(0xFFFFFFFF));
    expect(AppColors.onAmber.computeLuminance(), lessThan(0.05));
  });
}
