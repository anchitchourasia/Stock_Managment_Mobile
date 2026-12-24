import 'package:flutter/material.dart';

import 'clay_card.dart';

/// Soft pastel shimmer/pulse loading skeleton box aligned with the Claymorphism
/// palette. Honors reduced-motion accessibility settings.
class StockFlowLoadingSkeleton extends StatefulWidget {
  const StockFlowLoadingSkeleton({
    super.key,
    this.width,
    required this.height,
    this.borderRadius = 14,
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
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    const baseColor = Color(0xFFDDE5F2);
    const highlightColor = Color(0xFFF6F8FD);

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

/// Skeleton placeholder matching a list of inflated clay cards.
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
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 108),
      itemCount: itemCount + (showHeaderBanner ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: 14),
      itemBuilder: (context, index) {
        if (showHeaderBanner && index == 0) {
          return const ClayCard(
            borderRadius: 26,
            padding: EdgeInsets.all(16),
            child: StockFlowLoadingSkeleton(height: 64, borderRadius: 16),
          );
        }
        return const ClayCard(
          borderRadius: 24,
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              StockFlowLoadingSkeleton(width: 44, height: 44, borderRadius: 14),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StockFlowLoadingSkeleton(height: 15, borderRadius: 8),
                    SizedBox(height: 8),
                    StockFlowLoadingSkeleton(
                      width: 150,
                      height: 12,
                      borderRadius: 8,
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
