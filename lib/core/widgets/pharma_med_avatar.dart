import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Dynamic dosage-form icon avatar for medicines (`42x42`, `10px` radius).
///
/// Maps `Tablet`, `Capsule`, `Syrup`, and `Injection` to distinct icons, and
/// switches to a soft red warning tint (`#FEF2F2` / `#DC2626`) when [isExpired]
/// is `true`.
class PharmaMedAvatar extends StatelessWidget {
  const PharmaMedAvatar({
    super.key,
    required this.dosageForm,
    this.isExpired = false,
    this.size = 42,
    this.borderRadius = 10,
  });

  final String dosageForm;
  final bool isExpired;
  final double size;
  final double borderRadius;

  IconData _iconForDosageForm(String form) {
    switch (form.trim().toLowerCase()) {
      case 'tablet':
      case 'tablets':
        return Icons.medication_rounded;
      case 'capsule':
      case 'capsules':
        return Icons.grain_rounded;
      case 'syrup':
      case 'syrups':
      case 'suspension':
      case 'drops':
        return Icons.local_drink_rounded;
      case 'injection':
      case 'injections':
        return Icons.vaccines_rounded;
      default:
        return Icons.medication_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = isExpired ? AppTokens.errorSoft : AppTokens.primarySoft;
    final iconColor = isExpired ? AppTokens.error : AppTokens.primary;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Center(
        child: Icon(
          _iconForDosageForm(dosageForm),
          size: size * 0.50,
          color: iconColor,
        ),
      ),
    );
  }
}
