import 'package:flutter/material.dart';

/// Soft matte pastel palette for the app-wide Claymorphism design system.
class ClayPalette {
  ClayPalette._();

  static const Color canvasTop = Color(0xFFE7EDF6);
  static const Color canvasMid = Color(0xFFEDF1F8);
  static const Color canvasBottom = Color(0xFFF3F0F7);

  static const Color surface = Color(0xFFF2F5FB);
  static const Color surfaceBright = Color(0xFFFFFFFF);
  static const Color surfaceTint = Color(0xFFE6ECF5);
  static const Color surfaceRecessed = Color(0xFFE5ECF5);

  static const Color shadowDark = Color(0xFFBCC8DC);
  static const Color shadowLight = Color(0xFFFFFFFF);

  static const Color inkPrimary = Color(0xFF1E293B);
  static const Color inkSecondary = Color(0xFF64748B);

  // Soft pastel clay accents (paired with saturated icon/text tones)
  static const Color indigo = Color(0xFF5B6CF9);
  static const Color indigoSoft = Color(0xFFDCE1FF);
  static const Color emerald = Color(0xFF10B981);
  static const Color emeraldSoft = Color(0xFFD1FAE5);
  static const Color amber = Color(0xFFF59E0B);
  static const Color amberSoft = Color(0xFFFEF3C7);
  static const Color coral = Color(0xFFF43F5E);
  static const Color coralSoft = Color(0xFFFFE4E6);
  static const Color sky = Color(0xFF0EA5E9);
  static const Color skySoft = Color(0xFFE0F2FE);
  static const Color violet = Color(0xFF8B5CF6);
  static const Color violetSoft = Color(0xFFEDE9FE);
  static const Color pink = Color(0xFFEC4899);
  static const Color pinkSoft = Color(0xFFFCE7F3);
  static const Color teal = Color(0xFF14B8A6);
  static const Color tealSoft = Color(0xFFCCFBF1);
  static const Color slate = Color(0xFF64748B);
  static const Color slateSoft = Color(0xFFE2E8F0);
}

/// Global matte pastel clay background with subtle ambient radial color pools
/// so dual outer shadows (dark bottom-right + white top-left) pop cleanly.
class ClayBackground extends StatelessWidget {
  const ClayBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            ClayPalette.canvasTop,
            ClayPalette.canvasMid,
            ClayPalette.canvasBottom,
          ],
          stops: [0.0, 0.52, 1.0],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: -80,
            right: -60,
            child: IgnorePointer(
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      ClayPalette.indigo.withValues(alpha: 0.13),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 260,
            left: -90,
            child: IgnorePointer(
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      ClayPalette.sky.withValues(alpha: 0.11),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -60,
            right: -50,
            child: IgnorePointer(
              child: Container(
                width: 210,
                height: 210,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      ClayPalette.violet.withValues(alpha: 0.10),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// Tactile, puffy Claymorphism container with dual outer shadows (soft dark
/// bottom-right + bright white top-left), inflated gradient face, crisp white
/// specular rim, and optional press-scale feedback.
class ClayCard extends StatefulWidget {
  const ClayCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 26,
    this.baseColor,
    this.accentColor,
    this.gradientColors,
    this.depth = 1.0,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color? baseColor;
  final Color? accentColor;
  final List<Color>? gradientColors;
  final double depth;

  @override
  State<ClayCard> createState() => _ClayCardState();
}

class _ClayCardState extends State<ClayCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final canTap = widget.onTap != null;
    final radius = BorderRadius.circular(widget.borderRadius);
    final d = _pressed ? widget.depth * 0.45 : widget.depth;

    final base = widget.baseColor ?? ClayPalette.surface;
    final topFace = Color.lerp(base, Colors.white, 0.72)!;
    final bottomFace = widget.accentColor != null
        ? Color.lerp(base, widget.accentColor!, 0.08)!
        : Color.lerp(base, ClayPalette.shadowDark, 0.14)!;

    final colors = widget.gradientColors ?? [topFace, base, bottomFace];
    final isColoredHero = widget.gradientColors != null;

    final dropColor = isColoredHero
        ? widget.gradientColors!.last.withValues(alpha: 0.36)
        : ClayPalette.shadowDark.withValues(alpha: 0.56);
    final highlightColor = isColoredHero
        ? Colors.white.withValues(alpha: 0.72)
        : ClayPalette.shadowLight.withValues(alpha: 0.92);

    final decoration = BoxDecoration(
      borderRadius: radius,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: colors,
        stops: colors.length == 3 ? const [0.0, 0.5, 1.0] : null,
      ),
      border: Border.all(
        color: isColoredHero
            ? Colors.white.withValues(alpha: 0.34)
            : Colors.white.withValues(alpha: 0.85),
        width: 1.4,
      ),
      boxShadow: [
        BoxShadow(
          color: dropColor,
          offset: Offset(6 * d, 9 * d),
          blurRadius: 18 * d,
          spreadRadius: -1,
        ),
        BoxShadow(
          color: highlightColor,
          offset: Offset(-5 * d, -5 * d),
          blurRadius: 14 * d,
          spreadRadius: 0,
        ),
        if (!isColoredHero)
          BoxShadow(
            color: (widget.accentColor ?? ClayPalette.shadowDark)
                .withValues(alpha: 0.10),
            offset: const Offset(0, 2),
            blurRadius: 6,
          ),
      ],
    );

    final content = AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      decoration: decoration,
      child: Material(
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
          splashColor: (widget.accentColor ?? ClayPalette.indigo)
              .withValues(alpha: 0.12),
          highlightColor: Colors.transparent,
          child: Padding(
            padding: widget.padding,
            child: widget.child,
          ),
        ),
      ),
    );

    return AnimatedScale(
      scale: (!reduceMotion && canTap && _pressed) ? 0.965 : 1.0,
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOutCubic,
      child: content,
    );
  }
}

/// Soft puffy 3D icon bubble with glossy top-left inner highlight.
class ClayIconBubble extends StatelessWidget {
  const ClayIconBubble({
    super.key,
    required this.icon,
    required this.color,
    this.size = 40,
    this.iconSize = 20,
    this.isCircle = false,
  });

  final IconData icon;
  final Color color;
  final double size;
  final double iconSize;
  final bool isCircle;

  @override
  Widget build(BuildContext context) {
    final top = Color.lerp(color, Colors.white, 0.45)!;
    final bottom = Color.lerp(color, Colors.black, 0.12)!;
    final radius = isCircle ? size / 2 : size * 0.36;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle ? null : BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [top, color, bottom],
          stops: const [0.0, 0.55, 1.0],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.55),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.38),
            offset: const Offset(3, 5),
            blurRadius: 10,
            spreadRadius: -1,
          ),
          const BoxShadow(
            color: Colors.white,
            offset: Offset(-2, -2),
            blurRadius: 6,
          ),
        ],
      ),
      child: Icon(icon, size: iconSize, color: Colors.white),
    );
  }
}

/// Soft raised list row container for items inside clay panels.
class ClayRowTile extends StatelessWidget {
  const ClayRowTile({
    super.key,
    required this.child,
    this.margin = const EdgeInsets.only(bottom: 8),
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    this.accentColor,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry padding;
  final Color? accentColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tint = accentColor != null
        ? Color.lerp(ClayPalette.surface, accentColor!, 0.06)!
        : const Color(0xFFEDF1F8);
    final radius = BorderRadius.circular(18);

    final inner = Container(
      margin: margin,
      decoration: BoxDecoration(
        color: tint,
        borderRadius: radius,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.78),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: ClayPalette.shadowDark.withValues(alpha: 0.34),
            offset: const Offset(3, 4),
            blurRadius: 8,
            spreadRadius: -2,
          ),
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.85),
            offset: const Offset(-2, -2),
            blurRadius: 6,
          ),
        ],
      ),
      child: onTap == null
          ? Padding(padding: padding, child: child)
          : Material(
              color: Colors.transparent,
              borderRadius: radius,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                borderRadius: radius,
                child: Padding(padding: padding, child: child),
              ),
            ),
    );
    return inner;
  }
}

/// Soft pastel pill badge for counts & metadata on clay surfaces.
class ClayPill extends StatelessWidget {
  const ClayPill({
    super.key,
    required this.label,
    required this.color,
    this.softBg,
  });

  final String label;
  final Color color;
  final Color? softBg;

  @override
  Widget build(BuildContext context) {
    final bg = softBg ?? Color.lerp(color, Colors.white, 0.80)!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.85),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.16),
            offset: const Offset(1, 2),
            blurRadius: 5,
          ),
        ],
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

/// Circular soft clay icon button for AppBar actions & small controls.
class ClayIconButton extends StatelessWidget {
  const ClayIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.size = 40,
    this.iconSize = 20,
    this.color = ClayPalette.inkPrimary,
    this.badge,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String? tooltip;
  final double size;
  final double iconSize;
  final Color color;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final btn = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFFFF), Color(0xFFE7EDF6)],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.9),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: ClayPalette.shadowDark.withValues(alpha: 0.5),
            offset: const Offset(3, 4),
            blurRadius: 8,
            spreadRadius: -1,
          ),
          const BoxShadow(
            color: Colors.white,
            offset: Offset(-2, -2),
            blurRadius: 6,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: Icon(icon, size: iconSize, color: color),
        ),
      ),
    );

    final wrapped = tooltip != null ? Tooltip(message: tooltip!, child: btn) : btn;
    if (badge == null) return wrapped;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        wrapped,
        Positioned(right: -4, top: -4, child: badge!),
      ],
    );
  }
}
