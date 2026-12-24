import 'package:divineesoft_gym_pro_app/app/app_colors.dart';
import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  // Legacy WebView palette (preserved for WebViewScreen compatibility)
  static const Color navy = AppColors.navy;
  static const Color surface = AppColors.surface;
  static const Color blue = AppColors.blue;
  static const Color cyan = AppColors.cyan;

  // Iron Man Gym / GymPro Design Tokens
  static const Color background = AppColors.background;
  static const Color card = AppColors.card;
  static const Color secondary = AppColors.secondary;
  static const Color primary = AppColors.primary;
  static const Color primaryDeep = AppColors.primaryDeep;
  static const Color foreground = AppColors.foreground;
  static const Color mutedText = AppColors.mutedText;
  static const Color border = AppColors.border;

  static const String displayFont = 'Bebas Neue';
  static const String bodyFont = 'Barlow';

  static TextStyle displayStyle({
    double fontSize = 32,
    FontWeight fontWeight = FontWeight.w700,
    Color color = foreground,
    double letterSpacing = 1.1,
    double? height,
  }) {
    return TextStyle(
      fontFamily: displayFont,
      fontFamilyFallback: const ['Barlow', 'sans-serif'],
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  static TextStyle bodyStyle({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    Color color = mutedText,
    double? letterSpacing,
    double? height,
  }) {
    return TextStyle(
      fontFamily: bodyFont,
      fontFamilyFallback: const ['sans-serif'],
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  static ThemeData get dark {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      fontFamily: bodyFont,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        secondary: secondary,
        surface: card,
        onSurface: foreground,
        error: Color(0xFFFF5C68),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: foreground,
        elevation: 0,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: primary),
    );
  }

  /// Light theme used by the Member Portal, which renders light surfaces
  /// inside the otherwise dark app. Scoping this to the portal prevents the
  /// dark [ColorScheme] from bleeding into light widgets (NavigationBar,
  /// FilledButton, plain Text, Divider, Switch, Chip, ...).
  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.lightBackground,
      fontFamily: bodyFont,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        onPrimary: AppColors.foreground,
        primaryContainer: Color(0xFFFFDAD6),
        onPrimaryContainer: AppColors.primaryDeep,
        secondary: AppColors.lightMuted,
        onSecondary: AppColors.foreground,
        secondaryContainer: Color(0xFFFFDAD6),
        onSecondaryContainer: AppColors.primary,
        surface: AppColors.lightSurface,
        onSurface: AppColors.lightInk,
        onSurfaceVariant: AppColors.lightMuted,
        error: AppColors.error,
        onError: AppColors.foreground,
        outline: AppColors.lightBorder,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.lightInk,
        foregroundColor: AppColors.foreground,
        elevation: 0,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.lightBorder,
        thickness: 1,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.lightInk,
        contentTextStyle: TextStyle(color: AppColors.foreground),
      ),
    );
  }
}
