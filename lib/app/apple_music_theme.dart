import 'package:flutter/cupertino.dart';

/// Alex Music visual design tokens & dynamic Light/Dark CupertinoThemeData.
class AppleMusicTheme {
  /// Signature Alex Music brand gradient (#5B3DF5 -> #C13CE0 -> #FF6A4D).
  static const Color accentViolet = Color(0xFF5B3DF5);
  static const Color accentMagenta = Color(0xFFC13CE0);
  static const Color accent = Color(0xFFFF6A4D);
  static const Color accentSecondary = Color(0xFFFF8A6B);
  static const Color accentSoft = Color(0x2EFF6A4D);

  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accentViolet, accentMagenta, accent],
    stops: [0.0, 0.55, 1.0],
  );

  /// Editorial serif for display titles (Georgia / New York fallback on iOS).
  static const String serifFamily = 'serif';
  static const List<String> serifFallback = [
    'Georgia',
    'Noto Serif',
    'Times New Roman',
  ];

  /// Warm gold used in editorial accents.
  static const Color gold = Color(0xFFE9C46A);

  // Dark palette constants (pure OLED black + midnight violet surfaces)
  static const Color backgroundDark = Color(0xFF000000);
  static const Color surfaceDark = Color(0xFF130F1E);
  static const Color surfaceElevatedDark = Color(0xFF1E1830);
  static const Color separatorDark = Color(0x2EFFFFFF);
  static const Color labelPrimaryDark = Color(0xFFFFFFFF);
  static const Color labelSecondaryDark = Color(0xA6EBEBF5);
  static const Color labelTertiaryDark = Color(0x4DEBEBF5);

  // Light palette constants
  static const Color backgroundLight = Color(0xFFFFFFFF);
  static const Color surfaceLight = Color(0xFFF3F2F8);
  static const Color surfaceElevatedLight = Color(0xFFE6E4F0);
  static const Color separatorLight = Color(0x26000000);
  static const Color labelPrimaryLight = Color(0xFF0F0B1A);
  static const Color labelSecondaryLight = Color(0x993C3C43);
  static const Color labelTertiaryLight = Color(0x4D3C3C43);

  static bool isDark(BuildContext context) =>
      CupertinoTheme.brightnessOf(context) == Brightness.dark;

  static Color bg(BuildContext context) =>
      isDark(context) ? backgroundDark : backgroundLight;

  static Color surface(BuildContext context) =>
      isDark(context) ? surfaceDark : surfaceLight;

  static Color surfaceElevated(BuildContext context) =>
      isDark(context) ? surfaceElevatedDark : surfaceElevatedLight;

  static Color separator(BuildContext context) =>
      isDark(context) ? separatorDark : separatorLight;

  static Color labelPrimary(BuildContext context) =>
      isDark(context) ? labelPrimaryDark : labelPrimaryLight;

  static Color labelSecondary(BuildContext context) =>
      isDark(context) ? labelSecondaryDark : labelSecondaryLight;

  static Color labelTertiary(BuildContext context) =>
      isDark(context) ? labelTertiaryDark : labelTertiaryLight;

  static Color tabBarBg(BuildContext context) =>
      isDark(context) ? const Color(0xDE0E0B18) : const Color(0xE8F9F9FB);

  static Color miniPlayerBg(BuildContext context) =>
      isDark(context) ? const Color(0xCC181226) : const Color(0xE6F3F2F8);

  static const CupertinoThemeData darkTheme = CupertinoThemeData(
    brightness: Brightness.dark,
    primaryColor: accent,
    primaryContrastingColor: CupertinoColors.white,
    scaffoldBackgroundColor: backgroundDark,
    barBackgroundColor: Color(0xD90E0B18),
    textTheme: CupertinoTextThemeData(
      primaryColor: accent,
      textStyle: TextStyle(
        inherit: false,
        color: labelPrimaryDark,
        fontSize: 16,
        letterSpacing: -0.2,
      ),
      actionTextStyle: TextStyle(
        inherit: false,
        color: accent,
        fontSize: 17,
        letterSpacing: -0.41,
      ),
      navActionTextStyle: TextStyle(
        inherit: false,
        color: accent,
        fontSize: 17,
        letterSpacing: -0.41,
      ),
      navLargeTitleTextStyle: TextStyle(
        inherit: false,
        color: labelPrimaryDark,
        fontSize: 34,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
      ),
      navTitleTextStyle: TextStyle(
        inherit: false,
        color: labelPrimaryDark,
        fontSize: 17,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
      ),
      tabLabelTextStyle: TextStyle(
        inherit: false,
        fontSize: 10,
        fontWeight: FontWeight.w500,
      ),
    ),
  );

  static const CupertinoThemeData lightTheme = CupertinoThemeData(
    brightness: Brightness.light,
    primaryColor: accent,
    primaryContrastingColor: CupertinoColors.white,
    scaffoldBackgroundColor: backgroundLight,
    barBackgroundColor: Color(0xD9F9F9FB),
    textTheme: CupertinoTextThemeData(
      primaryColor: accent,
      textStyle: TextStyle(
        inherit: false,
        color: labelPrimaryLight,
        fontSize: 16,
        letterSpacing: -0.2,
      ),
      actionTextStyle: TextStyle(
        inherit: false,
        color: accent,
        fontSize: 17,
        letterSpacing: -0.41,
      ),
      navActionTextStyle: TextStyle(
        inherit: false,
        color: accent,
        fontSize: 17,
        letterSpacing: -0.41,
      ),
      navLargeTitleTextStyle: TextStyle(
        inherit: false,
        color: labelPrimaryLight,
        fontSize: 34,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
      ),
      navTitleTextStyle: TextStyle(
        inherit: false,
        color: labelPrimaryLight,
        fontSize: 17,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
      ),
      tabLabelTextStyle: TextStyle(
        inherit: false,
        fontSize: 10,
        fontWeight: FontWeight.w500,
      ),
    ),
  );
}
