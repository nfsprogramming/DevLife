import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

class AppBottomNavBar extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AppBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  State<AppBottomNavBar> createState() => _AppBottomNavBarState();
}

class _AppBottomNavBarState extends State<AppBottomNavBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  int _previousIndex = 0;
  int _targetIndex = 0;

  @override
  void initState() {
    super.initState();
    _previousIndex = widget.currentIndex;
    _targetIndex = widget.currentIndex;
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _animController.value = 1.0;
  }

  @override
  void didUpdateWidget(covariant AppBottomNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      _previousIndex = _targetIndex;
      _targetIndex = widget.currentIndex;
      _animController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final items = [
      _NavItem(icon: Icons.home_rounded, label: 'Home'),
      _NavItem(icon: Icons.check_box_outlined, label: 'Tasks'),
      _NavItem(icon: Icons.folder_open_rounded, label: 'Projects'),
      _NavItem(icon: Icons.terminal_rounded, label: 'Dev Hub'),
      _NavItem(icon: Icons.person_rounded, label: 'Workspace'),
    ];

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: RepaintBoundary(
          child: Container(
            height: 72,
            decoration: BoxDecoration(
              color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(99),
              border: Border.all(
                color: isDark ? AppColors.lineDark : AppColors.lineLight,
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final double totalWidth = constraints.maxWidth;
                final double slotWidth = totalWidth / items.length;
                const double normalSize = 52.0;

                // Compute center offsets for from & to slots
                final double fromCenter =
                    (_previousIndex * slotWidth) + (slotWidth / 2);
                final double toCenter =
                    (_targetIndex * slotWidth) + (slotWidth / 2);

                final double fromLeft = fromCenter - (normalSize / 2);
                final double fromRight = fromCenter + (normalSize / 2);
                final double toLeft = toCenter - (normalSize / 2);
                final double toRight = toCenter + (normalSize / 2);

                return Stack(
                  alignment: Alignment.center,
                  children: [
                    // Liquid Fluid Dock Indicator
                    AnimatedBuilder(
                      animation: _animController,
                      builder: (context, _) {
                        final double t = _animController.value;

                        // Viscous liquid elongation with damped recoil
                        double leadingT;
                        if (t < 0.65) {
                          leadingT = Curves.easeOutCubic.transform(t / 0.65);
                        } else {
                          final double settleT = (t - 0.65) / 0.35;
                          final double recoil =
                              math.sin(settleT * math.pi) *
                              0.045 *
                              (1.0 - settleT);
                          leadingT = 1.0 + recoil;
                        }

                        final double trailingT = Curves.easeInOutCubic
                            .transform(((t - 0.12) / 0.88).clamp(0.0, 1.0));

                        double left;
                        double right;

                        if (_targetIndex >= _previousIndex) {
                          // Moving Right: leading right edge shoots ahead, trailing left edge follows
                          right = ui.lerpDouble(fromRight, toRight, leadingT)!;
                          left = ui.lerpDouble(fromLeft, toLeft, trailingT)!;
                        } else {
                          // Moving Left: leading left edge shoots ahead, trailing right edge follows
                          left = ui.lerpDouble(fromLeft, toLeft, leadingT)!;
                          right = ui.lerpDouble(fromRight, toRight, trailingT)!;
                        }

                        final double currentWidth = (right - left).clamp(
                          normalSize,
                          totalWidth,
                        );
                        final double stretchExcess =
                            ((currentWidth - normalSize) / normalSize).clamp(
                              0.0,
                              1.8,
                            );
                        final double vSquish = (stretchExcess * 3.4).clamp(
                          0.0,
                          2.8,
                        );
                        final double reboundBulge = (t > 0.65)
                            ? -math.sin(((t - 0.65) / 0.35) * math.pi) * 0.7
                            : 0.0;
                        final double effSquish = (vSquish + reboundBulge).clamp(
                          0.0,
                          3.0,
                        );

                        return Positioned(
                          left: left,
                          top: 10 + effSquish,
                          bottom: 10 + effSquish,
                          width: currentWidth,
                          child: RepaintBoundary(
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [AppColors.lime, AppColors.limeLight],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                                borderRadius: BorderRadius.circular(99),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.lime.withValues(
                                      alpha:
                                          (isDark ? 0.40 : 0.28) +
                                          (stretchExcess * 0.1).clamp(0.0, 0.2),
                                    ),
                                    blurRadius: 12.0,
                                    spreadRadius: (stretchExcess * 1.5).clamp(
                                      0.0,
                                      2.0,
                                    ),
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Stack(
                                children: [
                                  Positioned(
                                    top: 1.5,
                                    left: 6,
                                    right: 6,
                                    height: 1.5,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(
                                          alpha: 0.55,
                                        ),
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),

                    // Interactive Navigation Icons
                    Row(
                      children: List.generate(items.length, (index) {
                        final isSelected = index == widget.currentIndex;
                        final item = items[index];

                        return Expanded(
                          child: InkWell(
                            onTap: () {
                              if (!isSelected) {
                                HapticFeedback.lightImpact();
                                widget.onTap(index);
                              }
                            },
                            customBorder: const CircleBorder(),
                            child: Center(
                              child: SizedBox(
                                width: normalSize,
                                height: normalSize,
                                child: AnimatedScale(
                                  duration: const Duration(milliseconds: 280),
                                  curve: Curves.easeOutBack,
                                  scale: isSelected ? 1.08 : 0.94,
                                  child: Icon(
                                    item.icon,
                                    size: 25,
                                    color: isSelected
                                        ? AppColors.ink
                                        : (isDark
                                              ? AppColors.mutedDark
                                              : const Color(0xFF8A8A93)),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;

  _NavItem({required this.icon, required this.label});
}
