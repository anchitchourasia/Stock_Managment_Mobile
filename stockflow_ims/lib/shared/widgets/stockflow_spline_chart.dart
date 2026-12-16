import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class SplinePoint {
  const SplinePoint({
    required this.label,
    required this.value,
    required this.formattedValue,
  });

  final String label;
  final double value;
  final String formattedValue;
}

/// Margin-inspired smooth Catmull-Rom spline chart with gradient area fill,
/// dashed vertical guide, double-ring active marker, and floating tooltip pill.
class StockFlowSplineChart extends StatefulWidget {
  const StockFlowSplineChart({
    super.key,
    required this.title,
    required this.subtitle,
    required this.points,
    this.badgeText,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final List<SplinePoint> points;
  final String? badgeText;
  final Widget? trailing;

  @override
  State<StockFlowSplineChart> createState() => _StockFlowSplineChartState();
}

class _StockFlowSplineChartState extends State<StockFlowSplineChart> {
  int? _selectedIndex;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final pts = widget.points;

    final activeIdx = pts.isEmpty
        ? 0
        : (_selectedIndex != null && _selectedIndex! < pts.length
            ? _selectedIndex!
            : pts.length - 1);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.badgeText != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.brandPrimary.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      widget.badgeText!,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppTheme.brandAccent
                            : AppTheme.spotlightBg,
                        fontFeatures: AppTheme.tabularFigures,
                      ),
                    ),
                  ),
                if (widget.trailing != null) ...[
                  const SizedBox(width: 8),
                  widget.trailing!,
                ],
              ],
            ),
            const SizedBox(height: 16),
            if (pts.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: Center(
                  child: Text(
                    'No trend data available yet.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              )
            else ...[
              LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  const height = 112.0;
                  final coords = _computeCoords(pts, width, height);
                  final activePt = coords[activeIdx];
                  final tipLeft = (activePt.dx - 38)
                      .clamp(0.0, math.max(0.0, width - 76))
                      .toDouble();

                  return GestureDetector(
                    onTapDown: (d) => _pickNearest(d.localPosition.dx, coords),
                    onHorizontalDragUpdate: (d) =>
                        _pickNearest(d.localPosition.dx, coords),
                    child: SizedBox(
                      width: width,
                      height: height,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          CustomPaint(
                            size: Size(width, height),
                            painter: _SplinePainter(
                              coords: coords,
                              activeIndex: activeIdx,
                              lineColor: AppTheme.brandPrimary,
                              surfaceColor: isDark
                                  ? AppTheme.paperDark
                                  : AppTheme.paperLight,
                              guideColor: scheme.onSurfaceVariant.withValues(
                                alpha: 0.35,
                              ),
                            ),
                          ),
                          AnimatedPositioned(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            left: tipLeft,
                            top: math.max(0.0, activePt.dy - 34),
                            child: Container(
                              height: 24,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                              ),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: AppTheme.brandPrimary,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.brandPrimary.withValues(
                                      alpha: 0.32,
                                    ),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Text(
                                pts[activeIdx].formattedValue,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.onBrandPrimary,
                                  fontFeatures: AppTheme.tabularFigures,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    pts.first.label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  if (pts.length > 2)
                    Text(
                      pts[pts.length ~/ 2].label,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  Text(
                    pts.last.label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _pickNearest(double dx, List<Offset> coords) {
    if (coords.isEmpty) return;
    var best = 0;
    var bestDist = (coords[0].dx - dx).abs();
    for (var i = 1; i < coords.length; i++) {
      final dist = (coords[i].dx - dx).abs();
      if (dist < bestDist) {
        bestDist = dist;
        best = i;
      }
    }
    if (_selectedIndex != best) {
      setState(() => _selectedIndex = best);
    }
  }

  List<Offset> _computeCoords(
    List<SplinePoint> pts,
    double width,
    double height,
  ) {
    final maxVal = pts.fold<double>(
      1.0,
      (m, p) => p.value > m ? p.value : m,
    );
    const padTop = 36.0;
    const padBottom = 10.0;
    final usableH = math.max(12.0, height - padTop - padBottom);

    if (pts.length == 1) {
      final norm = (pts[0].value / maxVal).clamp(0.0, 1.0);
      return [Offset(width / 2, height - padBottom - norm * usableH)];
    }

    return List.generate(pts.length, (i) {
      final x = (i / (pts.length - 1)) * width;
      final norm = (pts[i].value / maxVal).clamp(0.0, 1.0);
      final y = height - padBottom - norm * usableH;
      return Offset(x, y);
    });
  }
}

class _SplinePainter extends CustomPainter {
  const _SplinePainter({
    required this.coords,
    required this.activeIndex,
    required this.lineColor,
    required this.surfaceColor,
    required this.guideColor,
  });

  final List<Offset> coords;
  final int activeIndex;
  final Color lineColor;
  final Color surfaceColor;
  final Color guideColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (coords.isEmpty) return;

    final active = coords[activeIndex];

    // Dashed vertical marker line
    final guidePaint = Paint()
      ..color = guideColor
      ..strokeWidth = 1.2;
    for (double y = 12; y < size.height; y += 6) {
      canvas.drawLine(
        Offset(active.dx, y),
        Offset(active.dx, math.min(y + 2.5, size.height)),
        guidePaint,
      );
    }

    if (coords.length > 1) {
      final path = Path()..moveTo(coords[0].dx, coords[0].dy);
      for (var i = 0; i < coords.length - 1; i++) {
        final p0 = coords[math.max(0, i - 1)];
        final p1 = coords[i];
        final p2 = coords[i + 1];
        final p3 = coords[math.min(coords.length - 1, i + 2)];
        final cp1x = p1.dx + (p2.dx - p0.dx) / 6;
        final cp1y = p1.dy + (p2.dy - p0.dy) / 6;
        final cp2x = p2.dx - (p3.dx - p1.dx) / 6;
        final cp2y = p2.dy - (p3.dy - p1.dy) / 6;
        path.cubicTo(cp1x, cp1y, cp2x, cp2y, p2.dx, p2.dy);
      }

      final areaPath = Path.from(path)
        ..lineTo(coords.last.dx, size.height)
        ..lineTo(coords.first.dx, size.height)
        ..close();

      canvas.drawPath(
        areaPath,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              lineColor.withValues(alpha: 0.30),
              lineColor.withValues(alpha: 0.0),
            ],
          ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
      );

      canvas.drawPath(
        path,
        Paint()
          ..color = lineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round,
      );
    }

    // Outer ring + inner dot (Margin style)
    canvas.drawCircle(active, 8.5, Paint()..color = surfaceColor);
    canvas.drawCircle(
      active,
      8.5,
      Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
    canvas.drawCircle(active, 3.6, Paint()..color = lineColor);
  }

  @override
  bool shouldRepaint(covariant _SplinePainter oldDelegate) =>
      oldDelegate.activeIndex != activeIndex ||
      oldDelegate.coords != coords ||
      oldDelegate.lineColor != lineColor ||
      oldDelegate.surfaceColor != surfaceColor;
}
