import 'package:flutter/material.dart';
import 'app_colors.dart';
ThemeData buildKafafTheme() {
  final base = ThemeData(useMaterial3: true, fontFamily: 'NotoSansArabic');
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.cream,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.olive, primary: AppColors.olive,
      secondary: AppColors.gold, surface: AppColors.card),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.wood, foregroundColor: AppColors.goldLight,
      centerTitle: true, elevation: 0),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.olive, foregroundColor: AppColors.white,
        minimumSize: const Size.fromHeight(52),
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14)))),
    inputDecorationTheme: InputDecorationTheme(
      filled: true, fillColor: AppColors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.beige))),
    cardTheme: CardThemeData(color: AppColors.card, elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
  );
}
const titleFont = 'Amiri';
