import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Lightweight shimmer/pulse loading skeleton box aligned with the StockFlow
/// Light/Dark palette. Honors reduced-motion accessibility settings.
class StockFlowLoadingSkeleton extends StatefulWidget {
  const StockFlowLoadingSkeleton({
    super.key,
    this.width,
    required this.height,
    this.borderRadius = 12,
  });

  final double? width;
  final double height;
  final double borderRadius;

  @override
  State<StockFlowLoadingSkeleton> createState() =>
      _StockFlowLoadingSkeletonState();
}

class _StockFlowLoadingSkeletonState extends State<StockFlowLoadingSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final baseColor =
        isDark ? const Color(0xFF2D2A2A) : const Color(0xFFB3ADA5);
    final highlightColor =
        isDark ? const Color(0xFF3E3B3B) : const Color(0xFFD8D5CF);

    if (reduceMotion) {
      return Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: baseColor,
          borderRadius: BorderRadius.circular(widget.borderRadius),
        ),
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(_controller.value);
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: Color.lerp(baseColor, highlightColor, t),
            borderRadius: BorderRadius.circular(widget.borderRadius),
          ),
        );
      },
    );
  }
}

/// Skeleton placeholder matching a list of operational paper cards.
class StockFlowListSkeleton extends StatelessWidget {
  const StockFlowListSkeleton({
    super.key,
    this.itemCount = 5,
    this.showHeaderBanner = false,
  });

  final int itemCount;
  final bool showHeaderBanner;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      itemCount: itemCount + (showHeaderBanner ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        if (showHeaderBanner && index == 0) {
          return const StockFlowLoadingSkeleton(height: 92, borderRadius: 22);
        }
        return Container(
          decoration: AppTheme.paperCardDecoration(context, radius: 18),
          padding: const EdgeInsets.all(16),
          child: const Row(
            children: [
              StockFlowLoadingSkeleton(width: 44, height: 44, borderRadius: 12),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StockFlowLoadingSkeleton(height: 15, borderRadius: 6),
                    SizedBox(height: 8),
                    StockFlowLoadingSkeleton(
                      width: 150,
                      height: 12,
                      borderRadius: 6,
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12),
              StockFlowLoadingSkeleton(width: 58, height: 24, borderRadius: 999),
            ],
          ),
        );
      },
    );
  }
}
