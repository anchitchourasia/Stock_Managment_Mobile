import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/status_badge.dart';
import '../models/request_models.dart';

/// Web-replicated `app-workflow-tracker`: 4-station journey bar + glowing vertical timeline.
/// Uses a single lightweight GPU-composited sonar ring animation on the active terminal node
/// (honoring system reduced-motion settings) and exact web stage/icon colors.
class WorkflowTracker extends StatefulWidget {
  const WorkflowTracker({
    super.key,
    required this.currentStatus,
    required this.history,
  });

  final String currentStatus;
  final List<RequestHistoryView> history;

  @override
  State<WorkflowTracker> createState() => _WorkflowTrackerState();
}

class _WorkflowTrackerState extends State<WorkflowTracker>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sonarController;

  static const _stations = [
    ('Request', Icons.send_rounded, Color(0xFF907783)),
    ('HOD', Icons.verified_user_outlined, Color(0xFFB59CA8)),
    ('Admin', Icons.check_circle_outline_rounded, Color(0xFF10B981)),
    ('Dispatch', Icons.local_shipping_outlined, Color(0xFF10B981)),
  ];

  @override
  void initState() {
    super.initState();
    _sonarController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2100),
    )..repeat();
  }

  @override
  void dispose() {
    _sonarController.dispose();
    super.dispose();
  }

  int _activeStationIndex() {
    switch (widget.currentStatus.toUpperCase()) {
      case 'PENDING_HOD':
        return 1;
      case 'HOD_APPROVED':
        return 2;
      case 'APPROVED':
      case 'PARTIALLY_ISSUED':
      case 'PARTIAL':
      case 'ISSUED':
        return 3;
      default:
        return 0;
    }
  }

  String _formatTimestamp(String raw) {
    final dt = DateTime.tryParse(raw)?.toLocal();
    if (dt == null) return raw;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(dt.day)}-${two(dt.month)}-${dt.year} · ${two(dt.hour)}:${two(dt.minute)}';
  }

  _StageStyle _stageStyle(String action) {
    switch (action.toUpperCase()) {
      case 'ISSUED':
        return const _StageStyle(
          bg: Color(0xFF10B981),
          bgEnd: Color(0xFF059669),
          fg: Colors.white,
          ring: Color(0xFF10B981),
          isSolidOrb: true,
        );
      case 'APPROVED':
        return const _StageStyle(
          bg: Color(0xFFDCFCE7),
          fg: Color(0xFF15803D),
          ring: Color(0xFF22C55E),
        );
      case 'HOD_APPROVED':
      case 'HOD_MODIFIED':
        return const _StageStyle(
          bg: Color(0xFF4D4847),
          fg: Color(0xFFF6F6F6),
          ring: Color(0xFFB59CA8),
        );
      case 'PARTIAL_ISSUED':
      case 'PARTIALLY_ISSUED':
      case 'MODIFY_REQUESTED':
      case 'MODIFY':
        return const _StageStyle(
          bg: Color(0xFFFEF3C7),
          fg: Color(0xFFB45309),
          ring: Color(0xFFF59E0B),
        );
      case 'REJECTED':
      case 'CANCELLED':
        return const _StageStyle(
          bg: Color(0xFFEF4444),
          bgEnd: Color(0xFFDC2626),
          fg: Colors.white,
          ring: Color(0xFFEF4444),
          isSolidOrb: true,
        );
      default: // SUBMITTED, RESUBMITTED, etc.
        return const _StageStyle(
          bg: Color(0xFF907783),
          fg: Color(0xFFF6F6F6),
          ring: Color(0xFF907783),
        );
    }
  }

  IconData _stageIcon(String action) {
    switch (action.toUpperCase()) {
      case 'SUBMITTED':
      case 'RESUBMITTED':
        return Icons.send_rounded;
      case 'HOD_APPROVED':
      case 'HOD_MODIFIED':
        return Icons.shield_outlined;
      case 'APPROVED':
        return Icons.check_rounded;
      case 'PARTIAL_ISSUED':
      case 'PARTIALLY_ISSUED':
        return Icons.timelapse_rounded;
      case 'ISSUED':
        return Icons.local_shipping_rounded;
      case 'MODIFY_REQUESTED':
      case 'MODIFY':
        return Icons.edit_note_rounded;
      case 'REJECTED':
      case 'CANCELLED':
        return Icons.close_rounded;
      default:
        return Icons.circle_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final activeIdx = _activeStationIndex();
    final statusUpper = widget.currentStatus.toUpperCase();
    final isIssued = statusUpper == 'ISSUED';
    final isHalted = statusUpper == 'REJECTED' ||
        statusUpper == 'CANCELLED' ||
        statusUpper == 'MODIFY';

    final conduitColor = isIssued
        ? const Color(0xFF10B981)
        : isHalted
            ? const Color(0xFFEF4444)
            : const Color(0xFF907783);

    final sorted = [...widget.history]..sort((a, b) => a.id.compareTo(b.id));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 4-Station Journey Strip
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.45),
            ),
          ),
          child: Row(
            children: List.generate(_stations.length * 2 - 1, (idx) {
              if (idx.isOdd) {
                final stepDone = (idx ~/ 2) < activeIdx && !isHalted;
                final lineCol = _stations[(idx ~/ 2) + 1].$3;
                return Expanded(
                  child: Container(
                    height: 2.5,
                    color: stepDone
                        ? lineCol.withValues(alpha: 0.75)
                        : scheme.outlineVariant.withValues(alpha: 0.45),
                  ),
                );
              }
              final stIdx = idx ~/ 2;
              final (label, icon, stColor) = _stations[stIdx];
              final done = !isHalted && stIdx <= activeIdx;
              final isCurrent = !isHalted && stIdx == activeIdx;
              final color = isHalted && stIdx == 0
                  ? const Color(0xFFEF4444)
                  : (done ? stColor : scheme.onSurfaceVariant);

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: done
                          ? color.withValues(alpha: isCurrent ? 0.22 : 0.14)
                          : Colors.transparent,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: done
                            ? color
                            : scheme.outlineVariant.withValues(alpha: 0.55),
                        width: isCurrent ? 2 : 1.2,
                      ),
                    ),
                    child: Icon(icon, size: 15, color: color),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 10.5,
                      fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w600,
                      color: color,
                    ),
                  ),
                ],
              );
            }),
          ),
        ),
        const SizedBox(height: 10),
        // Segmented milestone progress bar using web stage colors
        Row(
          children: List.generate(_stations.length, (i) {
            final isDone = !isHalted && i < activeIdx;
            final isCurrent = !isHalted && i == activeIdx;
            final stColor = _stations[i].$3;
            final segColor = isHalted && i == 0
                ? const Color(0xFFEF4444)
                : isDone
                    ? stColor
                    : isCurrent
                        ? stColor.withValues(alpha: 0.48)
                        : scheme.outlineVariant.withValues(alpha: 0.35);
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: i < _stations.length - 1 ? 4 : 0),
                child: AnimatedContainer(
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 220),
                  height: 6,
                  decoration: BoxDecoration(
                    color: segColor,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 16),
        if (sorted.isEmpty)
          Text(
            'No history entries yet.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          )
        else
          ...sorted.asMap().entries.map((entry) {
            final idx = entry.key;
            final h = entry.value;
            final isLast = idx == sorted.length - 1;
            final style = _stageStyle(h.action);

            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 42,
                    child: Column(
                      children: [
                        SizedBox(
                          width: 42,
                          height: 42,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Lightweight sonar ring on terminal node
                              if (isLast && !reduceMotion)
                                AnimatedBuilder(
                                  animation: _sonarController,
                                  builder: (context, _) {
                                    final t = Curves.easeOutCubic
                                        .transform(_sonarController.value);
                                    return Transform.scale(
                                      scale: 0.85 + t * 0.65,
                                      child: Opacity(
                                        opacity: (1 - t) * 0.65,
                                        child: Container(
                                          width: 34,
                                          height: 34,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: style.ring,
                                              width: 2,
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              Container(
                                width: isLast ? 36 : 32,
                                height: isLast ? 36 : 32,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: style.bgEnd != null
                                      ? LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [style.bg, style.bgEnd!],
                                        )
                                      : null,
                                  color: style.bgEnd == null ? style.bg : null,
                                  boxShadow: [
                                    BoxShadow(
                                      color: style.ring.withValues(
                                        alpha: isLast ? 0.42 : 0.16,
                                      ),
                                      blurRadius: isLast ? 14 : 0,
                                      spreadRadius: isLast ? 2 : 3,
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  _stageIcon(h.action),
                                  size: isLast ? 17 : 15,
                                  color: style.fg,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (!isLast)
                          Expanded(
                            child: Container(
                              width: 3,
                              margin: const EdgeInsets.symmetric(vertical: 3),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(999),
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    conduitColor.withValues(alpha: 0.32),
                                    conduitColor.withValues(alpha: 0.55),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      margin: EdgeInsets.only(bottom: isLast ? 0 : 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isLast && isIssued
                            ? const Color(0xFF10B981).withValues(alpha: 0.10)
                            : scheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isLast && isIssued
                              ? const Color(0xFF10B981).withValues(alpha: 0.50)
                              : scheme.outlineVariant.withValues(alpha: 0.45),
                          width: isLast && isIssued ? 1.4 : 1,
                        ),
                        boxShadow: isLast && isIssued
                            ? [
                                BoxShadow(
                                  color: const Color(0xFF10B981)
                                      .withValues(alpha: 0.16),
                                  blurRadius: 14,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            : null,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              StatusBadge(status: h.action),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _formatTimestamp(h.actionAt),
                                  textAlign: TextAlign.end,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    fontFeatures: AppTheme.tabularFigures,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'EMP-${h.actionBy}${h.actionByName?.isNotEmpty == true ? ' · ${h.actionByName}' : ''}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              fontFeatures: AppTheme.tabularFigures,
                            ),
                          ),
                          if (h.remark?.isNotEmpty == true) ...[
                            const SizedBox(height: 6),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: scheme.surfaceContainer,
                                borderRadius: BorderRadius.circular(10),
                                border: h.action.toUpperCase() == 'ISSUED'
                                    ? const Border(
                                        left: BorderSide(
                                          color: Color(0xFF3B82F6),
                                          width: 3,
                                        ),
                                      )
                                    : null,
                              ),
                              child: Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 8,
                                runSpacing: 4,
                                children: [
                                  if (h.action.toUpperCase() == 'ISSUED' &&
                                      h.remark!.toLowerCase().contains('batch'))
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE0E7FF),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: const Text(
                                        'SELECTED BATCH',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFF4338CA),
                                        ),
                                      ),
                                    ),
                                  Text(
                                    h.remark!,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}

class _StageStyle {
  const _StageStyle({
    required this.bg,
    this.bgEnd,
    required this.fg,
    required this.ring,
    this.isSolidOrb = false,
  });

  final Color bg;
  final Color? bgEnd;
  final Color fg;
  final Color ring;
  final bool isSolidOrb;
}
