import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/auth/auth_store.dart';
import '../../core/models/api_response.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/confirm_action_sheet.dart';
import '../../shared/widgets/empty_state_view.dart';
import '../../shared/widgets/status_badge.dart';
import '../catalog/data/catalog_service.dart';
import '../catalog/models/catalog_models.dart';
import '../inventory_ops/data/inventory_service.dart';
import '../inventory_ops/models/inventory_models.dart';
import '../inventory_ops/stock_out_form_screen.dart';
import 'data/request_service.dart';
import 'models/request_models.dart';
import 'request_form_screen.dart';
import 'widgets/workflow_tracker.dart';

/// Request Detail + 2-Stage Approval (HOD -> Admin), Modification, Reject, Cancel & History.
class RequestDetailScreen extends StatefulWidget {
  const RequestDetailScreen({
    super.key,
    required this.authStore,
    required this.requestId,
  });

  final AuthStore authStore;
  final int requestId;

  @override
  State<RequestDetailScreen> createState() => _RequestDetailScreenState();
}

class _RequestDetailScreenState extends State<RequestDetailScreen> {
  late final RequestService _service;
  late final CatalogService _catalogService;
  late final InventoryOpsService _inventoryOpsService;

  RequestDetail? _detail;
  Map<int, CatalogItem> _catalogById = const {};
  Map<int, int> _batchByItemId = const {};
  bool _isLoading = true;
  bool _isSubmitting = false;
  bool _didMutate = false;
  String? _error;

  final Map<int, TextEditingController> _qtyControllers = {};

  @override
  void initState() {
    super.initState();
    _service = RequestService(widget.authStore.apiClient);
    _catalogService = CatalogService(widget.authStore.apiClient);
    _inventoryOpsService = InventoryOpsService(widget.authStore.apiClient);
    _loadDetail();
  }

  @override
  void dispose() {
    for (final c in _qtyControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final results = await Future.wait([
        _service.getRequestById(widget.requestId),
        _catalogService
            .getItems(page: 0, size: 200)
            .catchError(
              (_) => const PageResult<CatalogItem>(
                content: [],
                page: 0,
                size: 200,
                totalElements: 0,
                totalPages: 0,
                last: true,
              ),
            ),
        _inventoryOpsService
            .getStockOut(page: 0, size: 100)
            .catchError(
              (_) => const PageResult<StockOutRecord>(
                content: [],
                page: 0,
                size: 100,
                totalElements: 0,
                totalPages: 0,
                last: true,
              ),
            ),
      ]);
      final detail = results[0] as RequestDetail;
      final catalogPage = results[1] as PageResult<CatalogItem>;
      final stockOutPage = results[2] as PageResult<StockOutRecord>;
      final catalogMap = <int, CatalogItem>{
        for (final it in catalogPage.content) it.id: it,
      };
      final batchMap = <int, int>{};
      for (final out in stockOutPage.content) {
        if (out.requestId == detail.requestId && !batchMap.containsKey(out.itemId)) {
          batchMap[out.itemId] = out.stockInId;
        }
      }
      if (!mounted) return;
      _syncControllers(detail);
      setState(() {
        _detail = detail;
        _catalogById = catalogMap;
        _batchByItemId = batchMap;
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

  void _syncControllers(RequestDetail detail) {
    for (final c in _qtyControllers.values) {
      c.dispose();
    }
    _qtyControllers.clear();
    for (final item in detail.items) {
      final initial = item.approvedQty > 0 ? item.approvedQty : item.requestQty;
      _qtyControllers[item.requestItemId] = TextEditingController(
        text: _formatQty(initial),
      );
    }
  }

  bool get _canHodApprove {
    final d = _detail;
    return d != null &&
        d.status == 'PENDING_HOD' &&
        widget.authStore.canReviewApprovals;
  }

  bool get _canAdminApprove {
    final d = _detail;
    return d != null &&
        d.status == 'HOD_APPROVED' &&
        widget.authStore.canAdminApprove;
  }

  bool get _canModifyRequest {
    final d = _detail;
    return d != null &&
        (d.status == 'PENDING_HOD' ||
            d.status == 'HOD_APPROVED' ||
            d.status == 'PENDING') &&
        widget.authStore.canReviewApprovals;
  }

  bool get _canResubmit {
    final d = _detail;
    final empCode = widget.authStore.session?.empCode;
    return d != null && d.status == 'MODIFY' && d.requestedBy == empCode;
  }

  bool get _canCancel {
    final d = _detail;
    final empCode = widget.authStore.session?.empCode;
    if (d == null) return false;
    final cancellable = d.status == 'PENDING_HOD' ||
        d.status == 'PENDING' ||
        d.status == 'MODIFY';
    return cancellable &&
        (d.requestedBy == empCode || widget.authStore.canAdminApprove);
  }

  Future<void> _handleApprove({required bool isHod}) async {
    final detail = _detail!;
    final itemsPayload = <Map<String, dynamic>>[];

    for (final it in detail.items) {
      final raw = _qtyControllers[it.requestItemId]?.text.trim() ?? '';
      final qty = double.tryParse(raw);
      if (qty == null || qty <= 0) {
        _showSnack('Approved qty must be greater than 0 for item #${it.stockId}');
        return;
      }
      if (qty > it.requestQty) {
        _showSnack(
          'Approved qty cannot exceed requested qty (${_formatQty(it.requestQty)})',
        );
        return;
      }
      itemsPayload.add({
        'requestItemId': it.requestItemId,
        'approvedQty': qty,
      });
    }

    final remark = await _promptRemark(
      title: isHod ? 'HOD Approval' : 'Admin Approval',
      hint: 'Optional approval remark',
      confirmLabel: isHod ? 'Confirm HOD Approval' : 'Approve Request',
      required: false,
    );
    if (remark == null) return;

    await _runMutation(() async {
      final updated = isHod
          ? await _service.hodApproveRequest(
              requestId: detail.requestId,
              remark: remark,
              items: itemsPayload,
            )
          : await _service.approveRequest(
              requestId: detail.requestId,
              remark: remark,
              items: itemsPayload,
            );
      _applyUpdated(
        updated,
        isHod ? 'HOD approval confirmed.' : 'Request approved.',
      );
    });
  }

  Future<void> _handleReject() async {
    final res = await showConfirmActionSheet(
      context,
      title: 'Reject Request',
      message: 'Provide a reason for rejecting REQ-${_detail!.requestId}.',
      confirmLabel: 'Reject Request',
      tone: ConfirmTone.danger,
      requireRemarks: true,
      remarksLabel: 'Rejection Reason',
      remarksHint: 'Explain why this request is rejected',
    );
    if (!res.confirmed) return;

    await _runMutation(() async {
      final updated = await _service.rejectRequest(
        requestId: _detail!.requestId,
        reason: res.remarks,
      );
      _applyUpdated(updated, 'Request rejected.');
    });
  }

  Future<void> _handleRequestModification() async {
    final res = await showConfirmActionSheet(
      context,
      title: 'Request Modification',
      message:
          'Send REQ-${_detail!.requestId} back to the requester for edits.',
      confirmLabel: 'Send for Modification',
      tone: ConfirmTone.warning,
      requireRemarks: true,
      remarksLabel: 'Modification Note',
      remarksHint: 'Tell requester what to change',
    );
    if (!res.confirmed) return;

    await _runMutation(() async {
      final updated = await _service.requestModification(
        requestId: _detail!.requestId,
        remark: res.remarks,
      );
      _applyUpdated(updated, 'Sent back to requester for modification.');
    });
  }

  Future<void> _handleCancel() async {
    final res = await showConfirmActionSheet(
      context,
      title: 'Cancel Request',
      message: 'Are you sure you want to cancel REQ-${_detail!.requestId}?',
      confirmLabel: 'Yes, Cancel',
      tone: ConfirmTone.danger,
    );
    if (!res.confirmed) return;

    await _runMutation(() async {
      final updated = await _service.cancelRequest(_detail!.requestId);
      _applyUpdated(updated, 'Request cancelled.');
    });
  }

  Future<void> _openStockOut() async {
    final issued = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => StockOutFormScreen(
          authStore: widget.authStore,
          initialRequestId: _detail!.requestId,
        ),
      ),
    );
    if (issued == true) {
      _didMutate = true;
      await _loadDetail();
    }
  }

  Future<void> _openResubmitForm() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => RequestFormScreen(
          authStore: widget.authStore,
          existingRequest: _detail,
        ),
      ),
    );
    if (saved == true) {
      _didMutate = true;
      await _loadDetail();
    }
  }

  Future<void> _runMutation(Future<void> Function() action) async {
    setState(() => _isSubmitting = true);
    try {
      await action();
    } on ApiException catch (e) {
      _showSnack(e.message);
    } catch (e) {
      _showSnack(e.toString());
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _applyUpdated(RequestDetail updated, String message) {
    _didMutate = true;
    _syncControllers(updated);
    setState(() => _detail = updated);
    _showSnack(message);
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<String?> _promptRemark({
    required String title,
    required String hint,
    required String confirmLabel,
    required bool required,
    bool isDanger = false,
  }) async {
    final controller = TextEditingController();
    String? errorText;

    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(title),
          content: TextField(
            controller: controller,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: hint,
              errorText: errorText,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: isDanger
                  ? FilledButton.styleFrom(backgroundColor: AppTheme.dangerRed)
                  : null,
              onPressed: () {
                final text = controller.text.trim();
                if (required && text.isEmpty) {
                  setDialogState(() => errorText = 'This field is required');
                  return;
                }
                Navigator.pop(ctx, text);
              },
              child: Text(confirmLabel),
            ),
          ],
        ),
      ),
    );
    Future<void>.delayed(const Duration(milliseconds: 400), controller.dispose);
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.pop(context, _didMutate);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('REQ-${widget.requestId}'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context, _didMutate),
          ),
        ),
        body: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _detail == null) {
      return EmptyStateView(
        icon: Icons.cloud_off_rounded,
        title: 'Could not load request',
        message: _error!,
        actionLabel: 'Retry',
        onAction: _loadDetail,
      );
    }

    final d = _detail!;
    final canEditApprovedQty = _canHodApprove || _canAdminApprove;

    return RefreshIndicator(
      onRefresh: _loadDetail,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          _buildHeaderCard(d),
          const SizedBox(height: 14),
          _buildItemsCard(d, canEditApprovedQty),
          const SizedBox(height: 14),
          if (_hasAnyAction) ...[
            _buildActionsCard(),
            const SizedBox(height: 14),
          ],
          _buildHistoryCard(d),
        ],
      ),
    );
  }

  bool get _hasAnyAction =>
      _canHodApprove ||
      _canAdminApprove ||
      _canModifyRequest ||
      _canResubmit ||
      _canCancel;

  Widget _buildHeaderCard(RequestDetail d) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dept = d.departmentName?.isNotEmpty == true
        ? d.departmentName!
        : 'Dept #${d.departmentId}';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Request #${d.requestId}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                StatusBadge(status: d.status),
              ],
            ),
            const SizedBox(height: 12),
            _infoRow('Department', dept, scheme),
            _infoRow('Requested By', 'EMP-${d.requestedBy}', scheme),
            if (d.approvedBy != null)
              _infoRow('Approved By', 'EMP-${d.approvedBy}', scheme),
            _infoRow('Request Date', d.requestDate, scheme),
            if (d.purpose?.isNotEmpty == true)
              _infoRow('Purpose', d.purpose!, scheme),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value, ColorScheme scheme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemsCard(RequestDetail d, bool canEditApprovedQty) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Requested Items (${d.items.length})',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            ...d.items.map(
              (item) {
                final cat = _catalogById[item.stockId];
                final itemLabel = cat != null
                    ? '${cat.itemCode} · ${cat.itemName}'
                    : 'Item ID #${item.stockId}';
                final batchId = item.batchId ?? _batchByItemId[item.stockId];
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: scheme.outlineVariant.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              itemLabel,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (batchId != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.brandPrimary
                                    .withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'Batch #$batchId',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: theme.brightness == Brightness.dark
                                      ? AppTheme.brandAccent
                                      : AppTheme.spotlightBg,
                                  fontFeatures: AppTheme.tabularFigures,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 14,
                        runSpacing: 4,
                        children: [
                          Text(
                            'Req Qty: ${_formatQty(item.requestQty)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontFeatures: AppTheme.tabularFigures,
                            ),
                          ),
                          Text(
                            'App Qty: ${_formatQty(item.approvedQty)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontFeatures: AppTheme.tabularFigures,
                            ),
                          ),
                          Text(
                            'Issued: ${_formatQty(item.issuedQty)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              fontFeatures: AppTheme.tabularFigures,
                            ),
                          ),
                        ],
                      ),
                    if (item.remarks?.isNotEmpty == true) ...[
                      const SizedBox(height: 4),
                      Text(
                        item.remarks!,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                      if (canEditApprovedQty) ...[
                        const SizedBox(height: 10),
                        TextField(
                          controller: _qtyControllers[item.requestItemId],
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Approved Qty',
                            isDense: true,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_canHodApprove)
              FilledButton.icon(
                onPressed: _isSubmitting
                    ? null
                    : () => _handleApprove(isHod: true),
                icon: const Icon(Icons.check_circle_outline_rounded),
                label: const Text('HOD Confirm & Forward'),
              ),
            if (_canAdminApprove)
              FilledButton.icon(
                onPressed: _isSubmitting
                    ? null
                    : () => _handleApprove(isHod: false),
                icon: const Icon(Icons.verified_outlined),
                label: const Text('Admin Final Approve'),
              ),
            if (_canResubmit)
              FilledButton.icon(
                onPressed: _isSubmitting ? null : _openResubmitForm,
                icon: const Icon(Icons.edit_note_rounded),
                label: const Text('Edit & Resubmit'),
              ),
            if (widget.authStore.canIssueStock &&
                (_detail!.status == 'APPROVED' ||
                    _detail!.status == 'PARTIALLY_ISSUED' ||
                    _detail!.status == 'PARTIAL')) ...[
              FilledButton.icon(
                onPressed: _isSubmitting ? null : _openStockOut,
                icon: const Icon(Icons.local_shipping_outlined),
                label: const Text('Dispatch →'),
              ),
              const SizedBox(height: 10),
            ],
            if (_canModifyRequest) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _isSubmitting ? null : _handleRequestModification,
                icon: const Icon(Icons.rate_review_outlined),
                label: const Text('Request Modification'),
              ),
            ],
            if (_canHodApprove || _canAdminApprove) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.dangerRed,
                ),
                onPressed: _isSubmitting ? null : _handleReject,
                icon: const Icon(Icons.cancel_outlined),
                label: const Text('Reject Request'),
              ),
            ],
            if (_canCancel) ...[
              const SizedBox(height: 10),
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.dangerRed,
                ),
                onPressed: _isSubmitting ? null : _handleCancel,
                icon: const Icon(Icons.close_rounded),
                label: const Text('Cancel Request'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryCard(RequestDetail d) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Workflow Tracker',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            WorkflowTracker(
              currentStatus: d.status,
              history: d.history,
            ),
          ],
        ),
      ),
    );
  }

  String _formatQty(double qty) {
    return qty == qty.roundToDouble()
        ? qty.toInt().toString()
        : qty.toStringAsFixed(2);
  }
}
