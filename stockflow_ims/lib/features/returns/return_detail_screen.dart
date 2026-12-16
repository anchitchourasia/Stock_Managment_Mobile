import 'package:flutter/material.dart';

import '../../core/auth/auth_store.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/confirm_action_sheet.dart';
import '../../shared/widgets/empty_state_view.dart';
import '../../shared/widgets/status_badge.dart';
import '../requests/data/request_service.dart';
import '../requests/models/request_models.dart';
import 'data/return_service.dart';
import 'models/return_models.dart';

/// Material Return detail screen with status inspection & approval/cancel actions.
class ReturnDetailScreen extends StatefulWidget {
  const ReturnDetailScreen({
    super.key,
    required this.authStore,
    required this.returnId,
  });

  final AuthStore authStore;
  final int returnId;

  @override
  State<ReturnDetailScreen> createState() => _ReturnDetailScreenState();
}

class _ReturnDetailScreenState extends State<ReturnDetailScreen> {
  late final ReturnService _returnService;
  late final RequestService _requestService;

  MaterialReturn? _detail;
  Map<int, CatalogLookupItem> _itemMap = const {};
  Map<int, String> _deptNames = const {};
  bool _isLoading = true;
  bool _isActing = false;
  bool _didMutate = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _returnService = ReturnService(widget.authStore.apiClient);
    _requestService = RequestService(widget.authStore.apiClient);
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final results = await Future.wait([
        _returnService.getReturnById(widget.returnId),
        _requestService
            .getActiveItems()
            .catchError((_) => <CatalogLookupItem>[]),
        _requestService
            .getDepartments()
            .catchError((_) => <DepartmentLookup>[]),
      ]);
      if (!mounted) return;
      final detail = results[0] as MaterialReturn;
      final items = results[1] as List<CatalogLookupItem>;
      final depts = results[2] as List<DepartmentLookup>;

      setState(() {
        _detail = detail;
        _itemMap = {for (final it in items) it.id: it};
        _deptNames = {for (final d in depts) d.id: d.departmentName};
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _updateStatus(String nextStatus, String label) async {
    final res = await showConfirmActionSheet(
      context,
      title: '$label?',
      message:
          'Change status of ${_detail?.returnNumber ?? 'this return'} to $nextStatus?',
      confirmLabel: label,
      cancelLabel: 'Back',
      tone: nextStatus == 'CANCELLED'
          ? ConfirmTone.danger
          : ConfirmTone.primary,
    );
    if (!res.confirmed) return;

    setState(() => _isActing = true);
    try {
      final updated =
          await _returnService.updateReturnStatus(widget.returnId, nextStatus);
      if (!mounted) return;
      setState(() {
        _detail = updated;
        _isActing = false;
        _didMutate = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Return marked $nextStatus.')),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _isActing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isActing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final detail = _detail;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.pop(context, _didMutate);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(detail?.returnNumber ?? 'Return #${widget.returnId}'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.pop(context, _didMutate),
          ),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? EmptyStateView(
                    icon: Icons.cloud_off_rounded,
                    title: 'Unable to load return details',
                    message: _error!,
                    actionLabel: 'Retry',
                    onAction: _load,
                  )
                : detail == null
                    ? const SizedBox.shrink()
                    : RefreshIndicator(
                        onRefresh: _load,
                        child: ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            Card(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            detail.returnNumber,
                                            style: theme.textTheme.titleMedium
                                                ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        StatusBadge(status: detail.status),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    _InfoRow(
                                      label: 'Type',
                                      value: detail.returnType
                                          .replaceAll('_', ' '),
                                    ),
                                    _InfoRow(
                                      label: 'Return Date',
                                      value: detail.returnDate,
                                    ),
                                    if (detail.departmentId != null)
                                      _InfoRow(
                                        label: 'Department',
                                        value: _deptNames[detail.departmentId] ??
                                            'Dept #${detail.departmentId}',
                                      ),
                                    _InfoRow(
                                      label: 'Created By',
                                      value: 'Emp ${detail.createdBy}',
                                    ),
                                    if (detail.reason != null &&
                                        detail.reason!.isNotEmpty)
                                      _InfoRow(
                                        label: 'Reason',
                                        value: detail.reason!,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            _ReturnStageStepper(status: detail.status),
                            const SizedBox(height: 14),
                            Text(
                              'Returned Items (${detail.items.length})',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ...detail.items.map((item) {
                              final catalog = _itemMap[item.stockId];
                              final itemTitle = catalog != null
                                  ? '${catalog.itemName} (${catalog.itemCode})'
                                  : 'Item #${item.stockId}';
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          itemTitle,
                                          style: theme.textTheme.titleSmall
                                              ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Batch #${item.batchId} • Return Qty: ${item.returnQty} • Accepted: ${item.acceptedQty}',
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                            fontFeatures:
                                                AppTheme.tabularFigures,
                                          ),
                                        ),
                                        if (item.remarks != null &&
                                            item.remarks!.isNotEmpty) ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            'Remarks: ${item.remarks}',
                                            style: theme.textTheme.bodySmall,
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }),
                            const SizedBox(height: 8),
                            _buildActions(detail),
                          ],
                        ),
                      ),
      ),
    );
  }

  Widget _buildActions(MaterialReturn detail) {
    final status = detail.status.toUpperCase();
    final canReview = widget.authStore.canReviewReturns;
    final isCreator =
        widget.authStore.session?.empCode == detail.createdBy;

    final buttons = <Widget>[];

    if (canReview && (status == 'DRAFT' || status == 'SUBMITTED')) {
      buttons.add(
        FilledButton.icon(
          onPressed:
              _isActing ? null : () => _updateStatus('RECEIVED', 'Mark Received'),
          icon: const Icon(Icons.inventory_rounded),
          label: const Text('Mark Received'),
        ),
      );
    }

    if (canReview &&
        (status == 'DRAFT' || status == 'SUBMITTED' || status == 'RECEIVED')) {
      buttons.add(
        FilledButton.tonalIcon(
          onPressed:
              _isActing ? null : () => _updateStatus('APPROVED', 'Approve Return'),
          icon: const Icon(Icons.check_circle_outline_rounded),
          label: const Text('Approve'),
        ),
      );
    }

    if ((canReview || isCreator) &&
        (status == 'DRAFT' || status == 'SUBMITTED' || status == 'RECEIVED')) {
      buttons.add(
        OutlinedButton.icon(
          onPressed: _isActing
              ? null
              : () => _updateStatus('CANCELLED', 'Cancel Return'),
          icon: const Icon(Icons.cancel_outlined),
          label: const Text('Cancel'),
        ),
      );
    }

    if (buttons.isEmpty) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Wrap(
          spacing: 10,
          runSpacing: 10,
          children: buttons,
        ),
      ),
    );
  }
}

class _ReturnStageStepper extends StatelessWidget {
  const _ReturnStageStepper({required this.status});

  final String status;

  int _activeIndex() {
    switch (status.toUpperCase()) {
      case 'RECEIVED':
        return 1;
      case 'APPROVED':
        return 2;
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final cancelled = status.toUpperCase() == 'CANCELLED';
    final activeIdx = _activeIndex();

    const stages = [
      ('Submitted', Icons.assignment_return_outlined),
      ('HOD Received', Icons.inventory_rounded),
      ('Admin Approved', Icons.verified_outlined),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: List.generate(stages.length * 2 - 1, (idx) {
            if (idx.isOdd) {
              final done = !cancelled && (idx ~/ 2) < activeIdx;
              return Expanded(
                child: Container(
                  height: 2.5,
                  color: done
                      ? AppTheme.successGreen
                      : scheme.outlineVariant.withValues(alpha: 0.5),
                ),
              );
            }
            final stIdx = idx ~/ 2;
            final (label, icon) = stages[stIdx];
            final done = !cancelled && stIdx <= activeIdx;
            final color = cancelled
                ? AppTheme.dangerRed
                : (done ? AppTheme.successGreen : scheme.onSurfaceVariant);

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: done
                        ? color.withValues(alpha: 0.14)
                        : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: done
                          ? color
                          : scheme.outlineVariant.withValues(alpha: 0.6),
                      width: done ? 1.8 : 1.2,
                    ),
                  ),
                  child: Icon(icon, size: 15, color: color),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 10.5,
                    fontWeight: done ? FontWeight.w700 : FontWeight.w500,
                    color: color,
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                fontFeatures: AppTheme.tabularFigures,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
