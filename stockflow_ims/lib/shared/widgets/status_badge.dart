import 'package:flutter/material.dart';

/// Compact color-coded pill badge for Stock, Request, Return, and Audit statuses.
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final normalized = status.toUpperCase().trim();
    final (Color bg, Color fg) = _colorsFor(normalized);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.85),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: fg.withValues(alpha: 0.16),
            offset: const Offset(1, 2),
            blurRadius: 5,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            margin: const EdgeInsets.only(right: 5),
            decoration: BoxDecoration(
              color: fg,
              shape: BoxShape.circle,
            ),
          ),
          Text(
            normalized.replaceAll('_', ' '),
            style: TextStyle(
              color: fg,
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.25,
            ),
          ),
        ],
      ),
    );
  }

  (Color, Color) _colorsFor(String s) {
    switch (s) {
      case 'ACTIVE':
      case 'APPROVED':
      case 'ISSUED':
      case 'IN_STOCK':
      case 'INSERT':
        return (const Color(0xFFDCFCE7), const Color(0xFF15803D));
      case 'HOD_APPROVED':
      case 'PARTIAL':
      case 'PARTIALLY_ISSUED':
      case 'RECEIVED':
      case 'SUBMITTED':
      case 'UPDATE':
        return (const Color(0xFFDBEAFE), const Color(0xFF1D4ED8));
      case 'PENDING':
      case 'PENDING_HOD':
      case 'MODIFY':
      case 'LOW_STOCK':
      case 'DRAFT':
        return (const Color(0xFFFEF3C7), const Color(0xFFB45309));
      case 'EXPIRED':
      case 'BATCH_EXPIRED':
      case 'REJECTED':
      case 'CANCELLED':
      case 'OUT_OF_STOCK':
      case 'BLOCKED':
      case 'DELETE':
        return (const Color(0xFFFEE2E2), const Color(0xFFB91C1C));
      default:
        return (const Color(0xFFE2E8F0), const Color(0xFF334155));
    }
  }
}
