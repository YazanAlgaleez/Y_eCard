import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_effects.dart';
import 'app_text_styles.dart';

export 'app_colors.dart';
export 'app_effects.dart';
export 'app_fonts.dart';
export 'app_text_styles.dart';

/// Shared spacing, corner radii, and component dimensions.
abstract final class AppDimensions {
  static const double screenHorizontalPadding = 16.0;
  static const double sectionSpacing = 16.0;
  static const double itemSpacing = 12.0;
  static const double smallSpacing = 8.0;
  static const double cardPadding = 14.0;

  static const double cardRadius = 20.0;
  static const double inputRadius = 16.0;
  static const double buttonRadius = 16.0;
  static const double chipRadius = 20.0;
  static const double badgeRadius = 12.0;

  static const double primaryButtonHeight = 50.0;
  static const double secondaryButtonHeight = 48.0;
}

/// Centralized light and dark ThemeData builder and definitions.
abstract final class AppTheme {
  static final ThemeData lightTheme = _buildTheme(
    brightness: Brightness.light,
    backgroundColor: AppColors.lightBackground,
    surfaceColor: AppColors.lightSurface,
    primaryTextColor: AppColors.lightTextPrimary,
    secondaryTextColor: AppColors.lightTextSecondary,
    borderColor: AppColors.lightBorder,
  );

  static final ThemeData darkTheme = _buildTheme(
    brightness: Brightness.dark,
    backgroundColor: AppColors.darkBackground,
    surfaceColor: AppColors.darkSurface,
    primaryTextColor: AppColors.darkTextPrimary,
    secondaryTextColor: AppColors.darkTextSecondary,
    borderColor: AppColors.darkBorder,
  );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required Color backgroundColor,
    required Color surfaceColor,
    required Color primaryTextColor,
    required Color secondaryTextColor,
    required Color borderColor,
  }) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: AppColors.primaryViolet,
      onPrimary: AppColors.pureWhite,
      secondary: AppColors.emeraldMint,
      onSecondary: AppColors.pureWhite,
      error: AppColors.accentRed,
      onError: AppColors.pureWhite,
      surface: surfaceColor,
      onSurface: primaryTextColor,
      outline: borderColor,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: backgroundColor,
      primaryColor: AppColors.primaryViolet,
      dividerColor: borderColor,
      colorScheme: colorScheme,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: ZoomPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: ZoomPageTransitionsBuilder(),
          TargetPlatform.linux: ZoomPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: backgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: primaryTextColor),
        titleTextStyle: AppTextStyles.titleLarge.copyWith(color: primaryTextColor),
      ),
      cardTheme: const CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: AppEffects.radius20,
        ),
      ),
      textTheme: _buildTextTheme(
        primaryTextColor: primaryTextColor,
        secondaryTextColor: secondaryTextColor,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.all(AppColors.primaryViolet),
          foregroundColor: WidgetStateProperty.all(AppColors.pureWhite),
          elevation: WidgetStateProperty.all(0),
          minimumSize: WidgetStateProperty.all(
            const Size(double.infinity, AppDimensions.primaryButtonHeight),
          ),
          shape: WidgetStateProperty.all(
            const RoundedRectangleBorder(
              borderRadius: AppEffects.radius16,
            ),
          ),
          textStyle: WidgetStateProperty.all(
            AppTextStyles.primaryButton,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStateProperty.all(primaryTextColor),
          minimumSize: WidgetStateProperty.all(
            const Size(double.infinity, AppDimensions.secondaryButtonHeight),
          ),
          side: WidgetStateProperty.all(BorderSide(color: borderColor)),
          shape: WidgetStateProperty.all(
            const RoundedRectangleBorder(
              borderRadius: AppEffects.radius16,
            ),
          ),
          textStyle: WidgetStateProperty.all(
            AppTextStyles.secondaryButton,
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color?>(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.emeraldMint
              : null,
        ),
        trackColor: WidgetStateProperty.resolveWith<Color?>(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.mintTrack
              : null,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: InputBorder.none,
        hintStyle: AppTextStyles.inputHint.copyWith(
          color: secondaryTextColor,
        ),
        prefixIconColor: secondaryTextColor,
      ),
      iconTheme: IconThemeData(color: primaryTextColor),
      dividerTheme: DividerThemeData(
        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        thickness: 1,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: AppEffects.radius12,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surfaceColor,
        shape: const RoundedRectangleBorder(
          borderRadius: AppEffects.radius20,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surfaceColor,
        shape: const RoundedRectangleBorder(
          borderRadius: AppEffects.bottomSheetRadius,
        ),
      ),
    );
  }

  static TextTheme _buildTextTheme({
    required Color primaryTextColor,
    required Color secondaryTextColor,
  }) {
    return TextTheme(
      headlineSmall: AppTextStyles.headlineSmall.copyWith(
        color: primaryTextColor,
      ),
      titleLarge: AppTextStyles.titleLarge.copyWith(
        color: primaryTextColor,
      ),
      titleMedium: AppTextStyles.titleMedium.copyWith(
        color: primaryTextColor,
      ),
      titleSmall: AppTextStyles.titleSmall.copyWith(
        color: primaryTextColor,
      ),
      bodyLarge: AppTextStyles.bodyLarge.copyWith(
        color: primaryTextColor,
      ),
      bodyMedium: AppTextStyles.bodyMedium.copyWith(
        color: primaryTextColor,
      ),
      bodySmall: AppTextStyles.bodySmall.copyWith(
        color: secondaryTextColor,
      ),
      labelMedium: AppTextStyles.labelMedium.copyWith(
        color: primaryTextColor,
      ),
    );
  }
}
