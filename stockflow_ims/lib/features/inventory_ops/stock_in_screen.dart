import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/auth/auth_store.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/empty_state_view.dart';
import '../../shared/widgets/liquid_glass_bar.dart';
import '../../shared/widgets/status_badge.dart';
import '../../shared/widgets/stockflow_loading_skeleton.dart';
import 'data/inventory_service.dart';
import 'models/inventory_models.dart';
import 'stock_in_form_screen.dart';

/// Stock IN batch receipts list with QR Print status toggle and Receive Stock FAB.
class StockInScreen extends StatefulWidget {
  const StockInScreen({super.key, required this.authStore});

  final AuthStore authStore;

  @override
  State<StockInScreen> createState() => _StockInScreenState();
}

class _StockInScreenState extends State<StockInScreen> {
  late final InventoryOpsService _service;

  List<StockInRecord> _records = const [];
  int _page = 0;
  bool _isLast = true;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _isReconciling = false;
  String? _error;

  bool get _canReconcileExpired => widget.authStore.hasAnyRole(
        const ['ADMIN', 'STOREKEEPER', 'AUDITOR'],
      );

  @override
  void initState() {
    super.initState();
    _service = InventoryOpsService(widget.authStore.apiClient);
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    setState(() {
      _isLoading = true;
      _error = null;
      _page = 0;
    });

    try {
      final res = await _service.getStockIn(page: 0, size: 20);
      if (!mounted) return;
      setState(() {
        _records = res.content;
        _isLast = res.last;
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

  Future<void> _loadMore() async {
    if (_isLoadingMore || _isLast) return;
    setState(() => _isLoadingMore = true);
    try {
      final nextPage = _page + 1;
      final res = await _service.getStockIn(page: nextPage, size: 20);
      if (!mounted) return;
      setState(() {
        _page = nextPage;
        _records = [..._records, ...res.content];
        _isLast = res.last;
        _isLoadingMore = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoadingMore = false);
    }
  }

  Future<void> _markQrPrinted(StockInRecord record) async {
    try {
      final updated = await _service.markQrPrinted(record.stockInId);
      if (!mounted) return;
      setState(() {
        _records = _records
            .map((r) => r.stockInId == updated.stockInId ? updated : r)
            .toList();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Batch #${record.stockInId} marked QR printed.'),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  Future<void> _reconcileExpired() async {
    if (_isReconciling || !_canReconcileExpired) return;
    setState(() => _isReconciling = true);
    try {
      await _service.reconcileExpired();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Expired batches reconciled and quarantined.'),
        ),
      );
      await _loadInitial();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } finally {
      if (mounted) setState(() => _isReconciling = false);
    }
  }

  Future<void> _copyCsv() async {
    final buf = StringBuffer(
      'Stock IN ID,Transaction Type,PO Number,PO Line,In Date,Item Code,Item Name,Store Vendor,Qty In,Remaining Qty,Expired Qty,Batch Status,Rate,Total Value,Expiry Date,Invoice No,Batch QR,QR Printed\n',
    );
    for (final r in _records) {
      final safeName = '"${r.itemName.replaceAll('"', '""')}"';
      final safeVendor = '"${(r.storeVendor ?? '').replaceAll('"', '""')}"';
      final txType = r.transactionType ?? 'PURCHASE';
      final status = r.batchStatus ??
          (r.expiredQty > 0
              ? 'EXPIRED'
              : (r.remainingQty <= 0 ? 'DEPLETED' : 'ACTIVE'));
      buf.writeln(
        '${r.stockInId},$txType,"${r.poNumber ?? ''}","${r.poLineNumber ?? ''}",${r.inDate},${r.itemCode},$safeName,$safeVendor,${r.quantityIn},${r.remainingQty},${r.expiredQty},$status,${r.rate},${r.totalValue},${r.expiryDate ?? ''},${r.invoiceNo ?? ''},${r.batchQrCode},${r.qrPrinted ? 'Yes' : 'No'}',
      );
    }
    await Clipboard.setData(ClipboardData(text: buf.toString()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied ${_records.length} Stock IN row(s) to CSV.')),
    );
  }

  void _showQrPreviewSheet(StockInRecord record) {
    final qr = record.batchQrCode.isNotEmpty
        ? record.batchQrCode
        : '${record.itemCode}|${record.stockInId}';
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        final scheme = theme.colorScheme;
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Batch QR Label',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  StatusBadge(
                    status: record.qrPrinted ? 'QR PRINTED' : 'QR PENDING',
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: scheme.outlineVariant.withValues(alpha: 0.5),
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.black12),
                      ),
                      child: const Icon(
                        Icons.qr_code_2_rounded,
                        size: 96,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SelectableText(
                      qr,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontFeatures: AppTheme.tabularFigures,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${record.itemName} (${record.itemCode})',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      'Batch #${record.stockInId} • In: ${record.inDate} • Rem: ${record.remainingQty}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontFeatures: AppTheme.tabularFigures,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: qr));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Copied "$qr"')),
                        );
                      },
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      label: const Text('Copy QR'),
                    ),
                  ),
                  if (!record.qrPrinted) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () async {
                          Navigator.pop(ctx);
                          await _markQrPrinted(record);
                        },
                        icon: const Icon(Icons.print_rounded, size: 18),
                        label: const Text('Mark Printed'),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openReceiveForm() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => StockInFormScreen(authStore: widget.authStore),
      ),
    );
    if (created == true) {
      await _loadInitial();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildBody(),
      floatingActionButton: widget.authStore.canReceiveStock
          ? Padding(
              padding: EdgeInsets.only(bottom: LiquidGlassBarInset.of(context)),
              child: FloatingActionButton.extended(
                onPressed: _openReceiveForm,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Receive Stock'),
              ),
            )
          : null,
    );
  }

  Widget _buildBody() {
    if (_isLoading && _records.isEmpty) {
      return const StockFlowListSkeleton();
    }
    if (_error != null && _records.isEmpty) {
      return EmptyStateView(
        icon: Icons.cloud_off_rounded,
        title: 'Could not load Stock IN',
        message: _error!,
        actionLabel: 'Retry',
        onAction: _loadInitial,
      );
    }
    if (_records.isEmpty) {
      return EmptyStateView(
        icon: Icons.move_to_inbox_outlined,
        title: 'No Stock IN batches',
        message: 'Received stock batches will appear here.',
        actionLabel: 'Refresh',
        onAction: _loadInitial,
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${_records.length} batch(es) loaded',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: const Color(0xFFCBD5E1),
                        fontWeight: FontWeight.w600,
                        fontFeatures: AppTheme.tabularFigures,
                      ),
                ),
              ),
              if (_canReconcileExpired) ...[
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white38),
                  ),
                  onPressed: _isReconciling ? null : _reconcileExpired,
                  icon: _isReconciling
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.event_busy_rounded, size: 16),
                  label: Text(
                    _isReconciling ? 'Reconciling...' : 'Reconcile Expired',
                  ),
                ),
                const SizedBox(width: 8),
              ],
              IconButton.filledTonal(
                tooltip: 'Copy CSV',
                onPressed: _copyCsv,
                icon: const Icon(Icons.copy_all_rounded),
              ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadInitial,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 88),
              itemCount: _records.length + (_isLast ? 0 : 1),
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                if (index >= _records.length) {
                  return Center(
                    child: TextButton.icon(
                      onPressed: _isLoadingMore ? null : _loadMore,
                      icon: _isLoadingMore
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.expand_more_rounded),
                      label: Text(_isLoadingMore ? 'Loading...' : 'Load More'),
                    ),
                  );
                }
                final r = _records[index];
                return _StockInCard(
                  record: r,
                  onTap: () => _showQrPreviewSheet(r),
                  onMarkQrPrinted:
                      !r.qrPrinted ? () => _markQrPrinted(r) : null,
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _StockInCard extends StatelessWidget {
  const _StockInCard({
    required this.record,
    required this.onTap,
    this.onMarkQrPrinted,
  });

  final StockInRecord record;
  final VoidCallback onTap;
  final VoidCallback? onMarkQrPrinted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    record.itemName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                StatusBadge(
                  status: record.batchStatus ??
                      (record.expiredQty > 0
                          ? 'EXPIRED'
                          : (record.remainingQty <= 0 ? 'DEPLETED' : 'ACTIVE')),
                ),
                const SizedBox(width: 6),
                StatusBadge(
                  status: record.qrPrinted ? 'QR PRINTED' : 'QR PENDING',
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Batch #${record.stockInId} • ${record.transactionType ?? 'PURCHASE'} • ${record.itemCode} • ${record.inDate}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (record.poNumber != null || record.storeVendor != null) ...[
              const SizedBox(height: 3),
              Text(
                [
                  if (record.poNumber != null)
                    'PO: ${record.poNumber}${record.poLineNumber != null ? '/${record.poLineNumber}' : ''}',
                  if (record.storeVendor != null)
                    'Vendor: ${record.storeVendor}',
                ].join(' • '),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppTheme.brandPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                _metric('In', _fmt(record.quantityIn)),
                const SizedBox(width: 16),
                _metric('Remaining', _fmt(record.remainingQty)),
                if (record.expiredQty > 0) ...[
                  const SizedBox(width: 16),
                  _metric('Expired', _fmt(record.expiredQty)),
                ],
                const SizedBox(width: 16),
                _metric('Rate', '₹ ${_fmt(record.rate)}'),
                const Spacer(),
                Text(
                  '₹ ${_fmt(record.totalValue)}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontFeatures: AppTheme.tabularNumberStyle.fontFeatures,
                  ),
                ),
              ],
            ),
            if (record.invoiceNo?.isNotEmpty == true ||
                record.expiryDate?.isNotEmpty == true ||
                record.batchQrCode.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 4,
                children: [
                  if (record.invoiceNo?.isNotEmpty == true)
                    Text(
                      'Inv: ${record.invoiceNo}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  if (record.expiryDate?.isNotEmpty == true)
                    Text(
                      'Exp: ${record.expiryDate}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  if (record.batchQrCode.isNotEmpty)
                    Text(
                      'QR: ${record.batchQrCode}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ],
            if (onMarkQrPrinted != null) ...[
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  onPressed: onMarkQrPrinted,
                  icon: const Icon(Icons.qr_code_2_rounded, size: 18),
                  label: const Text('Mark QR Printed'),
                ),
              ),
            ],
          ],
        ),
        ),
      ),
    );
  }

  Widget _metric(String label, String val) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        Text(
          val,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            fontFeatures: AppTheme.tabularNumberStyle.fontFeatures,
          ),
        ),
      ],
    );
  }

  String _fmt(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);
}
