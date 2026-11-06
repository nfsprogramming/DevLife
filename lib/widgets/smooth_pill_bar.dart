import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

/// A premium, liquid-physics segmented pill bar with viscous squash-and-stretch
/// animation and seamless interruption continuity.
///
/// Features:
/// - Interruption continuity: live visual coordinates are preserved on mid-flight
///   taps, eliminating teleportation/jumping when switching tabs rapidly.
/// - Pre-calculated measurements: instantaneous frame-0 rendering in scrollable mode,
///   eliminating initial pop-in glitch.
/// - Viscous liquid elongation: the leading edge leads with spring recoil while
///   the trailing edge lags with viscous drag.
/// - Volume-preserving vertical contraction (squash & stretch) during travel.
/// - Specular gloss reflection along the upper rim for a fluid liquid look.
/// - Synchronized text color and weight cross-fading.
/// - Haptic feedback on selection.
class SmoothPillBar extends StatefulWidget {
  final List<String> items;
  final String selectedItem;
  final ValueChanged<String> onSelected;
  final bool isExpanded;
  final double height;
  final EdgeInsetsGeometry padding;
  final Color? activeColor;
  final Color? activeTextColor;

  const SmoothPillBar({
    super.key,
    required this.items,
    required this.selectedItem,
    required this.onSelected,
    this.isExpanded = true,
    this.height = 48.0,
    this.padding = const EdgeInsets.all(4.0),
    this.activeColor,
    this.activeTextColor,
  });

  @override
  State<SmoothPillBar> createState() => _SmoothPillBarState();
}

class _SmoothPillBarState extends State<SmoothPillBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _containerKey = GlobalKey();
  final Map<int, GlobalKey> _itemKeys = {};

  int _currentIndex = 0;
  int _targetIndex = 0;

  // Interruption continuity tracking
  double? _interruptedFromLeft;
  double? _interruptedFromRight;
  double _currentVisualLeft = 0.0;
  double _currentVisualRight = 0.0;

  // Measurement caches for variable-width scrollable variant
  final Map<int, Rect> _measuredRects = {};
  bool _hasMeasured = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _animController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _currentIndex = _targetIndex;
        _interruptedFromLeft = null;
        _interruptedFromRight = null;
      }
    });

    _currentIndex = _findValidIndex(widget.selectedItem);
    _targetIndex = _currentIndex;
    _animController.value = 1.0;

    _initKeys();
    _precalculateEstimatedRects();

    if (!widget.isExpanded) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _measureScrollablePill(),
      );
    }
  }

  int _findValidIndex(String item) {
    final idx = widget.items.indexOf(item);
    return idx >= 0 ? idx : 0;
  }

  @override
  void didUpdateWidget(covariant SmoothPillBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(oldWidget.items, widget.items)) {
      _initKeys();
      _measuredRects.clear();
      _precalculateEstimatedRects();
      if (!widget.isExpanded) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _measureScrollablePill(),
        );
      }
    }

    final newTarget = _findValidIndex(widget.selectedItem);
    if (newTarget != _targetIndex) {
      _startTransition(newTarget);
    }
  }

  void _startTransition(int newTarget) {
    if (newTarget == _targetIndex && _animController.isAnimating) return;
    if (newTarget == _targetIndex && _animController.isCompleted) return;

    // Capture live position at interruption point to eliminate teleportation
    if (_animController.isAnimating) {
      _interruptedFromLeft = _currentVisualLeft;
      _interruptedFromRight = _currentVisualRight;
    } else {
      _interruptedFromLeft = null;
      _interruptedFromRight = null;
    }

    _currentIndex = _targetIndex;
    _targetIndex = newTarget;
    _animController.forward(from: 0.0);

    if (!widget.isExpanded) {
      final activeRect = _measuredRects[newTarget];
      if (activeRect != null && _scrollController.hasClients) {
        final viewportHalf = _scrollController.position.hasViewportDimension
            ? _scrollController.position.viewportDimension / 2.0
            : 180.0;
        final targetOffset = activeRect.center.dx - viewportHalf;
        _scrollController.animateTo(
          targetOffset.clamp(0.0, _scrollController.position.maxScrollExtent),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        );
      }
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _measureScrollablePill(),
      );
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _initKeys() {
    _itemKeys.clear();
    for (int i = 0; i < widget.items.length; i++) {
      _itemKeys[i] = GlobalKey();
    }
  }

  /// Synchronously estimate item bounds on frame 0 to avoid scrollable pop-in.
  void _precalculateEstimatedRects() {
    if (widget.items.isEmpty) return;
    double currentDx = 0.0;
    for (int i = 0; i < widget.items.length; i++) {
      final textPainter = TextPainter(
        text: TextSpan(
          text: widget.items[i],
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final double itemWidth = math.max(88.0, textPainter.width + 44.0);
      _measuredRects[i] = Rect.fromLTWH(
        currentDx,
        0.0,
        itemWidth,
        widget.height - 8.0,
      );
      currentDx += itemWidth;
    }
    _hasMeasured = true;
  }

  void _measureScrollablePill() {
    if (!mounted || widget.isExpanded) return;
    final containerContext = _containerKey.currentContext;
    if (containerContext == null) return;
    final containerBox = containerContext.findRenderObject() as RenderBox?;
    if (containerBox == null) return;

    bool allMeasured = true;
    for (int i = 0; i < widget.items.length; i++) {
      final key = _itemKeys[i];
      final itemContext = key?.currentContext;
      if (itemContext != null) {
        final itemBox = itemContext.findRenderObject() as RenderBox?;
        if (itemBox != null) {
          final pos = itemBox.localToGlobal(
            Offset.zero,
            ancestor: containerBox,
          );
          _measuredRects[i] = Rect.fromLTWH(
            pos.dx,
            pos.dy,
            itemBox.size.width,
            itemBox.size.height,
          );
        } else {
          allMeasured = false;
        }
      }
    }

    if (allMeasured && mounted) {
      setState(() {
        _hasMeasured = true;
      });

      // Auto-scroll to center the active pill
      final activeRect = _measuredRects[_targetIndex];
      if (activeRect != null && _scrollController.hasClients) {
        final viewportHalf = _scrollController.position.hasViewportDimension
            ? _scrollController.position.viewportDimension / 2.0
            : 180.0;
        final targetOffset = activeRect.center.dx - viewportHalf;
        _scrollController.animateTo(
          targetOffset.clamp(0.0, _scrollController.position.maxScrollExtent),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        );
      }
    }
  }

  /// Computes aerodynamic liquid smooth switch geometry with viscous stretch, asymmetric wavefronts and volume conservation.
  ({double left, double right, double width, double vSquash})
  _computeLiquidPillGeometry({
    required double fromLeft,
    required double fromRight,
    required double toLeft,
    required double toRight,
    required double normalWidth,
    required double maxWidth,
    required double t,
    double minLeft = 4.0,
    double? maxRight,
  }) {
    final double effectiveMaxRight = maxRight ?? maxWidth;
    final double fromCenter = (fromLeft + fromRight) / 2.0;
    final double toCenter = (toLeft + toRight) / 2.0;
    final double clampedT = t.clamp(0.0, 1.0);

    double left;
    double right;

    final double delta = toCenter - fromCenter;

    if (delta.abs() < 0.5) {
      // Resting / in-place interpolation
      left = ui.lerpDouble(fromLeft, toLeft, clampedT)!;
      right = ui.lerpDouble(fromRight, toRight, clampedT)!;
    } else {
      // Viscous liquid elongation with damped harmonic recoil
      double leadT;
      if (clampedT < 0.65) {
        leadT = Curves.easeOutCubic.transform(clampedT / 0.65);
      } else {
        final double settle = (clampedT - 0.65) / 0.35;
        final double recoil =
            math.sin(settle * math.pi) * 0.05 * (1.0 - settle);
        leadT = 1.0 + recoil;
      }

      // Trailing edge with viscous surface tension lag
      final double trailT = Curves.easeInOutCubic.transform(
        ((clampedT - 0.12) / 0.88).clamp(0.0, 1.0),
      );

      if (delta > 0) {
        // Moving Right: right edge surges forward, left edge follows with viscous lag
        right = ui.lerpDouble(fromRight, toRight, leadT)!;
        left = ui.lerpDouble(fromLeft, toLeft, trailT)!;
      } else {
        // Moving Left: left edge surges forward, right edge follows with viscous lag
        left = ui.lerpDouble(fromLeft, toLeft, leadT)!;
        right = ui.lerpDouble(fromRight, toRight, trailT)!;
      }
    }

    // Dynamic Volume Conservation: vertical contraction during lateral extension
    final double distanceScale = (delta.abs() / 120.0).clamp(0.6, 1.4);
    final double vSquash = math.sin(clampedT * math.pi) * 2.2 * distanceScale;

    // Minimum pill thickness guarantee
    if (right - left < 20.0) {
      final double center = (left + right) / 2.0;
      left = center - 10.0;
      right = center + 10.0;
    }

    // Enforce container boundary constraints
    if (left < minLeft) {
      final double shift = minLeft - left;
      left = minLeft;
      right = math.min(effectiveMaxRight, right + shift);
    }
    if (right > effectiveMaxRight) {
      final double shift = right - effectiveMaxRight;
      right = effectiveMaxRight;
      left = math.max(minLeft, left - shift);
    }

    // Cache live visual bounds for interruption continuity and text overlap
    _currentVisualLeft = left;
    _currentVisualRight = right;

    return (left: left, right: right, width: right - left, vSquash: vSquash);
  }

  /// Computes active fraction for synchronized text cross-fade based on physical pill overlap.
  double _computeActiveFraction({
    required int index,
    required double itemLeft,
    required double itemWidth,
  }) {
    if (!_animController.isAnimating) {
      return index == _targetIndex ? 1.0 : 0.0;
    }
    if (itemWidth <= 0) return index == _targetIndex ? 1.0 : 0.0;

    final double itemRight = itemLeft + itemWidth;
    final double overlapLeft = math.max(itemLeft, _currentVisualLeft);
    final double overlapRight = math.min(itemRight, _currentVisualRight);
    final double overlap = math.max(0.0, overlapRight - overlapLeft);

    final double rawFraction = (overlap / itemWidth).clamp(0.0, 1.0);
    return Curves.easeInOut.transform(rawFraction);
  }

  Widget _buildPillIndicator({
    required double left,
    required double width,
    required double vPadding,
    required double vSquash,
    required Color activeColor,
    required bool isDark,
  }) {
    return Positioned(
      left: left,
      top: vPadding + vSquash,
      bottom: vPadding + vSquash,
      width: width,
      child: RepaintBoundary(
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [activeColor, AppColors.limeLight],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: Colors.white.withValues(alpha: isDark ? 0.28 : 0.45),
              width: 0.75,
            ),
            boxShadow: [
              BoxShadow(
                color: activeColor.withValues(alpha: isDark ? 0.32 : 0.22),
                blurRadius: 10.0,
                offset: const Offset(0, 1.8),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Liquid meniscus specular highlight
              Positioned(
                top: 1.0,
                left: 8.0,
                right: 8.0,
                height: 1.5,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(99),
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withValues(alpha: 0.0),
                        Colors.white.withValues(alpha: isDark ? 0.45 : 0.65),
                        Colors.white.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = widget.activeColor ?? AppColors.lime;
    final activeTextColor = widget.activeTextColor ?? AppColors.ink;

    final baseDecoration = BoxDecoration(
      color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
      borderRadius: BorderRadius.circular(99),
      border: Border.all(
        color: isDark ? AppColors.lineDark : AppColors.lineLight,
        width: 1,
      ),
    );

    if (widget.isExpanded) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final double totalWidth = constraints.maxWidth;
          const double hPadding = 4.0;
          const double vPadding = 4.0;
          final double innerWidth = totalWidth - (hPadding * 2);
          final int count = widget.items.isEmpty ? 1 : widget.items.length;
          final double itemWidth = innerWidth / count;

          final double targetLeft =
              hPadding + (_targetIndex.clamp(0, count - 1) * itemWidth);
          final double targetRight = targetLeft + itemWidth;

          final double fromLeft =
              _interruptedFromLeft ??
              (hPadding + (_currentIndex.clamp(0, count - 1) * itemWidth));
          final double fromRight =
              _interruptedFromRight ?? (fromLeft + itemWidth);

          return Container(
            width: double.infinity,
            height: widget.height,
            decoration: baseDecoration,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Gliding Pill Indicator
                AnimatedBuilder(
                  animation: _animController,
                  builder: (context, _) {
                    final double t = _animController.value;
                    final geom = _computeLiquidPillGeometry(
                      fromLeft: fromLeft,
                      fromRight: fromRight,
                      toLeft: targetLeft,
                      toRight: targetRight,
                      normalWidth: itemWidth,
                      maxWidth: totalWidth,
                      t: t,
                      minLeft: hPadding,
                      maxRight: totalWidth - hPadding,
                    );

                    return _buildPillIndicator(
                      left: geom.left,
                      width: geom.width,
                      vPadding: vPadding,
                      vSquash: geom.vSquash,
                      activeColor: activeColor,
                      isDark: isDark,
                    );
                  },
                ),

                // Interactive Synchronized Labels Row
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: hPadding,
                      vertical: vPadding,
                    ),
                    child: AnimatedBuilder(
                      animation: _animController,
                      builder: (context, _) {
                        return Row(
                          children: List.generate(widget.items.length, (index) {
                            final item = widget.items[index];
                            final double tabLeft =
                                hPadding + (index * itemWidth);
                            final double activeFraction =
                                _computeActiveFraction(
                                  index: index,
                                  itemLeft: tabLeft,
                                  itemWidth: itemWidth,
                                );
                            final Color textColor = Color.lerp(
                              isDark
                                  ? AppColors.mutedDark
                                  : AppColors.mutedLight,
                              activeTextColor,
                              activeFraction,
                            )!;

                            return Expanded(
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(99),
                                  onTap: () {
                                    if (widget.items[index] !=
                                        widget.selectedItem) {
                                      HapticFeedback.selectionClick();
                                      _startTransition(index);
                                      widget.onSelected(item);
                                    }
                                  },
                                  child: Center(
                                    child: Text(
                                      item,
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: widget.items.length >= 5
                                            ? 12.5
                                            : 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: textColor,
                                        letterSpacing: -0.2,
                                        height: 1.0,
                                        leadingDistribution:
                                            TextLeadingDistribution.even,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
    }

    // Scrollable Variant with Gliding Indicator
    return Container(
      width: double.infinity,
      height: widget.height,
      decoration: baseDecoration,
      child: SingleChildScrollView(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Stack(
          key: _containerKey,
          alignment: Alignment.centerLeft,
          children: [
            // Gliding Indicator for scrollable mode
            if (_hasMeasured && _measuredRects.containsKey(_targetIndex))
              AnimatedBuilder(
                animation: _animController,
                builder: (context, _) {
                  final double t = _animController.value;
                  final targetRect = _measuredRects[_targetIndex]!;
                  final currentRect =
                      _measuredRects[_currentIndex] ?? targetRect;

                  final double fromLeft =
                      _interruptedFromLeft ?? currentRect.left;
                  final double fromRight =
                      _interruptedFromRight ?? currentRect.right;
                  final double toLeft = targetRect.left;
                  final double toRight = targetRect.right;

                  final geom = _computeLiquidPillGeometry(
                    fromLeft: fromLeft,
                    fromRight: fromRight,
                    toLeft: toLeft,
                    toRight: toRight,
                    normalWidth: targetRect.width,
                    maxWidth: 5000.0,
                    t: t,
                    minLeft: 0.0,
                  );

                  return _buildPillIndicator(
                    left: geom.left,
                    width: geom.width,
                    vPadding: 0.0,
                    vSquash: geom.vSquash,
                    activeColor: activeColor,
                    isDark: isDark,
                  );
                },
              ),

            // Item Row with Synchronized Text Cross-Fade
            AnimatedBuilder(
              animation: _animController,
              builder: (context, _) {
                return Row(
                  children: List.generate(widget.items.length, (index) {
                    final item = widget.items[index];
                    final itemRect = _measuredRects[index];
                    final double tabLeft = itemRect?.left ?? 0.0;
                    final double tabWidth = itemRect?.width ?? 88.0;
                    final double activeFraction = _computeActiveFraction(
                      index: index,
                      itemLeft: tabLeft,
                      itemWidth: tabWidth,
                    );
                    final Color textColor = Color.lerp(
                      isDark ? AppColors.mutedDark : AppColors.mutedLight,
                      activeTextColor,
                      activeFraction,
                    )!;

                    return Material(
                      key: _itemKeys[index],
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(99),
                        onTap: () {
                          if (widget.items[index] != widget.selectedItem) {
                            HapticFeedback.selectionClick();
                            _startTransition(index);
                            widget.onSelected(item);
                          }
                        },
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minWidth: 88.0),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 10,
                            ),
                            child: Center(
                              child: Text(
                                item,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: textColor,
                                  letterSpacing: -0.2,
                                  height: 1.0,
                                  leadingDistribution:
                                      TextLeadingDistribution.even,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
