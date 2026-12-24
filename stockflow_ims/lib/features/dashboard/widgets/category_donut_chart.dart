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
    this.clayStyle = false,
  });

  final List<DonutSliceData> slices;
  final String centerValue;
  final String centerLabel;
  final bool clayStyle;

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

  static const List<Color> _clayPalette = [
    Color(0xFF5B6CF9), // Soft Indigo
    Color(0xFF10B981), // Mint Emerald
    Color(0xFFF59E0B), // Warm Amber
    Color(0xFF0EA5E9), // Sky Blue
    Color(0xFF8B5CF6), // Soft Violet
    Color(0xFFF43F5E), // Coral Rose
    Color(0xFF14B8A6), // Teal
    Color(0xFF64748B), // Slate
  ];

  int? _selectedIndex;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = widget.clayStyle ? _clayPalette : _palette;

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
          width: 184,
          height: 184,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(184, 184),
                painter: _DonutPainter(
                  slices: widget.slices,
                  palette: palette,
                  selectedIndex: _selectedIndex,
                  trackColor: widget.clayStyle
                      ? const Color(0xFFE3E9F3)
                      : scheme.surfaceContainerHighest.withValues(alpha: 0.4),
                  clayStyle: widget.clayStyle,
                ),
              ),
              if (widget.clayStyle)
                Container(
                  width: 108,
                  height: 108,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFFFFFFF), Color(0xFFEBF0F8)],
                    ),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.9),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFBCC8DC).withValues(alpha: 0.55),
                        offset: const Offset(4, 6),
                        blurRadius: 12,
                      ),
                      const BoxShadow(
                        color: Colors.white,
                        offset: Offset(-4, -4),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 34),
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
                        color: widget.clayStyle
                            ? const Color(0xFF1E293B)
                            : null,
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
                        color: widget.clayStyle
                            ? const Color(0xFF64748B)
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ...widget.slices.asMap().entries.map((entry) {
          final i = entry.key;
          final s = entry.value;
          final color = palette[i % palette.length];
          final isSelected = _selectedIndex == i;
          final isDimmed = _selectedIndex != null && !isSelected;

          return InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => setState(
              () => _selectedIndex = isSelected ? null : i,
            ),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 180),
              opacity: isDimmed ? 0.45 : 1.0,
              child: Container(
                margin: widget.clayStyle
                    ? const EdgeInsets.symmetric(vertical: 3)
                    : EdgeInsets.zero,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: widget.clayStyle
                      ? (isSelected
                          ? color.withValues(alpha: 0.14)
                          : const Color(0xFFEDF1F8))
                      : (isSelected
                          ? color.withValues(alpha: 0.09)
                          : Colors.transparent),
                  borderRadius: BorderRadius.circular(widget.clayStyle ? 14 : 10),
                  border: widget.clayStyle
                      ? Border.all(
                          color: isSelected
                              ? color.withValues(alpha: 0.40)
                              : Colors.white.withValues(alpha: 0.8),
                        )
                      : null,
                  boxShadow: widget.clayStyle
                      ? [
                          BoxShadow(
                            color:
                                const Color(0xFFBCC8DC).withValues(alpha: 0.28),
                            offset: const Offset(2, 3),
                            blurRadius: 6,
                          ),
                          const BoxShadow(
                            color: Colors.white,
                            offset: Offset(-2, -2),
                            blurRadius: 5,
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 11,
                      height: 11,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        boxShadow: widget.clayStyle
                            ? [
                                BoxShadow(
                                  color: color.withValues(alpha: 0.45),
                                  blurRadius: 4,
                                  offset: const Offset(1, 2),
                                ),
                              ]
                            : null,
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
                              isSelected ? FontWeight.w700 : FontWeight.w600,
                          color: widget.clayStyle
                              ? const Color(0xFF1E293B)
                              : null,
                        ),
                      ),
                    ),
                    Text(
                      '${s.percent.toStringAsFixed(2)}%',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color:
                            widget.clayStyle ? const Color(0xFF1E293B) : null,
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
    this.clayStyle = false,
  });

  final List<DonutSliceData> slices;
  final List<Color> palette;
  final int? selectedIndex;
  final Color trackColor;
  final bool clayStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 18;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = clayStyle ? 24 : 22;
    canvas.drawCircle(center, radius, trackPaint);

    final total = slices.fold<double>(
      0,
      (sum, s) => sum + (s.percent > 0 ? s.percent : s.value),
    );
    if (total <= 0) return;

    double startAngle = -math.pi / 2;
    final gap = clayStyle ? 0.08 : 0.035;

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
        ..strokeCap = clayStyle ? StrokeCap.round : StrokeCap.butt
        ..strokeWidth = isSelected ? (clayStyle ? 28 : 26) : (clayStyle ? 24 : 22);

      canvas.drawArc(rect, startAngle, sweep, false, paint);
      startAngle += sweep + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) {
    return oldDelegate.slices != slices ||
        oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.clayStyle != clayStyle;
  }
}
