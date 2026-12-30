import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';

enum StockStatusType { inStock, lowStock, nearExpiry, expired }

/// Pill-shaped operational status chip matching Stitch DESIGN.md.
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status, this.customLabel});

  final StockStatusType status;
  final String? customLabel;

  @override
  Widget build(BuildContext context) {
    final config = _configFor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: config.background,
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
        border: Border.all(color: config.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(config.icon, size: 12, color: config.foreground),
          const SizedBox(width: 4),
          Text(
            customLabel ?? config.label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: config.foreground,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  _BadgeStyle _configFor(StockStatusType type) {
    switch (type) {
      case StockStatusType.inStock:
        return const _BadgeStyle(
          label: 'In Stock',
          background: AppColors.successSurface,
          foreground: AppColors.success,
          border: AppColors.primaryLight,
          icon: Icons.check_circle_outline,
        );
      case StockStatusType.lowStock:
        return const _BadgeStyle(
          label: 'Low Stock',
          background: AppColors.warningSurface,
          foreground: AppColors.warningText,
          border: AppColors.warningBorder,
          icon: Icons.inventory_2_outlined,
        );
      case StockStatusType.nearExpiry:
        return const _BadgeStyle(
          label: 'Near Expiry',
          background: AppColors.warningSurface,
          foreground: AppColors.warningText,
          border: AppColors.warningBorder,
          icon: Icons.schedule,
        );
      case StockStatusType.expired:
        return const _BadgeStyle(
          label: 'Expired',
          background: AppColors.errorSurface,
          foreground: AppColors.errorDeep,
          border: AppColors.errorBorder,
          icon: Icons.error_outline,
        );
    }
  }
}

class _BadgeStyle {
  const _BadgeStyle({
    required this.label,
    required this.background,
    required this.foreground,
    required this.border,
    required this.icon,
  });

  final String label;
  final Color background;
  final Color foreground;
  final Color border;
  final IconData icon;
}
