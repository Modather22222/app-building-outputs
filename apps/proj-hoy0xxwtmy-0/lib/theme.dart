import 'package:flutter/material.dart';

const Color kGold = Color(0xFFC9A24B);
const Color kGoldDeep = Color(0xFF8A6D1F);
const Color kGoldSoft = Color(0xFFE7CE8F);
const Color kInk = Color(0xFF1D1B16);
const Color kPaper = Color(0xFFF8F6F1);
const Color kCardLight = Color(0xFFFFFFFF);
const Color kLineLight = Color(0xFFE9E3D5);
const Color kNight = Color(0xFF0D0E12);
const Color kCardNight = Color(0xFF151821);
const Color kLineNight = Color(0xFF242835);
const Color kTextNight = Color(0xFFEDE7D8);
const Color kMutedLight = Color(0xFF6E6A5F);
const Color kMutedNight = Color(0xFF9C978B);

Color fgColor(bool isDark) => isDark ? kTextNight : kInk;
Color mutedColor(bool isDark) => isDark ? kMutedNight : kMutedLight;
Color cardColor(bool isDark) => isDark ? kCardNight : kCardLight;
Color lineColor(bool isDark) => isDark ? kLineNight : kLineLight;
Color goldColor(bool isDark) => isDark ? kGoldSoft : kGoldDeep;

TextStyle headlineStyle(bool isDark, {double size = 18, double height = 1.35}) =>
    TextStyle(
      fontFamily: 'serif',
      fontSize: size,
      height: height,
      fontWeight: FontWeight.w700,
      color: fgColor(isDark),
    );

ThemeData buildNewsyTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: kGold,
    brightness: brightness,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: isDark ? kNight : kPaper,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      foregroundColor: fgColor(isDark),
      titleTextStyle: TextStyle(
        fontFamily: 'serif',
        fontSize: 23,
        fontWeight: FontWeight.w800,
        color: fgColor(isDark),
      ),
    ),
  );
}
