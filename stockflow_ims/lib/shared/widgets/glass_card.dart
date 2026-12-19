import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Two-tone vertical gradient background (Midnight Edition -> Warm Espresso)
/// behind crisp white cards.
class AmbientGlassBackground extends StatelessWidget {
  const AmbientGlassBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF091417), // Midnight Edition (Cool top)
            Color(0xFF1C2326), // Balanced Slate-Charcoal (Mid)
            Color(0xFF302722), // Warm Espresso (Warm bottom)
          ],
          stops: [0.0, 0.48, 1.0],
        ),
      ),
      child: child,
    );
  }
}

/// Crisp white card with subtle accent tint, clean border, and tactile tap-scale feedback.
class GlassCard extends StatefulWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 20,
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
  State<GlassCard> createState() => _GlassCardState();
}

class _GlassCardState extends State<GlassCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final canTap = widget.onTap != null;
    final radius = BorderRadius.circular(widget.borderRadius);

    final surface = Container(
      decoration: BoxDecoration(
        color: AppTheme.paperLight,
        borderRadius: radius,
        border: Border.all(
          color: widget.accentColor != null
              ? widget.accentColor!.withValues(alpha: 0.28)
              : const Color(0xFFE2E8F0),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          if (widget.accentColor != null)
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    gradient: RadialGradient(
                      center: Alignment.topRight,
                      radius: 1.3,
                      colors: [
                        widget.accentColor!.withValues(alpha: 0.08),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          Material(
            color: Colors.transparent,
            borderRadius: radius,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: widget.onTap,
              onHighlightChanged: canTap
                  ? (v) {
                      if (_pressed != v) setState(() => _pressed = v);
                    }
                  : null,
              borderRadius: radius,
              child: Padding(padding: widget.padding, child: widget.child),
            ),
          ),
        ],
      ),
    );

    return AnimatedScale(
      scale: (!reduceMotion && canTap && _pressed) ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      child: surface,
    );
  }
}
