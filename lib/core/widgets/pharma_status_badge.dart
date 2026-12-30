import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Semantic status variants for [PharmaStatusBadge].
enum PharmaBadgeStatus {
  inStock,
  active,
  lowStock,
  nearExpiry,
  expired,
  ownerOnly,
}

/// Unified semantic status pill (`7px` radius, `11.5px` `w600`).
class PharmaStatusBadge extends StatelessWidget {
  const PharmaStatusBadge({super.key, required this.status, this.label});

  const PharmaStatusBadge.inStock({super.key, this.label})
    : status = PharmaBadgeStatus.inStock;

  const PharmaStatusBadge.active({super.key, this.label})
    : status = PharmaBadgeStatus.active;

  const PharmaStatusBadge.lowStock({super.key, this.label})
    : status = PharmaBadgeStatus.lowStock;

  const PharmaStatusBadge.nearExpiry({super.key, this.label})
    : status = PharmaBadgeStatus.nearExpiry;

  const PharmaStatusBadge.expired({super.key, this.label})
    : status = PharmaBadgeStatus.expired;

  const PharmaStatusBadge.ownerOnly({super.key, this.label})
    : status = PharmaBadgeStatus.ownerOnly;

  final PharmaBadgeStatus status;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final spec = _BadgeSpec.fromStatus(status, label);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: spec.background,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: spec.border, width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (spec.icon != null) ...[
            Icon(spec.icon, size: 12, color: spec.foreground),
            const SizedBox(width: 4),
          ],
          Text(
            spec.text,
            style: GoogleFonts.inter(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              height: 1.15,
              color: spec.foreground,
            ),
          ),
        ],
      ),
    );
  }
}

class _BadgeSpec {
  const _BadgeSpec({
    required this.text,
    required this.background,
    required this.border,
    required this.foreground,
    this.icon,
  });

  final String text;
  final Color background;
  final Color border;
  final Color foreground;
  final IconData? icon;

  factory _BadgeSpec.fromStatus(PharmaBadgeStatus status, String? customLabel) {
    switch (status) {
      case PharmaBadgeStatus.inStock:
        return _BadgeSpec(
          text: customLabel ?? 'In Stock',
          background: const Color(0xFFECFDF5),
          border: const Color(0xFFA7F3D0),
          foreground: const Color(0xFF047857),
        );
      case PharmaBadgeStatus.active:
        return _BadgeSpec(
          text: customLabel ?? 'Active',
          background: const Color(0xFFECFDF5),
          border: const Color(0xFFA7F3D0),
          foreground: const Color(0xFF047857),
        );
      case PharmaBadgeStatus.lowStock:
        return _BadgeSpec(
          text: customLabel ?? 'Low Stock',
          background: const Color(0xFFFFFBEB),
          border: const Color(0xFFFDE68A),
          foreground: const Color(0xFFB45309),
        );
      case PharmaBadgeStatus.nearExpiry:
        return _BadgeSpec(
          text: customLabel ?? 'Near Expiry',
          background: const Color(0xFFFFF7ED),
          border: const Color(0xFFFED7AA),
          foreground: const Color(0xFFC2410C),
        );
      case PharmaBadgeStatus.expired:
        return _BadgeSpec(
          text: customLabel ?? 'Expired',
          background: const Color(0xFFFEF2F2),
          border: const Color(0xFFFECACA),
          foreground: const Color(0xFFDC2626),
        );
      case PharmaBadgeStatus.ownerOnly:
        return _BadgeSpec(
          text: customLabel ?? 'Owner Only',
          background: const Color(0xFFF1F5F9),
          border: const Color(0xFFE2E8F0),
          foreground: const Color(0xFF64748B),
          icon: Icons.lock_outline_rounded,
        );
    }
  }
}
