import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class StatusFilterOption<T> {
  const StatusFilterOption({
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

/// Full-width, high-contrast dropdown filter showing all status/section options
/// in a single vertical menu without horizontal scrolling or clipped labels.
class StatusFilterDropdown<T> extends StatelessWidget {
  const StatusFilterDropdown({
    super.key,
    required this.label,
    required this.selectedValue,
    required this.items,
    required this.onChanged,
    this.prefixIcon = Icons.filter_list_rounded,
  });

  final String label;
  final T selectedValue;
  final List<StatusFilterOption<T>> items;
  final ValueChanged<T> onChanged;
  final IconData prefixIcon;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFFE2E8F0),
            ),
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<T>(
          initialValue: selectedValue,
          isExpanded: true,
          decoration: InputDecoration(
            prefixIcon: Icon(prefixIcon),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
          ),
          items: items.map((opt) {
            final count = opt.count;
            final isAlert = opt.alertCount && (count ?? 0) > 0;
            final badgeColor =
                isAlert ? AppTheme.dangerRed : AppTheme.brandPrimary;

            return DropdownMenuItem<T>(
              value: opt.value,
              child: Row(
                children: [
                  if (opt.icon != null) ...[
                    Icon(opt.icon, size: 18),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      opt.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (count != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: badgeColor.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '$count',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: badgeColor,
                          fontFeatures: AppTheme.tabularFigures,
                        ),
                      ),
                    ),
                ],
              ),
            );
          }).toList(),
          onChanged: (val) {
            if (val != null) onChanged(val);
          },
        ),
      ],
    );
  }
}
