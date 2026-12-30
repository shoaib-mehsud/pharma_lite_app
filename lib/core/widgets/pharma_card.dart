import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Clean elevated-free surface card for PharmaLite POS.
///
/// Uses `#FFFFFF` surface fill, `16px` border radius, `1px` `#E2E8F0` hairline
/// border, and an ultra-subtle ambient shadow (`Color(0x060F172A)`,
/// `blurRadius: 16`, `offset: Offset(0, 4)`).
class PharmaCard extends StatelessWidget {
  const PharmaCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppTokens.spaceLg),
    this.margin,
    this.onTap,
    this.color = AppTokens.surface,
    this.borderColor = AppTokens.border,
    this.borderRadius = AppTokens.radiusCard,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Color color;
  final Color borderColor;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final content = padding != null
        ? Padding(padding: padding!, child: child)
        : child;

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: color,
        borderRadius: radius,
        border: Border.all(color: borderColor, width: 1),
        boxShadow: AppTokens.cardShadow,
      ),
      child: onTap != null
          ? Material(
              color: Colors.transparent,
              borderRadius: radius,
              child: InkWell(
                borderRadius: radius,
                onTap: onTap,
                child: content,
              ),
            )
          : content,
    );
  }
}
