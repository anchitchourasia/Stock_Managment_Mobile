import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/auth/auth_store.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/empty_state_view.dart';
import '../../shared/widgets/kpi_card.dart';
import '../../shared/widgets/liquid_glass_bar.dart';
import '../../shared/widgets/status_badge.dart';
import '../../shared/widgets/stockflow_loading_skeleton.dart';
import '../requests/data/request_service.dart';
import '../requests/models/request_models.dart';
import '../requests/widgets/workflow_tracker.dart';
import 'data/inventory_service.dart';
import 'models/inventory_models.dart';
import 'stock_out_form_screen.dart';

/// Combined item + source batch line inside a request-grouped dispatch record.
class _DispatchBatchLine {
  const _DispatchBatchLine({
    required this.itemId,
    required this.itemCode,
    required this.itemName,
    required this.stockInId,
    required this.quantityOut,
    required this.rate,
    required this.totalValue,
  });

  final int itemId;
  final String itemCode;
  final String itemName;
  final int stockInId;
  final double quantityOut;
  final double rate;
  final double totalValue;
}

/// Request-grouped Dispatch Transaction Ledger entry (no Dispatch ID shown).
class _DispatchRequestGroup {
  const _DispatchRequestGroup({
    required this.requestId,
    required this.dateLabel,
    required this.outBySet,
    required this.lines,
    required this.rawCount,
    required this.totalQty,
    required this.totalValue,
  });

  final int requestId;
  final String dateLabel;
  final List<int> outBySet;
  final List<_DispatchBatchLine> lines;
  final int rawCount;
  final double totalQty;
  final double totalValue;
}

/// Dispatch Records (/stock-out/records): 4 KPI cards, scalable filter bar,
/// Request-grouped ledger, CSV export, and 3-section Trace modal.
class StockOutScreen extends StatefulWidget {
  const StockOutScreen({super.key, required this.authStore});

  final AuthStore authStore;

  @override
  State<StockOutScreen> createState() => _StockOutScreenState();
}

class _StockOutScreenState extends State<StockOutScreen> {
  late final InventoryOpsService _service;
  late final RequestService _requestService;

  final _searchController = TextEditingController();
  final _requestIdController = TextEditingController();
  final _empCodeController = TextEditingController();
  DateTimeRange? _dateRange;

  List<StockOutRecord> _records = const [];
  Map<int, StockInRecord> _batchById = const {};
  Map<int, String> _vendorNames = const {};
  int _page = 0;
  bool _isLast = true;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _service = InventoryOpsService(widget.authStore.apiClient);
    _requestService = RequestService(widget.authStore.apiClient);
    _loadInitial();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _requestIdController.dispose();
    _empCodeController.dispose();
    super.dispose();
  }

  Future<void> _loadInitial() async {
    setState(() {
      _isLoading = true;
      _error = null;
      _page = 0;
    });

    try {
      final results = await Future.wait<Object>([
        _service.getStockOut(page: 0, size: 100),
        _service.getStockIn(page: 0, size: 200).catchError(
              (_) => _service.getStockIn(page: 0, size: 50),
            ),
        _service.getVendors().catchError((_) => const <VendorLookup>[]),
      ]);
      if (!mounted) return;
      final outRes = results[0] as dynamic;
      final inRes = results[1] as dynamic;
      final vendors = results[2] as List<VendorLookup>;
      setState(() {
        _records = List<StockOutRecord>.from(outRes.content);
        _isLast = outRes.last as bool;
        _batchById = {
          for (final b in List<StockInRecord>.from(inRes.content))
            b.stockInId: b,
        };
        _vendorNames = {for (final v in vendors) v.id: v.vendorName};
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
      final res = await _service.getStockOut(page: nextPage, size: 100);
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

  List<StockOutRecord> get _filteredRecords {
    final q = _searchController.text.trim().toLowerCase();
    final reqFilter = _requestIdController.text.trim();
    final empFilter = _empCodeController.text.trim();
    final fromStr = _dateRange != null ? _fmtDate(_dateRange!.start) : null;
    final toStr = _dateRange != null ? _fmtDate(_dateRange!.end) : null;

    return _records.where((r) {
      if (reqFilter.isNotEmpty && !r.requestId.toString().contains(reqFilter)) {
        return false;
      }
      if (empFilter.isNotEmpty && !r.outBy.toString().contains(empFilter)) {
        return false;
      }
      final day = r.outDate.length >= 10 ? r.outDate.substring(0, 10) : r.outDate;
      if (fromStr != null && day.compareTo(fromStr) < 0) return false;
      if (toStr != null && day.compareTo(toStr) > 0) return false;

      if (q.isNotEmpty) {
        final batch = _batchById[r.stockInId];
        final haystack = [
          r.itemCode,
          r.itemName,
          r.stockInId.toString(),
          batch?.batchQrCode ?? '',
          batch?.invoiceNo ?? '',
        ].join(' ').toLowerCase();
        if (!haystack.contains(q)) return false;
      }
      return true;
    }).toList();
  }

  List<_DispatchRequestGroup> _groupByRequest(List<StockOutRecord> rows) {
    final byReq = <int, List<StockOutRecord>>{};
    for (final r in rows) {
      byReq.putIfAbsent(r.requestId, () => []).add(r);
    }

    final groups = <_DispatchRequestGroup>[];
    for (final entry in byReq.entries) {
      final list = entry.value;
      final dates = list
          .map((e) => e.outDate.length >= 10 ? e.outDate.substring(0, 10) : e.outDate)
          .where((d) => d.isNotEmpty)
          .toSet()
          .toList()
        ..sort();
      final dateLabel = dates.isEmpty
          ? '—'
          : (dates.length == 1 ? dates.first : '${dates.first} → ${dates.last}');

      final outBySet = list.map((e) => e.outBy).toSet().toList()..sort();

      // Combine same itemId + stockInId entries
      final combined = <String, _DispatchBatchLine>{};
      for (final r in list) {
        final key = '${r.itemId}:${r.stockInId}';
        final prev = combined[key];
        if (prev == null) {
          combined[key] = _DispatchBatchLine(
            itemId: r.itemId,
            itemCode: r.itemCode,
            itemName: r.itemName,
            stockInId: r.stockInId,
            quantityOut: r.quantityOut,
            rate: r.rate,
            totalValue: r.totalValue,
          );
        } else {
          combined[key] = _DispatchBatchLine(
            itemId: prev.itemId,
            itemCode: prev.itemCode,
            itemName: prev.itemName,
            stockInId: prev.stockInId,
            quantityOut: prev.quantityOut + r.quantityOut,
            rate: prev.rate,
            totalValue: prev.totalValue + r.totalValue,
          );
        }
      }

      final totalQty = list.fold<double>(0, (s, e) => s + e.quantityOut);
      final totalVal = list.fold<double>(0, (s, e) => s + e.totalValue);

      groups.add(
        _DispatchRequestGroup(
          requestId: entry.key,
          dateLabel: dateLabel,
          outBySet: outBySet,
          lines: combined.values.toList(),
          rawCount: list.length,
          totalQty: totalQty,
          totalValue: totalVal,
        ),
      );
    }

    groups.sort((a, b) => b.requestId.compareTo(a.requestId));
    return groups;
  }

  Future<void> _copyCsv(List<_DispatchRequestGroup> groups) async {
    final buf = StringBuffer(
      'Request ID,Out Date,Issued By,Item Code,Item Name,Batch ID,Batch QR,Batch In Date,Expiry Date,Batch Status,Vendor,Invoice No,Qty Out,Rate,Total Value\n',
    );
    for (final g in groups) {
      final issuedBy = g.outBySet.map((e) => 'EMP-$e').join(' / ');
      for (final line in g.lines) {
        final batch = _batchById[line.stockInId];
        final vendor = batch != null ? (_vendorNames[batch.vendorId] ?? '') : '';
        final status = batch == null
            ? ''
            : (batch.batchStatus ??
                (batch.expiredQty > 0
                    ? 'EXPIRED'
                    : (batch.remainingQty <= 0 ? 'DEPLETED' : 'ACTIVE')));
        final safeName = '"${line.itemName.replaceAll('"', '""')}"';
        final safeVendor = '"${vendor.replaceAll('"', '""')}"';
        buf.writeln(
          '${g.requestId},"${g.dateLabel}","$issuedBy",${line.itemCode},$safeName,${line.stockInId},"${batch?.batchQrCode ?? ''}","${batch?.inDate ?? ''}","${batch?.expiryDate ?? ''}",$status,$safeVendor,"${batch?.invoiceNo ?? ''}",${line.quantityOut},${line.rate},${line.totalValue}',
        );
      }
    }
    await Clipboard.setData(ClipboardData(text: buf.toString()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Copied ${groups.length} Dispatch request group(s) to CSV.',
        ),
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

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 3),
      lastDate: DateTime(now.year + 1),
      initialDateRange: _dateRange,
    );
    if (picked != null && mounted) {
      setState(() => _dateRange = picked);
    }
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _requestIdController.clear();
      _empCodeController.clear();
      _dateRange = null;
    });
  }

  void _openTraceModal(_DispatchRequestGroup group) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) => _DispatchTraceSheet(
        group: group,
        batchById: _batchById,
        vendorNames: _vendorNames,
        requestService: _requestService,
      ),
    );
  }

  String _fmtDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildBody(),
      floatingActionButton: widget.authStore.canIssueStock
          ? Padding(
              padding: EdgeInsets.only(bottom: LiquidGlassBarInset.of(context)),
              child: FloatingActionButton.extended(
                onPressed: _openIssueForm,
                icon: const Icon(Icons.local_shipping_rounded),
                label: const Text('Issue Stock'),
              ),
            )
          : null,
    );
  }

  Widget _buildBody() {
    if (_isLoading && _records.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: List.generate(
            4,
            (_) => const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: StockFlowLoadingSkeleton(height: 110),
            ),
          ),
        ),
      );
    }
    if (_error != null && _records.isEmpty) {
      return EmptyStateView(
        icon: Icons.cloud_off_rounded,
        title: 'Could not load Dispatch Records',
        message: _error!,
        actionLabel: 'Retry',
        onAction: _loadInitial,
      );
    }
    if (_records.isEmpty) {
      return EmptyStateView(
        icon: Icons.local_shipping_outlined,
        title: 'No Dispatch records',
        message: 'Dispatched stock records will appear here.',
        actionLabel: 'Refresh',
        onAction: _loadInitial,
      );
    }

    final filtered = _filteredRecords;
    final groups = _groupByRequest(filtered);
    final totalUnits = filtered.fold<double>(0, (s, r) => s + r.quantityOut);
    final totalValue = filtered.fold<double>(0, (s, r) => s + r.totalValue);
    final uniqueBatches = filtered.map((r) => r.stockInId).toSet().length;
    final hasFilters = _searchController.text.isNotEmpty ||
        _requestIdController.text.isNotEmpty ||
        _empCodeController.text.isNotEmpty ||
        _dateRange != null;

    return RefreshIndicator(
      onRefresh: _loadInitial,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 96),
        children: [
          // Header + CSV Export
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dispatch Records',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF1E293B),
                          ),
                    ),
                    Text(
                      'Request-grouped FIFO dispatch ledger & batch trace',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: const Color(0xFF64748B),
                          ),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF5B6CF9),
                ),
                onPressed: groups.isEmpty ? null : () => _copyCsv(groups),
                icon: const Icon(Icons.download_outlined, size: 18),
                label: const Text('Export CSV'),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // 4 KPI Cards (2x2 Grid)
          GridView.count(
            crossAxisCount: 2,
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.55,
            children: [
              KpiCard(
                title: 'Requests Dispatched',
                value: '${groups.length}',
                subtitle: '${filtered.length} batch line(s)',
                icon: Icons.assignment_turned_in_outlined,
                accentColor: AppTheme.steelBlue,
              ),
              KpiCard(
                title: 'Total Units Issued',
                value: _fmtQty(totalUnits),
                subtitle: 'FIFO dispatched qty',
                icon: Icons.local_shipping_outlined,
                accentColor: AppTheme.steelSlate,
              ),
              KpiCard(
                title: 'Total Issued Value',
                value: '₹${totalValue.toStringAsFixed(0)}',
                subtitle: 'At batch FIFO rate',
                icon: Icons.currency_rupee_rounded,
                accentColor: AppTheme.industrialAmber,
              ),
              KpiCard(
                title: 'Source Batches Used',
                value: '$uniqueBatches',
                subtitle: 'Unique Stock IN batches',
                icon: Icons.qr_code_2_rounded,
                accentColor: AppTheme.industrialBronze,
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Scalable Filter Bar
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                      hintText: 'Search Item, Batch ID / QR, Invoice...',
                      isDense: true,
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _requestIdController,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'Request ID',
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _empCodeController,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'Emp Code',
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickDateRange,
                          icon: const Icon(Icons.date_range_rounded, size: 16),
                          label: Text(
                            _dateRange == null
                                ? 'Out Date Range'
                                : '${_fmtDate(_dateRange!.start)} → ${_fmtDate(_dateRange!.end)}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      if (hasFilters) ...[
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: _clearFilters,
                          child: const Text('Clear'),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),

          if (groups.isEmpty)
            EmptyStateView(
              icon: Icons.filter_alt_off_outlined,
              title: 'No matching dispatches',
              message: 'Try clearing or adjusting your filters.',
              actionLabel: 'Clear Filters',
              onAction: _clearFilters,
            )
          else
            ...groups.map((g) => _buildGroupCard(context, g)),

          if (!_isLast)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: _isLoadingMore
                    ? const CircularProgressIndicator()
                    : OutlinedButton(
                        onPressed: _loadMore,
                        child: const Text('Load More Dispatches'),
                      ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildGroupCard(BuildContext context, _DispatchRequestGroup g) {
    final theme = Theme.of(context);
    final issuedBy = g.outBySet.map((e) => 'EMP-$e').join(', ');

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.brandPrimary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'REQ-${g.requestId}',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppTheme.brandPrimary,
                      fontFeatures: AppTheme.tabularFigures,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${g.rawCount} entr${g.rawCount == 1 ? 'y' : 'ies'}',
                  style: theme.textTheme.labelSmall,
                ),
                const Spacer(),
                OutlinedButton.icon(
                  onPressed: () => _openTraceModal(g),
                  icon: const Icon(Icons.timeline_rounded, size: 16),
                  label: const Text('Trace'),
                  style: OutlinedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Out Date: ${g.dateLabel}  •  Issued By: $issuedBy',
              style: theme.textTheme.bodySmall?.copyWith(
                fontFeatures: AppTheme.tabularFigures,
              ),
            ),
            const Divider(height: 16),
            // 3-column aligned item + batch + qty grid
            ...g.lines.map(
              (line) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            line.itemName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            line.itemCode,
                            style: theme.textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        'Batch #${line.stockInId}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          fontFeatures: AppTheme.tabularFigures,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        'Qty ${_fmtQty(line.quantityOut)}',
                        textAlign: TextAlign.end,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontFeatures: AppTheme.tabularFigures,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Qty Out: ${_fmtQty(g.totalQty)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFeatures: AppTheme.tabularFigures,
                  ),
                ),
                Text(
                  '₹${g.totalValue.toStringAsFixed(2)}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppTheme.brandPrimary,
                    fontFeatures: AppTheme.tabularFigures,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _fmtQty(double q) =>
      q == q.roundToDouble() ? q.toInt().toString() : q.toStringAsFixed(2);
}

/// 3-section Stock Transaction Details (Trace) modal:
/// 1. Stock Issued Details
/// 2. Dispatched Items & Stock IN Batch Details
/// 3. Request {id} & Approval History (WorkflowTracker)
class _DispatchTraceSheet extends StatefulWidget {
  const _DispatchTraceSheet({
    required this.group,
    required this.batchById,
    required this.vendorNames,
    required this.requestService,
  });

  final _DispatchRequestGroup group;
  final Map<int, StockInRecord> batchById;
  final Map<int, String> vendorNames;
  final RequestService requestService;

  @override
  State<_DispatchTraceSheet> createState() => _DispatchTraceSheetState();
}

class _DispatchTraceSheetState extends State<_DispatchTraceSheet> {
  RequestDetail? _requestDetail;
  bool _loadingReq = true;
  String? _reqError;

  @override
  void initState() {
    super.initState();
    _loadRequestDetail();
  }

  Future<void> _loadRequestDetail() async {
    try {
      final detail =
          await widget.requestService.getRequestById(widget.group.requestId);
      if (!mounted) return;
      setState(() {
        _requestDetail = detail;
        _loadingReq = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _reqError = e.toString();
        _loadingReq = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.group;
    final theme = Theme.of(context);
    final issuedBy = g.outBySet.map((e) => 'EMP-$e').join(', ');

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (ctx, scrollController) => ListView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          Text(
            'Stock Transaction Details · REQ-${g.requestId}',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),

          // Section 1: Stock Issued Details
          _sectionTitle(theme, '1. Stock Issued Details'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  _kvRow('Request ID', 'REQ-${g.requestId}'),
                  _kvRow('Out Date', g.dateLabel),
                  _kvRow('Issued By', issuedBy),
                  _kvRow('Items Dispatched', '${g.lines.length}'),
                  _kvRow('Total Quantity Out', _fmtQty(g.totalQty)),
                  _kvRow(
                    'Total Value',
                    '₹${g.totalValue.toStringAsFixed(2)}',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Section 2: Dispatched Items & Stock IN Batch Details
          _sectionTitle(theme, '2. Dispatched Items & Stock IN Batch Details'),
          ...g.lines.map((line) {
            final batch = widget.batchById[line.stockInId];
            final vendor =
                batch != null ? (widget.vendorNames[batch.vendorId] ?? 'Vendor #${batch.vendorId}') : '—';
            final status = batch == null
                ? 'UNKNOWN'
                : (batch.batchStatus ??
                    (batch.expiredQty > 0
                        ? 'EXPIRED'
                        : (batch.remainingQty <= 0 ? 'DEPLETED' : 'ACTIVE')));
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${line.itemName} (${line.itemCode})',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        StatusBadge(status: status),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _kvRow('Source Batch', '#${line.stockInId}'),
                    _kvRow('Batch QR', batch?.batchQrCode ?? '—'),
                    _kvRow('Received Date', batch?.inDate ?? '—'),
                    _kvRow('Expiry Date', batch?.expiryDate ?? 'No expiry'),
                    _kvRow('Vendor', vendor),
                    _kvRow('Invoice No', batch?.invoiceNo ?? '—'),
                    _kvRow(
                      'Received By',
                      batch != null ? 'EMP-${batch.receivedBy}' : '—',
                    ),
                    _kvRow(
                      'Batch Qty Received',
                      batch != null ? _fmtQty(batch.quantityIn) : '—',
                    ),
                    _kvRow(
                      'Batch Qty Remaining',
                      batch != null ? _fmtQty(batch.remainingQty) : '—',
                    ),
                    if (batch != null && batch.expiredQty > 0)
                      _kvRow('Batch Qty Expired', _fmtQty(batch.expiredQty)),
                    _kvRow(
                      'Dispatched from Batch',
                      '${_fmtQty(line.quantityOut)} @ ₹${line.rate.toStringAsFixed(2)}',
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 14),

          // Section 3: Request & Approval History
          _sectionTitle(theme, '3. Request #${g.requestId} & Approval History'),
          if (_loadingReq)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_reqError != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text('Could not load request history: $_reqError'),
              ),
            )
          else if (_requestDetail != null) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    _kvRow(
                      'Department',
                      _requestDetail!.departmentName ??
                          'Dept #${_requestDetail!.departmentId}',
                    ),
                    _kvRow(
                      'Requested By',
                      'EMP-${_requestDetail!.requestedBy}',
                    ),
                    _kvRow('Request Date', _requestDetail!.requestDate),
                    _kvRow('Purpose', _requestDetail!.purpose ?? '—'),
                    _kvRow('Status', _requestDetail!.status),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: WorkflowTracker(
                  currentStatus: _requestDetail!.status,
                  history: _requestDetail!.history,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _sectionTitle(ThemeData theme, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w800,
          color: AppTheme.brandPrimary,
        ),
      ),
    );
  }

  Widget _kvRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 145,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                fontFeatures: AppTheme.tabularFigures,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _fmtQty(double q) =>
      q == q.roundToDouble() ? q.toInt().toString() : q.toStringAsFixed(2);
}
