import 'package:flutter/material.dart';

class SmartDateRange {
  const SmartDateRange({this.from, this.to});

  final DateTime? from;
  final DateTime? to;

  String? get fromIso => from != null ? formatIsoDate(from!) : null;
  String? get toIso => to != null ? formatIsoDate(to!) : null;

  static String formatIsoDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}

/// Web-replicated `app-smart-date` presets + custom date pickers for mobile.
class SmartDateRangeBar extends StatelessWidget {
  const SmartDateRangeBar({
    super.key,
    required this.fromDate,
    required this.toDate,
    required this.onChanged,
  });

  final DateTime? fromDate;
  final DateTime? toDate;
  final ValueChanged<SmartDateRange> onChanged;

  void _applyDays(int daysBack) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final from = daysBack == 0
        ? today
        : today.subtract(Duration(days: daysBack));
    onChanged(SmartDateRange(from: from, to: today));
  }

  Future<void> _pickCustom(BuildContext context, {required bool isFrom}) async {
    final initial = isFrom
        ? (fromDate ?? DateTime.now())
        : (toDate ?? fromDate ?? DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    onChanged(
      isFrom
          ? SmartDateRange(from: picked, to: toDate)
          : SmartDateRange(from: fromDate, to: picked),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ActionChip(
                label: const Text('Today'),
                onPressed: () => _applyDays(0),
              ),
              const SizedBox(width: 6),
              ActionChip(
                label: const Text('7 Days'),
                onPressed: () => _applyDays(6),
              ),
              const SizedBox(width: 6),
              ActionChip(
                label: const Text('30 Days'),
                onPressed: () => _applyDays(29),
              ),
              const SizedBox(width: 6),
              ActionChip(
                label: const Text('All Time'),
                onPressed: () => onChanged(const SmartDateRange()),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pickCustom(context, isFrom: true),
                icon: const Icon(Icons.date_range_outlined, size: 18),
                label: Text(
                  fromDate != null
                      ? SmartDateRange.formatIsoDate(fromDate!)
                      : 'From Date',
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pickCustom(context, isFrom: false),
                icon: const Icon(Icons.date_range_outlined, size: 18),
                label: Text(
                  toDate != null
                      ? SmartDateRange.formatIsoDate(toDate!)
                      : 'To Date',
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
