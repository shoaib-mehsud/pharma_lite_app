import 'package:flutter/material.dart';

import 'app_tokens.dart';

/// Backward-compatible color alias class forwarding to [AppTokens].
///
/// Prefer using [AppTokens] directly in new code and upgraded screens.
class AppColors {
  AppColors._();

  // Brand & Action Tones
  static const Color primary = AppTokens.primary;
  static const Color primaryDark = AppTokens.primaryDark;
  static const Color primaryDeep = AppTokens.primaryDark;
  static const Color primaryLight = AppTokens.primarySoft;
  static const Color primaryFixed = AppTokens.primaryAccentDot;
  static const Color onPrimary = AppTokens.onPrimary;

  // Canvas & Surfaces
  static const Color background = AppTokens.scaffoldBg;
  static const Color surface = AppTokens.surface;
  static const Color surfaceTint = AppTokens.primarySoft;
  static const Color surfaceVariant = AppTokens.primarySoft;
  static const Color surfaceContainer = AppTokens.surfaceMuted;
  static const Color surfaceContainerHigh = AppTokens.border;

  // Text Hierarchy
  static const Color textPrimary = AppTokens.textPrimary;
  static const Color textSecondary = AppTokens.textSecondary;
  static const Color textMuted = AppTokens.textMuted;

  // Borders & Dividers
  static const Color border = AppTokens.border;
  static const Color outline = AppTokens.textSecondary;
  static const Color outlineVariant = AppTokens.inputBorder;

  // Semantic Status Colors
  static const Color success = AppTokens.success;
  static const Color successSurface = AppTokens.successSoft;

  static const Color warning = AppTokens.warning;
  static const Color warningText = AppTokens.warningText;
  static const Color warningSurface = AppTokens.warningSoft;
  static const Color warningBorder = AppTokens.warningBorder;

  static const Color error = AppTokens.error;
  static const Color errorDeep = AppTokens.error;
  static const Color errorSurface = AppTokens.errorSoft;
  static const Color errorBorder = AppTokens.errorBorder;
}
