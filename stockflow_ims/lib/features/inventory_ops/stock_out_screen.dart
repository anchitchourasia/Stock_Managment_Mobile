import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/auth/auth_store.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/empty_state_view.dart';
import 'data/inventory_service.dart';
import 'models/inventory_models.dart';
import 'stock_out_form_screen.dart';

/// Stock OUT (FIFO) history list with Issue Stock FAB.
class StockOutScreen extends StatefulWidget {
  const StockOutScreen({super.key, required this.authStore});

  final AuthStore authStore;

  @override
  State<StockOutScreen> createState() => _StockOutScreenState();
}

class _StockOutScreenState extends State<StockOutScreen> {
  late final InventoryOpsService _service;

  List<StockOutRecord> _records = const [];
  int _page = 0;
  bool _isLast = true;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _error;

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
      final res = await _service.getStockOut(page: 0, size: 20);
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
      final res = await _service.getStockOut(page: nextPage, size: 20);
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

  Future<void> _copyCsv() async {
    final buf = StringBuffer(
      'Stock OUT ID,Out Date,Request ID,Batch ID,Item Code,Item Name,Qty Out,Rate,Total Value\n',
    );
    for (final r in _records) {
      final safeName = '"${r.itemName.replaceAll('"', '""')}"';
      buf.writeln(
        '${r.stockOutId},${r.outDate},${r.requestId},${r.stockInId},${r.itemCode},$safeName,${r.quantityOut},${r.rate},${r.totalValue}',
      );
    }
    await Clipboard.setData(ClipboardData(text: buf.toString()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied ${_records.length} Stock OUT row(s) to CSV.'),
      ),
    );
  }

  Future<void> _openIssueForm() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => StockOutFormScreen(authStore: widget.authStore),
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
      floatingActionButton: widget.authStore.canIssueStock
          ? FloatingActionButton.extended(
              onPressed: _openIssueForm,
              icon: const Icon(Icons.outbox_rounded),
              label: const Text('Issue Stock'),
            )
          : null,
    );
  }

  Widget _buildBody() {
    if (_isLoading && _records.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _records.isEmpty) {
      return EmptyStateView(
        icon: Icons.cloud_off_rounded,
        title: 'Could not load Stock OUT',
        message: _error!,
        actionLabel: 'Retry',
        onAction: _loadInitial,
      );
    }
    if (_records.isEmpty) {
      return EmptyStateView(
        icon: Icons.outbox_outlined,
        title: 'No Stock OUT records',
        message: 'Issued stock records will appear here.',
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
                  '${_records.length} issue record(s) loaded',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                        fontFeatures: AppTheme.tabularFigures,
                      ),
                ),
              ),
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
                return _StockOutCard(record: _records[index]);
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _StockOutCard extends StatelessWidget {
  const _StockOutCard({required this.record});

  final StockOutRecord record;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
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
                Text(
                  'REQ-${record.requestId}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Issue #${record.stockOutId} • Batch #${record.stockInId} • ${record.itemCode} • ${record.outDate}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _metric('Issued Qty', _fmt(record.quantityOut)),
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
          ],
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
