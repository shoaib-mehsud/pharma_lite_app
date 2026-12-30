import 'package:flutter/material.dart';

/// Centralized design tokens for PharmaLite POS.
///
/// Material 3 light theme palette built around Deep Emerald (`#0F7B55`)
/// and cool Slate neutrals (`#F8FAFC` / `#0F172A`).
class AppTokens {
  AppTokens._();

  // Brand identity
  static const String appName = 'PharmaLite';
  static const String brandBadge = 'POS';
  static const String brandTagline = 'Pharmacy Management, Made Simple';

  // Core Brand Colors
  static const Color primary = Color(0xFF0F7B55); // Deep Emerald
  static const Color primaryDark = Color(0xFF095439); // Pressed / Splash end
  static const Color primarySoft = Color(0xFFE6F4EE); // Soft mint tint
  static const Color primaryAccentDot = Color(0xFF6EE7B7); // Subtle mint dot
  static const Color onPrimary = Color(0xFFFFFFFF);

  // Canvas & Surfaces
  static const Color scaffoldBg = Color(0xFFF8FAFC); // Clean cool slate
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF1F5F9);

  // Borders & Dividers
  static const Color border = Color(0xFFE2E8F0); // 1px hairline border
  static const Color inputBorder = Color(0xFFCBD5E1); // Enabled input border

  // Text Hierarchy
  static const Color textPrimary = Color(0xFF0F172A); // Deep slate
  static const Color textLabel = Color(0xFF334155); // Input label slate
  static const Color textSecondary = Color(0xFF64748B); // Muted slate
  static const Color textMuted = Color(0xFF94A3B8);

  // Semantic Colors
  static const Color error = Color(0xFFDC2626); // Crisp red
  static const Color errorSoft = Color(0xFFFEF2F2);
  static const Color errorBorder = Color(0x33DC2626);

  static const Color success = primary;
  static const Color successSoft = primarySoft;

  static const Color warning = Color(0xFFD97706);
  static const Color warningText = Color(0xFFB45309);
  static const Color warningSoft = Color(0xFFFFFBEB);
  static const Color warningBorder = Color(0x40D97706);

  // Radii
  static const double radiusChip = 8.0; // Chips / Badges
  static const double radiusInput = 12.0; // Inputs & Primary Buttons
  static const double radiusButton = 12.0;
  static const double radiusLogo = 14.0; // Brand squircle mark
  static const double radiusCard = 16.0; // Cards / Containers
  static const double radiusPill = 9999.0;

  // Sizing & Spacing
  static const double buttonHeight = 52.0;
  static const double space2xs = 4.0;
  static const double spaceXs = 6.0;
  static const double spaceSm = 8.0;
  static const double spaceMd = 12.0;
  static const double spaceLg = 16.0;
  static const double spaceXl = 20.0;
  static const double space2xl = 24.0;
  static const double space3xl = 32.0;

  static const EdgeInsets inputContentPadding = EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 15,
  );

  // Elevation / Shadows
  static const Color cardShadowColor = Color(0x060F172A);
  static const List<BoxShadow> cardShadow = [
    BoxShadow(color: cardShadowColor, blurRadius: 16, offset: Offset(0, 4)),
  ];

  // Splash / Hero Gradient
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryDark],
  );
}
