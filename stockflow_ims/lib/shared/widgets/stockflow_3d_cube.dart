import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Dimensional 3D-elevated HEG logo badge (`assets/images/heg logo.jpg`)
/// with optional gentle idle float motion.
/// Respects Android reduced-motion accessibility settings.
class StockFlow3dCube extends StatefulWidget {
  const StockFlow3dCube({
    super.key,
    this.size = 64,
    this.animate = true,
  });

  final double size;
  final bool animate;

  @override
  State<StockFlow3dCube> createState() => _StockFlow3dCubeState();
}

class _StockFlow3dCubeState extends State<StockFlow3dCube>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );
    if (widget.animate) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant StockFlow3dCube oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!widget.animate && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildLogoBadge() {
    final radius = (widget.size * 0.24).clamp(6.0, 24.0);
    return Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: AppTheme.spotlightBgDeep.withValues(alpha: 0.28),
            blurRadius: widget.size * 0.28,
            offset: Offset(0, widget.size * 0.10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.asset(
          'assets/images/heg logo.jpg',
          width: widget.size,
          height: widget.size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Container(
            color: Colors.white,
            alignment: Alignment.center,
            child: Icon(
              Icons.apartment_rounded,
              size: widget.size * 0.55,
              color: AppTheme.spotlightBg,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (!widget.animate || reduceMotion) {
      return _buildLogoBadge();
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_controller.value);
        final floatOffset = (t - 0.5) * (widget.size * 0.06);
        return Transform.translate(
          offset: Offset(0, floatOffset),
          child: child,
        );
      },
      child: _buildLogoBadge(),
    );
  }
}
