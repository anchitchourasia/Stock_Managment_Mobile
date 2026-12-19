import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class DonutSliceData {
  const DonutSliceData({
    required this.name,
    required this.value,
    required this.percent,
  });

  final String name;
  final double value;
  final double percent;
}

/// Interactive Donut Chart replicating the web Dashboard's Category Valuation donut.
class CategoryDonutChart extends StatefulWidget {
  const CategoryDonutChart({
    super.key,
    required this.slices,
    required this.centerValue,
    required this.centerLabel,
  });

  final List<DonutSliceData> slices;
  final String centerValue;
  final String centerLabel;

  @override
  State<CategoryDonutChart> createState() => _CategoryDonutChartState();
}

class _CategoryDonutChartState extends State<CategoryDonutChart> {
  static const List<Color> _palette = [
    Color(0xFFB9CABE), // Mint Mist
    Color(0xFF9BB3BE), // Glacier Steel Blue
    Color(0xFFD5BE99), // Champagne Sand
    Color(0xFF81938A), // Muted Sage
    Color(0xFFA7B1B3), // Mirror Mirror
    Color(0xFF50605A), // Deep Pine Slate
    Color(0xFFEBF1ED), // Frosted Ice White
    Color(0xFF2D2E2B), // Olive Charcoal
  ];

  int? _selectedIndex;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (widget.slices.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(
          'No category data yet.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      );
    }

    final activeSlice =
        _selectedIndex != null && _selectedIndex! < widget.slices.length
            ? widget.slices[_selectedIndex!]
            : null;

    return Column(
      children: [
        SizedBox(
          width: 176,
          height: 176,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(176, 176),
                painter: _DonutPainter(
                  slices: widget.slices,
                  palette: _palette,
                  selectedIndex: _selectedIndex,
                  trackColor: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      activeSlice != null
                          ? '${activeSlice.percent.toStringAsFixed(1)}%'
                          : widget.centerValue,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontFeatures: AppTheme.tabularFigures,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      activeSlice != null
                          ? activeSlice.name
                          : widget.centerLabel,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ...widget.slices.asMap().entries.map((entry) {
          final i = entry.key;
          final s = entry.value;
          final color = _palette[i % _palette.length];
          final isSelected = _selectedIndex == i;
          final isDimmed = _selectedIndex != null && !isSelected;

          return InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => setState(
              () => _selectedIndex = isSelected ? null : i,
            ),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 180),
              opacity: isDimmed ? 0.45 : 1.0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: isSelected
                      ? color.withValues(alpha: 0.09)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        s.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ),
                    Text(
                      '${s.percent.toStringAsFixed(2)}%',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontFeatures: AppTheme.tabularFigures,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({
    required this.slices,
    required this.palette,
    required this.selectedIndex,
    required this.trackColor,
  });

  final List<DonutSliceData> slices;
  final List<Color> palette;
  final int? selectedIndex;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 14;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 22;
    canvas.drawCircle(center, radius, trackPaint);

    final total = slices.fold<double>(
      0,
      (sum, s) => sum + (s.percent > 0 ? s.percent : s.value),
    );
    if (total <= 0) return;

    double startAngle = -math.pi / 2;
    const gap = 0.035;

    for (var i = 0; i < slices.length; i++) {
      final slice = slices[i];
      final weight = slice.percent > 0 ? slice.percent : slice.value;
      final sweep = math.max(0.02, (weight / total) * (2 * math.pi) - gap);
      final color = palette[i % palette.length];
      final isSelected = selectedIndex == i;
      final isDimmed = selectedIndex != null && !isSelected;

      final paint = Paint()
        ..color = isDimmed ? color.withValues(alpha: 0.35) : color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.butt
        ..strokeWidth = isSelected ? 26 : 22;

      canvas.drawArc(rect, startAngle, sweep, false, paint);
      startAngle += sweep + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) {
    return oldDelegate.slices != slices ||
        oldDelegate.selectedIndex != selectedIndex;
  }
}
