import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_tokens.dart';

/// Unified vector brand identity for PharmaLite POS.
///
/// Renders a rounded squircle icon mark (`#0F7B55`) with a crisp white medical
/// cross and subtle mint accent dot, optionally paired with the `PharmaLite`
/// wordmark, `POS` pill badge, and standardized tagline:
/// `"Pharmacy Management, Made Simple"`.
class PharmaBrandLogo extends StatelessWidget {
  const PharmaBrandLogo({
    super.key,
    this.markSize = 44,
    this.showTagline = false,
    this.inverted = false,
    this.fontSize = 20,
    this.crossAxisAlignment = CrossAxisAlignment.start,
  }) : _variant = _LogoVariant.horizontal;

  const PharmaBrandLogo.stacked({
    super.key,
    this.markSize = 64,
    this.showTagline = true,
    this.inverted = false,
    this.fontSize = 26,
    this.crossAxisAlignment = CrossAxisAlignment.center,
  }) : _variant = _LogoVariant.stacked;

  const PharmaBrandLogo.mark({
    super.key,
    this.markSize = 44,
    this.inverted = false,
  }) : showTagline = false,
       fontSize = 20,
       crossAxisAlignment = CrossAxisAlignment.center,
       _variant = _LogoVariant.markOnly;

  final double markSize;
  final bool showTagline;
  final bool inverted;
  final double fontSize;
  final CrossAxisAlignment crossAxisAlignment;
  final _LogoVariant _variant;

  @override
  Widget build(BuildContext context) {
    final mark = _BrandMark(size: markSize, inverted: inverted);

    if (_variant == _LogoVariant.markOnly) {
      return mark;
    }

    final wordmarkColor = inverted ? Colors.white : AppTokens.textPrimary;
    final badgeBg = inverted
        ? Colors.white.withValues(alpha: 0.16)
        : AppTokens.primarySoft;
    final badgeText = inverted ? Colors.white : AppTokens.primary;
    final taglineColor = inverted
        ? Colors.white.withValues(alpha: 0.82)
        : AppTokens.textSecondary;

    final wordmarkRow = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          AppTokens.appName,
          style: GoogleFonts.plusJakartaSans(
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
            height: 1.1,
            color: wordmarkColor,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: badgeBg,
            borderRadius: BorderRadius.circular(AppTokens.radiusChip),
          ),
          child: Text(
            AppTokens.brandBadge,
            style: GoogleFonts.inter(
              fontSize: (fontSize * 0.5).clamp(10.0, 12.0),
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: badgeText,
            ),
          ),
        ),
      ],
    );

    final textBlock = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: crossAxisAlignment,
      children: [
        wordmarkRow,
        if (showTagline) ...[
          const SizedBox(height: 4),
          Text(
            AppTokens.brandTagline,
            textAlign: _variant == _LogoVariant.stacked
                ? TextAlign.center
                : TextAlign.start,
            style: GoogleFonts.inter(
              fontSize: _variant == _LogoVariant.stacked ? 13 : 12,
              fontWeight: FontWeight.w500,
              color: taglineColor,
            ),
          ),
        ],
      ],
    );

    if (_variant == _LogoVariant.stacked) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [mark, const SizedBox(height: 16), textBlock],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        mark,
        const SizedBox(width: 12),
        Flexible(child: textBlock),
      ],
    );
  }
}

enum _LogoVariant { horizontal, stacked, markOnly }

class _BrandMark extends StatelessWidget {
  const _BrandMark({required this.size, required this.inverted});

  final double size;
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    final radius = (size / 44) * AppTokens.radiusLogo;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: inverted ? Colors.white : AppTokens.primary,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: inverted
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: CustomPaint(
        painter: _MedicalCrossPainter(
          crossColor: inverted ? AppTokens.primary : Colors.white,
          dotColor: inverted ? AppTokens.primary : AppTokens.primaryAccentDot,
        ),
      ),
    );
  }
}

class _MedicalCrossPainter extends CustomPainter {
  const _MedicalCrossPainter({
    required this.crossColor,
    required this.dotColor,
  });

  final Color crossColor;
  final Color dotColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;

    final armLength = w * 0.50;
    final armThickness = w * 0.19;
    final corner = Radius.circular(w * 0.055);

    final crossPaint = Paint()
      ..color = crossColor
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final horizontal = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(cx, cy),
        width: armLength,
        height: armThickness,
      ),
      corner,
    );
    final vertical = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(cx, cy),
        width: armThickness,
        height: armLength,
      ),
      corner,
    );

    canvas.drawRRect(horizontal, crossPaint);
    canvas.drawRRect(vertical, crossPaint);

    // Subtle mint accent dot in the upper-right quadrant.
    final dotPaint = Paint()
      ..color = dotColor
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawCircle(
      Offset(cx + armLength * 0.34, cy - armLength * 0.34),
      w * 0.068,
      dotPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _MedicalCrossPainter oldDelegate) {
    return oldDelegate.crossColor != crossColor ||
        oldDelegate.dotColor != dotColor;
  }
}
