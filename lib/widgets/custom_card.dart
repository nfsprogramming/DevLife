import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class DevCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool isDarkHero;
  final VoidCallback? onTap;
  final double borderRadius;
  final Color? customBackground;

  const DevCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.isDarkHero = false,
    this.onTap,
    this.borderRadius = 22,
    this.customBackground,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Color bg;
    Border? border;

    if (isDarkHero) {
      bg = AppColors.ink;
      border = isDark
          ? Border.all(color: const Color(0xFF33342E), width: 1)
          : null;
    } else {
      bg =
          customBackground ??
          (isDark ? AppColors.surfaceDark : AppColors.surfaceLight);
      border = Border.all(
        color: isDark ? AppColors.lineDark : AppColors.lineLight,
        width: 1,
      );
    }

    final content = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: padding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(borderRadius),
        border: border,
        boxShadow: isDarkHero
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.05 : 0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: child,
    );

    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          child: content,
        ),
      );
    }

    return content;
  }
}
