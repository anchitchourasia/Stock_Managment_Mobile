import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'clay_card.dart';

/// Soft pastel clay pill count badge.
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
    final Color bg;
    final Color fg;

    if (alert) {
      bg = ClayPalette.coralSoft;
      fg = ClayPalette.coral;
    } else if (onDark) {
      bg = Colors.white.withValues(alpha: 0.24);
      fg = Colors.white;
    } else {
      bg = ClayPalette.indigoSoft;
      fg = ClayPalette.indigo;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: onDark
              ? Colors.white.withValues(alpha: 0.4)
              : Colors.white.withValues(alpha: 0.85),
          width: 1.0,
        ),
        boxShadow: onDark
            ? null
            : [
                BoxShadow(
                  color: fg.withValues(alpha: 0.16),
                  offset: const Offset(1, 2),
                  blurRadius: 4,
                ),
              ],
      ),
      child: Text(
        '$count',
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          color: fg,
          fontFeatures: AppTheme.tabularFigures,
        ),
      ),
    );
  }
}
