// ============================================================
// core/theme/app_theme.dart
// نسخة مصححة: لا تعتمد على تحميل خط من الإنترنت (GoogleFonts)
// لتجنب ظهور رموز غريبة قبل اكتمال تحميل الخط على الويب.
// تستخدم خطوط النظام (Arabic-aware system font stack) مباشرة.
// ============================================================

import 'package:flutter/material.dart';

class AppColors {
  static const Color darkBlue = Color(0xFF0D1B3E);
  static const Color mediumBlue = Color(0xFF1A3066);
  static const Color lightBlue = Color(0xFF2B4DA1);
  static const Color gold = Color(0xFFD4AF37);
  static const Color lightGold = Color(0xFFE8C84A);
  static const Color darkGold = Color(0xFFB8962A);
  static const Color white = Color(0xFFFFFFFF);
  static const Color offWhite = Color(0xFFF5F0E8);
  static const Color lightGrey = Color(0xFFE8E8E8);
  static const Color grey = Color(0xFF9E9E9E);
  static const Color success = Color(0xFF2E7D32);
  static const Color error = Color(0xFFC62828);
  static const Color warning = Color(0xFFE65100);
  static const Color background = Color(0xFFF5F0E8);
}

class AppGradients {
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [AppColors.darkBlue, AppColors.mediumBlue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient goldGradient = LinearGradient(
    colors: [AppColors.darkGold, AppColors.gold, AppColors.lightGold],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient splashGradient = LinearGradient(
    colors: [AppColors.darkBlue, Color(0xFF0A1628), AppColors.mediumBlue],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

class AppTheme {
  /// سلسلة خطوط تدعم العربية والإنجليزية فوراً بدون تحميل من الشبكة.
  /// تعتمد على خطوط النظام المتاحة في المتصفح/الجهاز مباشرة،
  /// فلا تظهر رموز غريبة (tofu) أثناء انتظار تحميل خط خارجي.
  static const List<String> _fontFallback = [
    'Segoe UI',
    'Tahoma',
    'Arial',
    'Noto Sans Arabic',
    'Geeza Pro',
    'sans-serif',
  ];

  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        fontFamily: 'Segoe UI',
        fontFamilyFallback: _fontFallback,
        colorScheme: const ColorScheme(
          brightness: Brightness.light,
          primary: AppColors.darkBlue,
          onPrimary: AppColors.white,
          secondary: AppColors.gold,
          onSecondary: AppColors.darkBlue,
          error: AppColors.error,
          onError: AppColors.white,
          surface: AppColors.white,
          onSurface: AppColors.darkBlue,
        ),
        scaffoldBackgroundColor: AppColors.background,
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
              fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.darkBlue, fontFamilyFallback: _fontFallback),
          headlineMedium: TextStyle(
              fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.darkBlue, fontFamilyFallback: _fontFallback),
          titleLarge: TextStyle(
              fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.darkBlue, fontFamilyFallback: _fontFallback),
          bodyLarge: TextStyle(fontSize: 15, color: AppColors.darkBlue, fontFamilyFallback: _fontFallback),
          bodyMedium: TextStyle(fontSize: 14, color: AppColors.darkBlue, fontFamilyFallback: _fontFallback),
          labelLarge: TextStyle(
              fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.white, fontFamilyFallback: _fontFallback),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.darkBlue,
          foregroundColor: AppColors.gold,
          elevation: 0,
          titleTextStyle: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: AppColors.gold,
              fontFamily: 'Segoe UI',
              fontFamilyFallback: _fontFallback),
          iconTheme: IconThemeData(color: AppColors.gold),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.gold,
            foregroundColor: AppColors.darkBlue,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            textStyle: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.bold, fontFamilyFallback: _fontFallback),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.darkBlue,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle: const TextStyle(fontSize: 15, fontFamilyFallback: _fontFallback),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.lightGrey),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.lightGrey),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.gold, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.error),
          ),
          labelStyle: const TextStyle(color: AppColors.grey, fontFamilyFallback: _fontFallback),
          prefixIconColor: AppColors.gold,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        cardTheme: CardTheme(
          color: AppColors.white,
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          shadowColor: AppColors.darkBlue.withOpacity(0.12),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: AppColors.darkBlue,
          selectedItemColor: AppColors.gold,
          unselectedItemColor: AppColors.grey,
          elevation: 8,
        ),
        chipTheme: ChipThemeData(
          backgroundColor: AppColors.offWhite,
          selectedColor: AppColors.gold,
          labelStyle: const TextStyle(fontSize: 12, fontFamilyFallback: _fontFallback),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: AppColors.gold,
          foregroundColor: AppColors.darkBlue,
        ),
      );
}
