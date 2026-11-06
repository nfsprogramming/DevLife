import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final VoidCallback? onTap;

  const StatusBadge({super.key, required this.status, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Color dotColor;
    switch (status.toLowerCase()) {
      case 'live':
      case 'completed':
        dotColor = AppColors.statusLive;
        break;
      case 'building':
      case 'active':
        dotColor = AppColors.statusBuilding;
        break;
      case 'down':
        dotColor = AppColors.statusDown;
        break;
      case 'planned':
      case 'not set':
      default:
        dotColor = AppColors.statusNotSet;
        break;
    }

    final badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: isDark ? const Color(0xFF4A4B42) : const Color(0xFFC4C4BC),
          width: 1,
          style: BorderStyle.solid,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            status,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.textDark : const Color(0xFF333333),
            ),
          ),
        ],
      ),
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(99),
        child: badge,
      );
    }
    return badge;
  }
}
