import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'count_badge.dart';

class SpotlightTabItem<T> {
  const SpotlightTabItem({
    required this.value,
    required this.label,
    this.count,
    this.alertCount = false,
    this.icon,
  });

  final T value;
  final String label;
  final int? count;
  final bool alertCount;
  final IconData? icon;
}

/// Tactile elevated pill-chip filter bar adapting cleanly to Day & Night modes
/// without clipping overflowing tab labels.
class SpotlightTabs<T> extends StatelessWidget {
  const SpotlightTabs({
    super.key,
    required this.items,
    required this.selectedValue,
    required this.onChanged,
  });

  final List<SpotlightTabItem<T>> items;
  final T selectedValue;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = items[index];
          final isSelected = item.value == selectedValue;

          final fg = isSelected
              ? AppTheme.onBrandPrimary
              : (isDark ? AppTheme.paperLight : AppTheme.spotlightBg);

          return Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => onChanged(item.value),
              child: AnimatedContainer(
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: isSelected
                      ? const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppTheme.brandPrimary,
                            AppTheme.brandAccent,
                          ],
                        )
                      : null,
                  color: isSelected
                      ? null
                      : (isDark ? AppTheme.paperDark : AppTheme.paperLight),
                  border: Border.all(
                    color: isSelected
                        ? AppTheme.brandPrimary
                        : AppTheme.pewterBorder.withValues(
                            alpha: isDark ? 0.24 : 0.65,
                          ),
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppTheme.brandPrimary.withValues(alpha: 0.30),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : [
                          BoxShadow(
                            color: Colors.black.withValues(
                              alpha: isDark ? 0.22 : 0.04,
                            ),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (item.icon != null) ...[
                      Icon(item.icon, size: 15, color: fg),
                      const SizedBox(width: 6),
                    ],
                    Text(
                      item.label,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w600,
                        color: fg,
                      ),
                    ),
                    if (item.count != null) ...[
                      const SizedBox(width: 7),
                      if (isSelected && !item.alertCount)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: ShapeDecoration(
                            color: AppTheme.onBrandPrimary.withValues(
                              alpha: 0.14,
                            ),
                            shape: const StadiumBorder(),
                          ),
                          child: Text(
                            '${item.count!}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.onBrandPrimary,
                              fontFeatures: AppTheme.tabularFigures,
                            ),
                          ),
                        )
                      else
                        CountBadge(
                          count: item.count!,
                          alert: item.alertCount,
                        ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
