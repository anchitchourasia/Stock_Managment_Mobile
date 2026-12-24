import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/auth/auth_store.dart';
import '../../core/models/api_response.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/empty_state_view.dart';
import '../../shared/widgets/status_filter_dropdown.dart';
import '../requests/data/request_service.dart';
import '../requests/models/request_models.dart';
import 'data/inventory_service.dart';
import 'models/inventory_models.dart';

class _IssueLine {
  _IssueLine({
    required this.itemId,
    required this.pendingQty,
    required this.batches,
    int? selectedBatchId,
  })  : stockInId = selectedBatchId,
        qtyController = TextEditingController(
          text: pendingQty == pendingQty.roundToDouble()
              ? pendingQty.toInt().toString()
              : pendingQty.toStringAsFixed(2),
        );

  final int itemId;
  final double pendingQty;
  final List<StockInRecord> batches;
  int? stockInId;
  final TextEditingController qtyController;

  void dispose() => qtyController.dispose();
}

/// Issue Stock OUT form with Spotlight status tabs, request selection, and FIFO batch auto-selection.
class StockOutFormScreen extends StatefulWidget {
  const StockOutFormScreen({
    super.key,
    required this.authStore,
    this.initialRequestId,
  });

  final AuthStore authStore;
  final int? initialRequestId;

  @override
  State<StockOutFormScreen> createState() => _StockOutFormScreenState();
}

class _StockOutFormScreenState extends State<StockOutFormScreen> {
  late final InventoryOpsService _invService;
  late final RequestService _reqService;

  String _statusFilter = 'ALL';
  List<RequestSummary> _approvedRequests = const [];
  int? _selectedRequestId;
  List<_IssueLine> _lines = [];
  late String _outDate;

  bool _isLoadingRequests = true;
  bool _isLoadingBatches = false;
  bool _isSubmitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _invService = InventoryOpsService(widget.authStore.apiClient);
    _reqService = RequestService(widget.authStore.apiClient);
    _outDate = _formatDate(DateTime.now());
    _loadApprovedRequests();
  }

  @override
  void dispose() {
    for (final l in _lines) {
      l.dispose();
    }
    super.dispose();
  }

  Future<void> _loadApprovedRequests() async {
    setState(() {
      _isLoadingRequests = true;
      _error = null;
    });
    const emptyPage = PageResult<RequestSummary>(
      content: [],
      page: 0,
      size: 50,
      totalElements: 0,
      totalPages: 1,
      last: true,
    );
    try {
      // Fetch APPROVED, PARTIAL, and PARTIALLY_ISSUED in parallel (matching web app)
      // because backend may return HTTP 200 with empty content for one of the partial names.
      final results = await Future.wait([
        _reqService.getRequests(status: 'APPROVED', page: 0, size: 50),
        _reqService
            .getRequests(status: 'PARTIAL', page: 0, size: 50)
            .catchError((_) => emptyPage),
        _reqService
            .getRequests(status: 'PARTIALLY_ISSUED', page: 0, size: 50)
            .catchError((_) => emptyPage),
      ]);
      if (!mounted) return;
      final seenIds = <int>{};
      final merged = [
        ...results[0].content,
        ...results[1].content,
        ...results[2].content,
      ].where((req) {
        if (!seenIds.add(req.requestId)) return false;
        final status = req.status.toUpperCase();
        return status != 'ISSUED' &&
            status != 'CANCELLED' &&
            status != 'REJECTED';
      }).toList();
      setState(() {
        _approvedRequests = merged;
        _isLoadingRequests = false;
      });
      if (widget.initialRequestId != null &&
          merged.any((r) => r.requestId == widget.initialRequestId)) {
        _selectRequest(widget.initialRequestId);
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _isLoadingRequests = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoadingRequests = false;
      });
    }
  }

  Future<void> _selectRequest(int? requestId) async {
    if (requestId == null) return;
    setState(() {
      _selectedRequestId = requestId;
      _isLoadingBatches = true;
    });

    for (final l in _lines) {
      l.dispose();
    }
    _lines = [];

    try {
      final detail = await _reqService.getRequestById(requestId);
      final pendingItems = detail.items.where((it) {
        final target = it.approvedQty > 0 ? it.approvedQty : it.requestQty;
        return (target - it.issuedQty) > 0;
      }).toList();

      final batchLists = await Future.wait(
        pendingItems.map(
          (it) => _invService
              .getAvailableBatches(it.stockId)
              .catchError((_) => const <StockInRecord>[]),
        ),
      );

      if (!mounted) return;
      final built = <_IssueLine>[];
      for (var i = 0; i < pendingItems.length; i++) {
        final it = pendingItems[i];
        final batches = batchLists[i];
        final target = it.approvedQty > 0 ? it.approvedQty : it.requestQty;
        final remainingToIssue = target - it.issuedQty;
        built.add(
          _IssueLine(
            itemId: it.stockId,
            pendingQty: remainingToIssue,
            batches: batches,
            // Auto-select oldest batch with remainingQty > 0 (FIFO)
            selectedBatchId: batches.isNotEmpty ? batches.first.stockInId : null,
          ),
        );
      }
      setState(() {
        _lines = built;
        _isLoadingBatches = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _isLoadingBatches = false);
      _showSnack(e.message);
    }
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (_selectedRequestId == null || _lines.isEmpty) {
      _showSnack('Select an approved request with pending items.');
      return;
    }

    final payloadItems = <Map<String, dynamic>>[];
    for (final line in _lines) {
      final qty = double.tryParse(line.qtyController.text.trim());
      if (qty == null || qty <= 0) {
        _showSnack('Quantity must be > 0 for item #${line.itemId}.');
        return;
      }
      final batch = line.batches
          .where((b) => b.stockInId == line.stockInId)
          .firstOrNull;
      if (batch == null || batch.remainingQty <= 0) {
        _showSnack('Remove out-of-stock item #${line.itemId} before issuing.');
        return;
      }
      if (qty > batch.remainingQty) {
        _showSnack(
          'Qty ($qty) exceeds batch #${batch.stockInId} available (${batch.remainingQty}).',
        );
        return;
      }
      payloadItems.add({
        'itemId': line.itemId,
        if (line.stockInId != null) 'stockInId': line.stockInId,
        'quantityOut': qty,
      });
    }

    setState(() => _isSubmitting = true);
    try {
      await _invService.issueStock(
        outDate: _outDate,
        requestId: _selectedRequestId!,
        items: payloadItems,
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      _showSnack(e.message);
    } catch (e) {
      _showSnack(e.toString());
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  String _formatDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  bool _isPartialStatus(String status) {
    final s = status.toUpperCase();
    return s == 'PARTIALLY_ISSUED' || s == 'PARTIAL';
  }

  List<RequestSummary> get _filteredRequests {
    if (_statusFilter == 'ALL') return _approvedRequests;
    if (_statusFilter == 'PARTIALLY_ISSUED') {
      return _approvedRequests
          .where((r) => _isPartialStatus(r.status))
          .toList();
    }
    return _approvedRequests
        .where((r) => r.status.toUpperCase() == _statusFilter)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final approvedCount = _approvedRequests
        .where((r) => r.status.toUpperCase() == 'APPROVED')
        .length;
    final partialCount =
        _approvedRequests.where((r) => _isPartialStatus(r.status)).length;
    final visibleRequests = _filteredRequests;

    return Scaffold(
      appBar: AppBar(title: const Text('Issue Stock (Dispatch)')),
      body: _isLoadingRequests
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? EmptyStateView(
                  icon: Icons.cloud_off_rounded,
                  title: 'Could not load approved requests',
                  message: _error!,
                  actionLabel: 'Retry',
                  onAction: _loadApprovedRequests,
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                  children: [
                    StatusFilterDropdown<String>(
                      label: 'Request Queue Filter',
                      selectedValue: _statusFilter,
                      onChanged: (v) => setState(() => _statusFilter = v),
                      items: [
                        StatusFilterOption(
                          value: 'ALL',
                          label: 'All Approved / Partial',
                          count: _approvedRequests.length,
                        ),
                        StatusFilterOption(
                          value: 'APPROVED',
                          label: 'Approved',
                          count: approvedCount,
                        ),
                        StatusFilterOption(
                          value: 'PARTIALLY_ISSUED',
                          label: 'Partially Issued',
                          count: partialCount,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            DropdownButtonFormField<int>(
                              initialValue: visibleRequests.any(
                                (r) => r.requestId == _selectedRequestId,
                              )
                                  ? _selectedRequestId
                                  : null,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Request ID *',
                              ),
                              items: visibleRequests
                                  .map(
                                    (r) => DropdownMenuItem(
                                      value: r.requestId,
                                      child: Text(
                                        'REQ-${r.requestId} • ${r.departmentName ?? 'Dept #${r.departmentId}'} [${r.status}]',
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: _selectRequest,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Out Date: $_outDate • Out By: #${widget.authStore.session?.empCode ?? ''}',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    fontFeatures: AppTheme.tabularFigures,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (_isLoadingBatches)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (_selectedRequestId != null && _lines.isEmpty)
                      const EmptyStateView(
                        icon: Icons.check_circle_outline_rounded,
                        title: 'Nothing pending',
                        message:
                            'All approved items in this request are already issued.',
                      )
                    else
                      ..._lines.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final line = entry.value;
                        final selectedBatch = line.batches
                            .where((b) => b.stockInId == line.stockInId)
                            .firstOrNull;
                        final avail = selectedBatch?.remainingQty ?? 0;
                        final rate = selectedBatch?.rate ?? 0;
                        final qty =
                            double.tryParse(line.qtyController.text.trim()) ??
                                0;
                        final lineTotal = qty * rate;

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Item ID #${line.itemId}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    if (_lines.length > 1)
                                      IconButton(
                                        tooltip: 'Remove row',
                                        onPressed: () {
                                          setState(() {
                                            line.dispose();
                                            _lines.removeAt(idx);
                                          });
                                        },
                                        icon: const Icon(
                                          Icons.delete_outline_rounded,
                                          size: 20,
                                        ),
                                      ),
                                  ],
                                ),
                                Text(
                                  line.batches.isEmpty
                                      ? 'Out of Stock (0) — remove row'
                                      : 'Avail: $avail • Req Rem: ${line.pendingQty}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: line.batches.isEmpty
                                            ? AppTheme.dangerRed
                                            : Theme.of(context)
                                                .colorScheme
                                                .onSurfaceVariant,
                                        fontWeight: line.batches.isEmpty
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        fontFeatures: AppTheme.tabularFigures,
                                      ),
                                ),
                                const SizedBox(height: 10),
                                if (line.batches.isNotEmpty)
                                  DropdownButtonFormField<int>(
                                    initialValue: line.stockInId,
                                    isExpanded: true,
                                    decoration: const InputDecoration(
                                      labelText: 'FIFO Batch',
                                    ),
                                    items: line.batches
                                        .map(
                                          (b) => DropdownMenuItem(
                                            value: b.stockInId,
                                            child: Text(
                                              'Batch #${b.stockInId} • ${b.inDate} • Rem: ${b.remainingQty} • ₹${b.rate}',
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (v) =>
                                        setState(() => line.stockInId = v),
                                  ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: line.qtyController,
                                        onChanged: (_) => setState(() {}),
                                        keyboardType: TextInputType.number,
                                        inputFormatters: [
                                          FilteringTextInputFormatter
                                              .digitsOnly,
                                        ],
                                        decoration: const InputDecoration(
                                          labelText: 'Quantity OUT *',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          'Rate: ₹${rate.toStringAsFixed(2)}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelSmall
                                              ?.copyWith(
                                                fontFeatures:
                                                    AppTheme.tabularFigures,
                                              ),
                                        ),
                                        Text(
                                          '₹${lineTotal.toStringAsFixed(2)}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall
                                              ?.copyWith(
                                                fontWeight: FontWeight.w800,
                                                fontFeatures:
                                                    AppTheme.tabularFigures,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    if (_lines.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      FilledButton(
                        onPressed: _isSubmitting ? null : _submit,
                        child: _isSubmitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Issue Stock'),
                      ),
                    ],
                  ],
                ),
    );
  }
}
