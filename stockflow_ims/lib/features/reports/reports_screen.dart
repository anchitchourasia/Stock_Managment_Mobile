import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/auth/auth_store.dart';
import '../../../core/models/api_response.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/empty_state_view.dart';
import '../../../shared/widgets/kpi_card.dart';
import '../../../shared/widgets/status_filter_dropdown.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../../shared/widgets/stockflow_loading_skeleton.dart';
import '../../../shared/widgets/stockflow_spline_chart.dart';
import '../dashboard/data/dashboard_service.dart';
import '../dashboard/models/dashboard_models.dart';
import '../inventory_ops/data/inventory_service.dart';
import '../inventory_ops/models/inventory_models.dart';
import '../requests/data/request_service.dart';
import '../requests/models/request_models.dart';

/// Reports & Management Analytics screen: Stock Ledger, Category/Dept Consumption, Monthly Usage & CSV copy.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key, required this.authStore});

  final AuthStore authStore;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  late final DashboardService _dashboardService;
  late final RequestService _requestService;
  late final InventoryOpsService _inventoryOpsService;
  final _ledgerSearchController = TextEditingController();

  int _selectedSection = 0; // 0: Ledger, 1: Usage, 2: Monthly, 3: Expired
  bool _monthlyShowValue = true;
  bool _isLoading = true;
  String? _error;

  List<StockLedgerRow> _ledger = const [];
  List<StockInRecord> _expiredBatches = const [];
  DashboardAnalytics _analytics = const DashboardAnalytics(
    categoryConsumption: [],
    departmentConsumption: [],
    monthlyUsage: [],
  );

  @override
  void initState() {
    super.initState();
    _dashboardService = DashboardService(widget.authStore.apiClient);
    _requestService = RequestService(widget.authStore.apiClient);
    _inventoryOpsService = InventoryOpsService(widget.authStore.apiClient);
    _loadReports();
  }

  @override
  void dispose() {
    _ledgerSearchController.dispose();
    super.dispose();
  }

  Future<void> _loadReports() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final results = await Future.wait([
        _dashboardService.getStockLedger(page: 0, size: 100),
        _dashboardService.getAnalytics(),
        _requestService
            .getDepartments()
            .catchError((_) => const <DepartmentLookup>[]),
        _inventoryOpsService
            .getStockIn(page: 0, size: 200)
            .catchError(
              (_) => const PageResult<StockInRecord>(
                content: [],
                page: 0,
                size: 200,
                totalElements: 0,
                totalPages: 0,
                last: true,
              ),
            ),
      ]);

      final ledgerPage = results[0] as PageResult<StockLedgerRow>;
      final rawAnalytics = results[1] as DashboardAnalytics;
      final departments = results[2] as List<DepartmentLookup>;
      final stockInPage = results[3] as PageResult<StockInRecord>;

      final expired = stockInPage.content
          .where(
            (b) =>
                (b.batchStatus ?? '').toUpperCase() == 'EXPIRED' ||
                b.expiredQty > 0,
          )
          .toList()
        ..sort((a, b) => b.stockInId.compareTo(a.stockInId));

      final deptMap = {
        for (final d in departments) d.id: d.departmentName,
      };
      final resolvedDepts = rawAnalytics.departmentConsumption.map((d) {
        final rawName = d.departmentName.trim();
        final needsResolve =
            rawName.isEmpty || RegExp(r'^Dept\s*#?\d+$', caseSensitive: false).hasMatch(rawName);
        final resolvedName = needsResolve
            ? (deptMap[d.departmentId] ??
                (rawName.isNotEmpty ? rawName : 'Department ${d.departmentId}'))
            : rawName;
        return DepartmentConsumption(
          departmentId: d.departmentId,
          departmentName: resolvedName,
          quantity: d.quantity,
          value: d.value,
        );
      }).toList();

      if (!mounted) return;
      setState(() {
        _ledger = ledgerPage.content;
        _expiredBatches = expired;
        _analytics = DashboardAnalytics(
          categoryConsumption: rawAnalytics.categoryConsumption,
          departmentConsumption: resolvedDepts,
          monthlyUsage: rawAnalytics.monthlyUsage,
        );
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load reports.';
        _isLoading = false;
      });
    }
  }

  List<StockLedgerRow> get _filteredLedger {
    final q = _ledgerSearchController.text.trim().toLowerCase();
    if (q.isEmpty) return _ledger;
    return _ledger
        .where(
          (r) =>
              r.itemCode.toLowerCase().contains(q) ||
              r.itemName.toLowerCase().contains(q),
        )
        .toList();
  }

  String _formatLedgerStatus(String status) {
    switch (status) {
      case 'IN_STOCK':
        return 'In Stock';
      case 'LOW_STOCK':
        return 'Low Stock';
      case 'OUT_OF_STOCK':
        return 'Out of Stock';
      case 'BLOCKED':
        return 'Blocked';
      default:
        return status;
    }
  }

  double _rowExpiredQty(StockLedgerRow row) {
    if (row.expiredQty != null) return row.expiredQty!;
    var total = 0.0;
    for (final b in _expiredBatches) {
      if (b.itemId == row.itemId) {
        total += b.expiredQty > 0 ? b.expiredQty : b.remainingQty;
      }
    }
    return total;
  }

  Future<void> _copyLedgerCsv() async {
    final buf = StringBuffer(
      'Item Code,Item Name,Total IN,Total OUT,Expired,Closing Stock,Min Stock Level,Status\n',
    );
    for (final r in _ledger) {
      final safeName = '"${r.itemName.replaceAll('"', '""')}"';
      buf.writeln(
        '${r.itemCode},$safeName,${r.totalIn},${r.totalOut},${_rowExpiredQty(r)},${r.closingStock},${r.minStockLevel},${_formatLedgerStatus(r.status)}',
      );
    }
    await Clipboard.setData(ClipboardData(text: buf.toString()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Stock Ledger CSV copied to clipboard.')),
    );
  }

  Future<void> _copyExpiredCsv() async {
    final buf = StringBuffer(
      'Batch ID,Batch QR,Item Code,Item Name,In Date,Expiry Date,Qty IN,Expired Qty,Rate,Loss Value,Status\n',
    );
    for (final b in _expiredBatches) {
      final safeName = '"${b.itemName.replaceAll('"', '""')}"';
      final expQty = b.expiredQty > 0 ? b.expiredQty : b.remainingQty;
      final loss = expQty * b.rate;
      buf.writeln(
        '${b.stockInId},${b.batchQrCode},${b.itemCode},$safeName,${b.inDate},${b.expiryDate ?? ''},${b.quantityIn},$expQty,${b.rate},${loss.toStringAsFixed(2)},EXPIRED',
      );
    }
    await Clipboard.setData(ClipboardData(text: buf.toString()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Expired Batches CSV copied to clipboard.')),
    );
  }

  Future<void> _copyMonthlyCsv() async {
    final buf = StringBuffer('Month,Total IN Qty,Total OUT Qty,OUT Value (INR)\n');
    for (final m in _analytics.monthlyUsage) {
      buf.writeln('${m.month},${m.inQty},${m.outQty},${m.outValue}');
    }
    await Clipboard.setData(ClipboardData(text: buf.toString()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Monthly Usage CSV copied to clipboard.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (_isLoading) {
      return const StockFlowListSkeleton(showHeaderBanner: true);
    }

    if (_error != null) {
      return RefreshIndicator(
        onRefresh: _loadReports,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            EmptyStateView(
              icon: Icons.error_outline_rounded,
              title: 'Could not load reports',
              message: _error!,
              actionLabel: 'Retry',
              onAction: _loadReports,
            ),
          ],
        ),
      );
    }

    final lowOrOut = _ledger
        .where((r) => r.status == 'LOW_STOCK' || r.status == 'OUT_OF_STOCK')
        .length;
    DepartmentConsumption? topDept;
    if (_analytics.departmentConsumption.isNotEmpty) {
      topDept = _analytics.departmentConsumption.reduce(
        (a, b) => a.quantity >= b.quantity ? a : b,
      );
    }

    return RefreshIndicator(
      onRefresh: _loadReports,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          GridView.count(
            crossAxisCount: 2,
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.45,
            children: [
              KpiCard(
                title: 'Ledger Items',
                value: '${_ledger.length}',
                subtitle: '$lowOrOut low / out of stock',
                icon: Icons.inventory_2_outlined,
                accentColor: AppTheme.brandPrimary,
              ),
              KpiCard(
                title: 'Top Department',
                value: topDept != null
                    ? '${topDept.quantity.toStringAsFixed(0)} qty'
                    : '—',
                subtitle: topDept?.departmentName ?? 'No consumption yet',
                icon: Icons.apartment_rounded,
                accentColor: AppTheme.brandAccent,
              ),
            ],
          ),
          const SizedBox(height: 12),
          StatusFilterDropdown<int>(
            label: 'Report Section',
            prefixIcon: Icons.analytics_outlined,
            selectedValue: _selectedSection,
            onChanged: (v) => setState(() => _selectedSection = v),
            items: [
              StatusFilterOption(
                value: 0,
                label: 'Stock Ledger',
                icon: Icons.list_alt_rounded,
                count: _ledger.length,
              ),
              StatusFilterOption(
                value: 1,
                label: 'Category & Dept Usage',
                icon: Icons.bar_chart_rounded,
                count: _analytics.categoryConsumption.length +
                    _analytics.departmentConsumption.length,
              ),
              StatusFilterOption(
                value: 2,
                label: 'Monthly Usage',
                icon: Icons.calendar_month_outlined,
                count: _analytics.monthlyUsage.length,
              ),
              StatusFilterOption(
                value: 3,
                label: 'Expired Batches',
                icon: Icons.event_busy_rounded,
                count: _expiredBatches.length,
                alertCount: true,
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_selectedSection == 0) ...[
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ledgerSearchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Filter ledger by code or name...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _ledgerSearchController.text.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _ledgerSearchController.clear();
                                setState(() {});
                              },
                              icon: const Icon(Icons.clear_rounded),
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  tooltip: 'Copy Ledger CSV',
                  onPressed: _ledger.isEmpty ? null : _copyLedgerCsv,
                  icon: const Icon(Icons.copy_all_rounded),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_filteredLedger.isEmpty)
              const EmptyStateView(
                icon: Icons.inventory_2_outlined,
                title: 'No ledger rows',
                message: 'No stock ledger items match your filter.',
              )
            else
              ..._filteredLedger.map(
                (row) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  row.itemName,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              StatusBadge(status: row.status),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            row.itemCode,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontFeatures: AppTheme.tabularFigures,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 14,
                            runSpacing: 4,
                            children: [
                              Text(
                                'IN: ${row.totalIn}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontFeatures: AppTheme.tabularFigures,
                                ),
                              ),
                              Text(
                                'OUT: ${row.totalOut}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontFeatures: AppTheme.tabularFigures,
                                ),
                              ),
                              if (_rowExpiredQty(row) > 0)
                                Text(
                                  'Expired: ${_rowExpiredQty(row).toStringAsFixed(0)}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: AppTheme.dangerRed,
                                    fontWeight: FontWeight.w700,
                                    fontFeatures: AppTheme.tabularFigures,
                                  ),
                                ),
                              Text(
                                'Closing: ${row.closingStock}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: AppTheme.tabularFigures,
                                ),
                              ),
                              Text(
                                'Min: ${row.minStockLevel}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  fontFeatures: AppTheme.tabularFigures,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ] else if (_selectedSection == 1) ...[
            _ConsumptionCard(
              title: 'Category Consumption',
              emptyMessage: 'No category consumption recorded yet.',
              entries: _analytics.categoryConsumption
                  .map(
                    (c) => _ConsumptionEntry(
                      label: c.name,
                      quantity: c.quantity,
                      value: c.value,
                    ),
                  )
                  .toList(),
              accentColor: AppTheme.brandPrimary,
            ),
            const SizedBox(height: 12),
            _ConsumptionCard(
              title: 'Department Consumption',
              emptyMessage: 'No department consumption recorded yet.',
              entries: _analytics.departmentConsumption
                  .map(
                    (d) => _ConsumptionEntry(
                      label: d.departmentName,
                      quantity: d.quantity,
                      value: d.value,
                    ),
                  )
                  .toList(),
              accentColor: AppTheme.brandAccent,
            ),
          ] else if (_selectedSection == 2) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Monthly IN vs OUT',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                FilledButton.tonalIcon(
                  onPressed:
                      _analytics.monthlyUsage.isEmpty ? null : _copyMonthlyCsv,
                  icon: const Icon(Icons.copy_all_rounded, size: 18),
                  label: const Text('Copy CSV'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (_analytics.monthlyUsage.isEmpty)
              const EmptyStateView(
                icon: Icons.calendar_month_outlined,
                title: 'No monthly usage data',
                message: 'Monthly stock movements will appear here.',
              )
            else ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: StockFlowSplineChart(
                  title: _monthlyShowValue
                      ? 'Monthly Consumption Value'
                      : 'Monthly Issued Quantity',
                  subtitle: 'Tap or drag curve to inspect months',
                  points: _analytics.monthlyUsage
                      .map(
                        (m) => SplinePoint(
                          label: m.month,
                          value: _monthlyShowValue ? m.outValue : m.outQty,
                          formattedValue: _monthlyShowValue
                              ? '₹${m.outValue.toStringAsFixed(0)}'
                              : '${m.outQty.toStringAsFixed(0)} qty',
                        ),
                      )
                      .toList(),
                  trailing: SegmentedButton<bool>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: false, label: Text('Qty')),
                      ButtonSegment(value: true, label: Text('₹')),
                    ],
                    selected: {_monthlyShowValue},
                    onSelectionChanged: (s) =>
                        setState(() => _monthlyShowValue = s.first),
                  ),
                ),
              ),
              ..._analytics.monthlyUsage.map(
                (m) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  m.month,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    fontFeatures: AppTheme.tabularFigures,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'IN: ${m.inQty} • OUT: ${m.outQty}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    fontFeatures: AppTheme.tabularFigures,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '₹${m.outValue.toStringAsFixed(2)}',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.brandPrimary,
                              fontFeatures: AppTheme.tabularFigures,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ] else if (_selectedSection == 3) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Expired & Quarantined Batches',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'Copy Expired Batches CSV',
                  onPressed:
                      _expiredBatches.isEmpty ? null : _copyExpiredCsv,
                  icon: const Icon(Icons.copy_all_rounded),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (_expiredBatches.isEmpty)
              const EmptyStateView(
                icon: Icons.verified_outlined,
                title: 'No expired batches',
                message: 'All stock batches are currently active or depleted.',
              )
            else ...[
              Container(
                padding: const EdgeInsets.all(14),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: AppTheme.dangerRed.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppTheme.dangerRed.withValues(alpha: 0.28),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.event_busy_rounded,
                      color: AppTheme.dangerRed,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${_expiredBatches.length} batch(es) • ${_expiredBatches.fold<double>(0, (s, b) => s + (b.expiredQty > 0 ? b.expiredQty : b.remainingQty)).toStringAsFixed(0)} units quarantined',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.dangerRed,
                        ),
                      ),
                    ),
                    Text(
                      '₹${_expiredBatches.fold<double>(0, (s, b) => s + ((b.expiredQty > 0 ? b.expiredQty : b.remainingQty) * b.rate)).toStringAsFixed(0)}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppTheme.dangerRed,
                        fontFeatures: AppTheme.tabularFigures,
                      ),
                    ),
                  ],
                ),
              ),
              ..._expiredBatches.map((b) {
                final expQty =
                    b.expiredQty > 0 ? b.expiredQty : b.remainingQty;
                final loss = expQty * b.rate;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  b.itemName,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const StatusBadge(status: 'EXPIRED'),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Batch #${b.stockInId} • ${b.itemCode} • Exp: ${b.expiryDate ?? '—'}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontFeatures: AppTheme.tabularFigures,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Text(
                                'In: ${b.quantityIn.toStringAsFixed(0)}',
                                style: theme.textTheme.bodySmall,
                              ),
                              const SizedBox(width: 14),
                              Text(
                                'Expired: ${expQty.toStringAsFixed(0)}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppTheme.dangerRed,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                'Loss ₹${loss.toStringAsFixed(2)}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppTheme.dangerRed,
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: AppTheme.tabularFigures,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ],
        ],
      ),
    );
  }
}

class _ConsumptionEntry {
  const _ConsumptionEntry({
    required this.label,
    required this.quantity,
    required this.value,
  });

  final String label;
  final double quantity;
  final double value;
}

class _ConsumptionCard extends StatelessWidget {
  const _ConsumptionCard({
    required this.title,
    required this.emptyMessage,
    required this.entries,
    required this.accentColor,
  });

  final String title;
  final String emptyMessage;
  final List<_ConsumptionEntry> entries;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final maxQty = entries.isEmpty
        ? 1.0
        : entries.map((e) => e.quantity).reduce(math.max).clamp(1.0, double.infinity);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            if (entries.isEmpty)
              Text(
                emptyMessage,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              )
            else
              ...entries.map((entry) {
                final progress = (entry.quantity / maxQty).clamp(0.0, 1.0);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              entry.label,
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            '${entry.quantity.toStringAsFixed(0)} qty • ₹${entry.value.toStringAsFixed(0)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontFeatures: AppTheme.tabularFigures,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 7,
                          color: accentColor,
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
