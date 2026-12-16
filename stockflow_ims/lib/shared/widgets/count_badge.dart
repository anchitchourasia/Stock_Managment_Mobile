import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Pill count badge matching `.count-badge` / `.count-badge.alert` in web `styles.css`.
class CountBadge extends StatelessWidget {
  const CountBadge({
    super.key,
    required this.count,
    this.alert = false,
    this.onDark = false,
  });

  final int count;
  final bool alert;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final effectiveDark =
        onDark || Theme.of(context).brightness == Brightness.dark;
    final Color bg;
    final Color fg;

    if (alert) {
      bg = effectiveDark
          ? const Color(0xFFEF4444).withValues(alpha: 0.24)
          : const Color(0xFFFEE2E2);
      fg = effectiveDark ? const Color(0xFFFCA5A5) : AppTheme.dangerRed;
    } else if (effectiveDark) {
      bg = Colors.white.withValues(alpha: 0.14);
      fg = AppTheme.paperLight;
    } else {
      bg = const Color(0xFFE2E8F0);
      fg = AppTheme.spotlightBg;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: ShapeDecoration(
        color: bg,
        shape: const StadiumBorder(),
      ),
      child: Text(
        '$count',
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: fg,
          fontFeatures: AppTheme.tabularFigures,
        ),
      ),
    );
  }
}
