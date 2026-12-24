import 'package:flutter/material.dart';

import 'clay_card.dart';

/// Delegates to [ClayBackground] so all screens share the unified Claymorphism canvas.
class AmbientGlassBackground extends StatelessWidget {
  const AmbientGlassBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ClayBackground(child: child);
}

/// Delegates to [ClayCard] so existing card call sites adopt the Claymorphism surface.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 24,
    this.accentColor,
    this.useBlur = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color? accentColor;
  final bool useBlur;

  @override
  Widget build(BuildContext context) {
    return ClayCard(
      onTap: onTap,
      padding: padding,
      borderRadius: borderRadius,
      accentColor: accentColor,
      child: child,
    );
  }
}
