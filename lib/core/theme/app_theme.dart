import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_tokens.dart';

/// Material 3 Light Mode theme for PharmaLite POS.
///
/// Uses `Plus Jakarta Sans` for headings/buttons and `Inter` for
/// labels, inputs, body copy, and numeric displays.
class AppTheme {
  AppTheme._();

  static const double radiusSm = AppTokens.radiusChip;
  static const double radiusMd = AppTokens.radiusInput;
  static const double radiusLg = AppTokens.radiusCard;
  static const double radiusPill = AppTokens.radiusPill;

  static TextTheme _buildTextTheme() {
    final interBase = GoogleFonts.interTextTheme().apply(
      bodyColor: AppTokens.textPrimary,
      displayColor: AppTokens.textPrimary,
    );

    return interBase.copyWith(
      displayLarge: GoogleFonts.plusJakartaSans(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
        color: AppTokens.textPrimary,
      ),
      displayMedium: GoogleFonts.plusJakartaSans(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: AppTokens.textPrimary,
      ),
      displaySmall: GoogleFonts.plusJakartaSans(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        color: AppTokens.textPrimary,
      ),
      headlineLarge: GoogleFonts.plusJakartaSans(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: AppTokens.textPrimary,
      ),
      headlineMedium: GoogleFonts.plusJakartaSans(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.25,
        color: AppTokens.textPrimary,
      ),
      headlineSmall: GoogleFonts.plusJakartaSans(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        color: AppTokens.textPrimary,
      ),
      titleLarge: GoogleFonts.plusJakartaSans(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppTokens.textPrimary,
      ),
      titleMedium: GoogleFonts.plusJakartaSans(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: AppTokens.textPrimary,
      ),
      titleSmall: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppTokens.textPrimary,
      ),
      bodyLarge: GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: AppTokens.textPrimary,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: AppTokens.textPrimary,
      ),
      bodySmall: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: AppTokens.textSecondary,
      ),
      labelLarge: GoogleFonts.plusJakartaSans(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: AppTokens.textPrimary,
      ),
      labelMedium: GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppTokens.textLabel,
      ),
      labelSmall: GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: AppTokens.textSecondary,
      ),
    );
  }

  static ThemeData get lightTheme {
    final textTheme = _buildTextTheme();

    const colorScheme = ColorScheme.light(
      primary: AppTokens.primary,
      onPrimary: AppTokens.onPrimary,
      primaryContainer: AppTokens.primarySoft,
      onPrimaryContainer: AppTokens.primaryDark,
      secondary: AppTokens.primaryDark,
      onSecondary: AppTokens.onPrimary,
      secondaryContainer: AppTokens.surfaceMuted,
      onSecondaryContainer: AppTokens.textPrimary,
      surface: AppTokens.surface,
      onSurface: AppTokens.textPrimary,
      onSurfaceVariant: AppTokens.textSecondary,
      error: AppTokens.error,
      onError: AppTokens.onPrimary,
      errorContainer: AppTokens.errorSoft,
      onErrorContainer: AppTokens.error,
      outline: AppTokens.border,
      outlineVariant: AppTokens.inputBorder,
    );

    final buttonTextStyle = GoogleFonts.plusJakartaSans(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.1,
    );

    final inputBorderShape = BorderRadius.circular(AppTokens.radiusInput);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppTokens.scaffoldBg,
      textTheme: textTheme,
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (_) => const Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 18,
          color: AppTokens.textPrimary,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppTokens.scaffoldBg,
        foregroundColor: AppTokens.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
          color: AppTokens.textPrimary,
        ),
        iconTheme: const IconThemeData(color: AppTokens.textPrimary),
      ),
      cardTheme: CardThemeData(
        color: AppTokens.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
          side: const BorderSide(color: AppTokens.border, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppTokens.border,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: AppTokens.inputContentPadding,
        hintStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppTokens.textMuted,
        ),
        labelStyle: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppTokens.textLabel,
        ),
        floatingLabelStyle: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppTokens.primary,
        ),
        prefixIconColor: WidgetStateColor.resolveWith((states) {
          if (states.contains(WidgetState.focused)) {
            return AppTokens.primary;
          }
          return AppTokens.textSecondary;
        }),
        // Keep suffix icons (e.g. password visibility toggles) muted slate
        // even in error state so they never look broken.
        suffixIconColor: WidgetStateColor.resolveWith(
          (_) => AppTokens.textSecondary,
        ),
        errorStyle: GoogleFonts.inter(
          fontSize: 11.5,
          fontWeight: FontWeight.w500,
          color: AppTokens.error,
          height: 1.25,
        ),
        errorMaxLines: 2,
        border: OutlineInputBorder(
          borderRadius: inputBorderShape,
          borderSide: const BorderSide(color: AppTokens.inputBorder, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: inputBorderShape,
          borderSide: const BorderSide(color: AppTokens.inputBorder, width: 1),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: inputBorderShape,
          borderSide: const BorderSide(color: AppTokens.border, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: inputBorderShape,
          borderSide: const BorderSide(color: AppTokens.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: inputBorderShape,
          borderSide: const BorderSide(color: AppTokens.error, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: inputBorderShape,
          borderSide: const BorderSide(color: AppTokens.error, width: 1.2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style:
            FilledButton.styleFrom(
              backgroundColor: AppTokens.primary,
              foregroundColor: AppTokens.onPrimary,
              disabledBackgroundColor: AppTokens.border,
              disabledForegroundColor: AppTokens.textSecondary,
              elevation: 0,
              minimumSize: const Size(double.infinity, AppTokens.buttonHeight),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTokens.radiusButton),
              ),
              textStyle: buttonTextStyle,
            ).copyWith(
              overlayColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.pressed)) {
                  return AppTokens.primaryDark.withValues(alpha: 0.25);
                }
                return null;
              }),
            ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTokens.primary,
          foregroundColor: AppTokens.onPrimary,
          disabledBackgroundColor: AppTokens.border,
          disabledForegroundColor: AppTokens.textSecondary,
          elevation: 0,
          minimumSize: const Size(double.infinity, AppTokens.buttonHeight),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusButton),
          ),
          textStyle: buttonTextStyle,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppTokens.primary,
          backgroundColor: AppTokens.surface,
          side: const BorderSide(color: AppTokens.border, width: 1),
          minimumSize: const Size(double.infinity, AppTokens.buttonHeight),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusButton),
          ),
          textStyle: buttonTextStyle,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppTokens.primary,
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppTokens.surface,
        selectedColor: AppTokens.primarySoft,
        side: const BorderSide(color: AppTokens.border, width: 1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusChip),
        ),
        labelStyle: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppTokens.textPrimary,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppTokens.surface,
        elevation: 0,
        height: 68,
        indicatorColor: AppTokens.primarySoft,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return GoogleFonts.inter(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? AppTokens.primary : AppTokens.textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 22,
            color: isSelected ? AppTokens.primary : AppTokens.textSecondary,
          );
        }),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: AppTokens.surface,
        selectedItemColor: AppTokens.primary,
        unselectedItemColor: AppTokens.textSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppTokens.textPrimary,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        contentTextStyle: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: Colors.white,
        ),
      ),
    );
  }
}
