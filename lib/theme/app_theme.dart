import 'package:flutter/material.dart';

import 'app_colors.dart';

// Screens inherit these colors and styles through MaterialApp.
final appTheme = ThemeData(
  fontFamily: 'WorkSans',
  colorScheme: const ColorScheme.light(
    primary: AppColors.purple,
    onPrimary: AppColors.white,
    secondary: AppColors.green,
    onSecondary: AppColors.darkGray,
    surface: AppColors.white,
    onSurface: AppColors.darkGray,
    error: AppColors.error,
  ),
  scaffoldBackgroundColor: AppColors.white,
  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
    backgroundColor: AppColors.white,
    selectedItemColor: AppColors.purple,
    unselectedItemColor: AppColors.gray,
    selectedLabelStyle: TextStyle(
      fontFamily: 'WorkSans',
      fontWeight: FontWeight.w600,
    ),
    unselectedLabelStyle: TextStyle(fontFamily: 'WorkSans'),
    elevation: 4,
  ),
  textTheme: const TextTheme(
    titleLarge: TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w700,
      color: AppColors.purple,
    ),
    headlineLarge: TextStyle(
      fontSize: 34,
      height: 1.15,
      fontWeight: FontWeight.w700,
      color: AppColors.darkGray,
    ),
    headlineMedium: TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.w700,
      color: AppColors.darkGray,
    ),
    labelLarge: TextStyle(
      fontFamily: 'WorkSans',
      fontSize: 15,
      fontWeight: FontWeight.w700,
      color: AppColors.purple,
    ),
    titleMedium: TextStyle(
      fontFamily: 'WorkSans',
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: AppColors.darkGray,
    ),
    labelMedium: TextStyle(
      fontFamily: 'WorkSans',
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: AppColors.darkGray,
    ),
    bodyMedium: TextStyle(fontSize: 16, color: AppColors.gray),
    bodySmall: TextStyle(
      fontFamily: 'WorkSans',
      fontSize: 13,
      height: 1.4,
      color: AppColors.gray,
    ),
  ),
  cardTheme: CardThemeData(
    color: AppColors.white,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 12),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: AppColors.lightGray),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    hintStyle: const TextStyle(color: AppColors.gray),
    helperStyle: const TextStyle(fontSize: 12, height: 1.2),
    errorStyle: const TextStyle(fontSize: 12, height: 1.2),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.lightGray),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.purple, width: 2),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.error),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.error, width: 2),
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.purple,
      foregroundColor: AppColors.white,
      elevation: 0,
      minimumSize: const Size(double.infinity, 54),
      textStyle: const TextStyle(
        fontFamily: 'WorkSans',
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: AppColors.purple,
    foregroundColor: AppColors.white,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    centerTitle: true,
    titleTextStyle: TextStyle(
      fontFamily: 'WorkSans',
      fontSize: 24,
      fontWeight: FontWeight.w600,
      color: AppColors.white,
    ),
  ),
);
