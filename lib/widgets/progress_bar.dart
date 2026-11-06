import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class DevProgressBar extends StatelessWidget {
  final double percentage; // 0.0 to 100.0 or 0.0 to 1.0
  final double height;
  final Color? trackColor;
  final Color? progressColor;

  const DevProgressBar({
    super.key,
    required this.percentage,
    this.height = 6.0,
    this.trackColor,
    this.progressColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final clamped = (percentage > 1.0 ? percentage / 100.0 : percentage).clamp(
      0.0,
      1.0,
    );

    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: trackColor ?? (isDark ? const Color(0xFF2E2F29) : AppColors.ink),
        borderRadius: BorderRadius.circular(99),
      ),
      alignment: Alignment.centerLeft,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            width: constraints.maxWidth * clamped,
            height: height,
            decoration: BoxDecoration(
              color: progressColor ?? AppColors.lime,
              borderRadius: BorderRadius.circular(99),
            ),
          );
        },
      ),
    );
  }
}
