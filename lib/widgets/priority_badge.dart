import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class PriorityBadge extends StatelessWidget {
  final String priority; // 'High', 'Medium', 'Low'

  const PriorityBadge({super.key, required this.priority});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Color bg;
    Color text;
    Border? border;

    switch (priority.toLowerCase()) {
      case 'high':
        bg = isDark ? Colors.white : AppColors.ink;
        text = isDark ? AppColors.ink : Colors.white;
        border = null;
        break;
      case 'medium':
        bg = AppColors.lime;
        text = AppColors.ink;
        border = null;
        break;
      case 'low':
      default:
        bg = Colors.transparent;
        text = isDark ? AppColors.mutedDark : const Color(0xFF555555);
        border = Border.all(
          color: isDark ? const Color(0xFF4A4B42) : const Color(0xFFA9A9B0),
          width: 1,
        );
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
        border: border,
      ),
      child: Text(
        priority,
        style: TextStyle(
          color: text,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
