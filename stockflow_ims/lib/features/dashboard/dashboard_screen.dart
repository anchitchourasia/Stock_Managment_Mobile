import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/auth/auth_store.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/empty_state_view.dart';
import '../../shared/widgets/status_badge.dart';
import '../../shared/widgets/stockflow_3d_cube.dart';
import '../../shared/widgets/stockflow_spline_chart.dart';
import '../inventory_ops/data/inventory_service.dart';
import 'data/dashboard_service.dart';
import 'models/dashboard_models.dart';
import 'widgets/category_donut_chart.dart';
import 'widgets/clay_card.dart';

/// Role-scoped Dashboard overview: KPIs, Category Breakdown, Low Stock, and Recent Activity.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.authStore,
    required this.onNavigateModule,
  });

  final AuthStore authStore;
  final void Function(String moduleKey) onNavigateModule;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const String _expiryReconcileTsKey = 'ims_last_expiry_reconcile_ts';
  static const Duration _expiryReconcileInterval = Duration(minutes: 15);

  late final DashboardService _service;
  late final InventoryOpsService _inventoryService;

  DashboardBundle? _bundle;
  bool _isLoading = true;
  String? _error;
  Timer? _refreshTimer;
  Timer? _reconcileTimer;

  bool get _canAutoReconcileExpired => widget.authStore.hasAnyRole(
        const ['ADMIN', 'STOREKEEPER', 'AUDITOR'],
      );

  @override
  void initState() {
    super.initState();
    _service = DashboardService(widget.authStore.apiClient);
    _inventoryService = InventoryOpsService(widget.authStore.apiClient);
    _maybeAutoReconcileExpired();
    _loadData();
    _refreshTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => _loadData(silent: true),
    );
    _reconcileTimer = Timer.periodic(
      _expiryReconcileInterval,
      (_) => _maybeAutoReconcileExpired(),
    );
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _reconcileTimer?.cancel();
    super.dispose();
  }

  Future<void> _maybeAutoReconcileExpired() async {
    if (!_canAutoReconcileExpired) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final lastMs = prefs.getInt(_expiryReconcileTsKey) ?? 0;
      if (nowMs - lastMs < _expiryReconcileInterval.inMilliseconds) return;
      await prefs.setInt(_expiryReconcileTsKey, nowMs);
      await _inventoryService.reconcileExpired();
    } catch (_) {
      // Silent background reconciliation: ignore transient failures
    }
  }

  Future<void> _loadData({bool silent = false}) async {
    if (!silent && _bundle == null) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final bundle = await _service.loadBundle(
        deptScopedOnly: widget.authStore.isDeptScopedOnly,
      );
      if (!mounted) return;
      setState(() {
        _bundle = bundle;
        _error = null;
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

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _bundle == null) {
      return const Center(
        child: CircularProgressIndicator(color: ClayPalette.indigo),
      );
    }
    if (_error != null && _bundle == null) {
      return EmptyStateView(
        icon: Icons.cloud_off_rounded,
        title: 'Could not load dashboard',
        message: _error!,
        actionLabel: 'Retry',
        onAction: _loadData,
      );
    }
    final bundle = _bundle!;
    return RefreshIndicator(
      color: ClayPalette.indigo,
      backgroundColor: ClayPalette.surfaceBright,
      onRefresh: _loadData,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 108),
        children: [
          if (_error != null) _buildInlineError(context, _error!),
          _buildWelcomeBanner(context),
          const SizedBox(height: 18),
          _buildKpiGrid(context, bundle),
          const SizedBox(height: 20),
          _buildQuickActions(context),
          const SizedBox(height: 20),
          _buildCategorySection(context, bundle),
          const SizedBox(height: 18),
          if (bundle.analytics.monthlyUsage.isNotEmpty) ...[
            StockFlowSplineChart(
              title: 'Monthly Consumption Trend',
              subtitle: 'Issued stock value across recent months',
              badgeText: '${bundle.analytics.monthlyUsage.length} mo',
              points: bundle.analytics.monthlyUsage
                  .map(
                    (m) => SplinePoint(
                      label: m.month,
                      value: m.outValue,
                      formattedValue: '₹${m.outValue.toStringAsFixed(0)}',
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 18),
          ],
          if (!widget.authStore.isDeptScopedOnly &&
              bundle.summary.lowStockItems.isNotEmpty) ...[
            _buildLowStockSection(context, bundle.summary.lowStockItems),
            const SizedBox(height: 18),
          ],
          if (bundle.summary.topUsedItems.isNotEmpty) ...[
            _buildTopUsedSection(context, bundle.summary.topUsedItems),
            const SizedBox(height: 18),
          ],
          if (!widget.authStore.isDeptScopedOnly &&
              bundle.ledger.content.isNotEmpty) ...[
            _buildLedgerSummarySection(context, bundle.ledger.content),
            const SizedBox(height: 18),
          ],
          if (!widget.authStore.isDeptScopedOnly &&
              bundle.expiring.isNotEmpty) ...[
            _buildExpiringSection(context, bundle.expiring),
            const SizedBox(height: 18),
          ],
          _buildRecentActivitySection(context, bundle.summary.recentActivity),
        ],
      ),
    );
  }

  Widget _buildInlineError(BuildContext context, String message) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        message,
        style: TextStyle(color: scheme.onErrorContainer, fontSize: 13),
      ),
    );
  }

  Widget _buildWelcomeBanner(BuildContext context) {
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: widget.authStore,
      builder: (context, _) {
        final session = widget.authStore.session;
        final avatar = widget.authStore.avatarAsset;
        final name = session?.empName?.isNotEmpty == true
            ? session!.empName!
            : 'Employee #${session?.empCode ?? ''}';

        return ClayCard(
          onTap: () => widget.onNavigateModule('profile'),
          borderRadius: 28,
          padding: const EdgeInsets.all(18),
          depth: 1.1,
          gradientColors: const [
            Color(0xFF7C8CFF),
            Color(0xFF5B6CF9),
            Color(0xFF4452D6),
          ],
          child: Row(
            children: [
              if (avatar != null)
                Container(
                  width: 58,
                  height: 58,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.25),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.7),
                      width: 1.6,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.16),
                        offset: const Offset(3, 5),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      avatar,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) =>
                          const StockFlow3dCube(size: 50, animate: true),
                    ),
                  ),
                )
              else
                const StockFlow3dCube(size: 54, animate: true),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hello, $name',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.authStore.isDeptScopedOnly
                          ? '${session?.deptName ?? 'Department'} Overview'
                          : 'Warehouse & Inventory Overview',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.88),
                      ),
                    ),
                    if (session?.roles.isNotEmpty == true) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.24),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.50),
                            width: 1.0,
                          ),
                        ),
                        child: Text(
                          session!.roles.first,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.20),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.42),
                  ),
                ),
                child: const Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildKpiGrid(BuildContext context, DashboardBundle bundle) {
    final summary = bundle.summary;
    final analytics = bundle.analytics;
    final deptScoped = widget.authStore.isDeptScopedOnly;
    final requesterOnly = widget.authStore.isRequesterOnly;

    final cards = <Widget>[];

    if (deptScoped) {
      final deptVal = analytics.departmentConsumption.fold<double>(
        0,
        (sum, d) => sum + d.value,
      );
      final deptQty = analytics.departmentConsumption.fold<double>(
        0,
        (sum, d) => sum + d.quantity,
      );
      cards.addAll([
        _ClayKpiCard(
          title: 'Dept Consumption',
          value: _formatInr(deptVal),
          subtitle: widget.authStore.session?.deptName ?? 'Department',
          icon: Icons.account_balance_wallet_outlined,
          accentColor: ClayPalette.indigo,
        ),
        _ClayKpiCard(
          title: 'Dept Units Issued',
          value: _formatQty(deptQty),
          subtitle: '${summary.topUsedItems.length} active items',
          icon: Icons.inventory_2_outlined,
          accentColor: ClayPalette.emerald,
        ),
        _ClayKpiCard(
          title: 'Categories Used',
          value: '${analytics.categoryConsumption.length}',
          subtitle: 'Department',
          icon: Icons.category_outlined,
          accentColor: ClayPalette.violet,
        ),
      ]);
      if (!requesterOnly) {
        cards.add(
          _ClayKpiCard(
            title: 'Pending Approvals',
            value: '${summary.pendingApprovalsCount}',
            subtitle: 'Requests awaiting action',
            icon: Icons.pending_actions_rounded,
            accentColor: ClayPalette.amber,
            onTap: () => widget.onNavigateModule('requests'),
          ),
        );
      }
    } else {
      cards.addAll([
        _ClayKpiCard(
          title: 'Inventory Value',
          value: _formatInr(summary.totalInventoryValue),
          subtitle: 'Current stock valuation',
          icon: Icons.currency_rupee_rounded,
          accentColor: ClayPalette.indigo,
          onTap: () => widget.onNavigateModule('inventory'),
        ),
        _ClayKpiCard(
          title: 'Total Stock Items',
          value: '${summary.totalStockItems}',
          subtitle: 'Catalog SKUs',
          icon: Icons.inventory_2_outlined,
          accentColor: ClayPalette.emerald,
          onTap: () => widget.onNavigateModule('inventory'),
        ),
        _ClayKpiCard(
          title: 'Low Stock Alerts',
          value: '${summary.lowStockCount}',
          subtitle: 'At or below min level',
          icon: Icons.warning_amber_rounded,
          accentColor: summary.lowStockCount > 0
              ? ClayPalette.coral
              : ClayPalette.emerald,
          onTap: () => widget.onNavigateModule('inventory'),
        ),
        _ClayKpiCard(
          title: 'Pending Approvals',
          value: '${summary.pendingApprovalsCount}',
          subtitle: 'Material requests',
          icon: Icons.pending_actions_rounded,
          accentColor: ClayPalette.amber,
          onTap: () => widget.onNavigateModule('requests'),
        ),
      ]);
    }

    return GridView.count(
      crossAxisCount: 2,
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 14,
      crossAxisSpacing: 14,
      childAspectRatio: 1.12,
      children: cards,
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final auth = widget.authStore;
    final theme = Theme.of(context);
    final actions = <Widget>[
      if (auth.canReceiveStock)
        _QuickActionTile(
          icon: Icons.move_to_inbox_rounded,
          label: 'Stock IN',
          color: ClayPalette.indigo,
          onTap: () => widget.onNavigateModule('stock-in'),
        ),
      if (auth.canIssueStock)
        _QuickActionTile(
          icon: Icons.local_shipping_rounded,
          label: 'Dispatch',
          color: ClayPalette.emerald,
          onTap: () => widget.onNavigateModule('stock-out'),
        ),
      _QuickActionTile(
        icon: Icons.assignment_add,
        label: 'Request',
        color: ClayPalette.sky,
        onTap: () => widget.onNavigateModule('requests'),
      ),
      _QuickActionTile(
        icon: Icons.assignment_return_rounded,
        label: 'Returns',
        color: ClayPalette.amber,
        onTap: () => widget.onNavigateModule('returns'),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Text(
            'Quick Actions',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: ClayPalette.inkPrimary,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: actions
              .map(
                (a) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: a,
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _buildCategorySection(BuildContext context, DashboardBundle bundle) {
    final deptScoped = widget.authStore.isDeptScopedOnly;

    final items = deptScoped
        ? _fromAnalytics(bundle.analytics.categoryConsumption)
        : bundle.summary.categoryValuation
            .map((c) => (name: c.name, percent: c.percent, value: c.value))
            .toList();

    final centerVal = deptScoped
        ? _formatInr(
            bundle.analytics.departmentConsumption
                .fold<double>(0, (s, d) => s + d.value),
          )
        : _formatInr(bundle.summary.totalInventoryValue);

    return ClayCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PanelHeader(
            title: deptScoped
                ? 'Department Spend by Category'
                : 'Inventory Value by Category',
            dotColor: ClayPalette.indigo,
            count: items.length,
          ),
          const SizedBox(height: 16),
          CategoryDonutChart(
            clayStyle: true,
            slices: items
                .take(8)
                .map(
                  (e) => DonutSliceData(
                    name: e.name,
                    value: e.value,
                    percent: e.percent,
                  ),
                )
                .toList(),
            centerValue: centerVal,
            centerLabel: 'Total Value',
          ),
        ],
      ),
    );
  }

  List<({String name, double percent, double value})> _fromAnalytics(
    List<CategoryConsumption> list,
  ) {
    final useValue = list.any((c) => c.value > 0);
    final total = list.fold<double>(
      0,
      (sum, c) => sum + (useValue ? c.value : c.quantity),
    );
    return list.map((c) {
      final weight = useValue ? c.value : c.quantity;
      final pct = total > 0 ? (weight / total) * 100 : 0.0;
      return (name: c.name, percent: pct, value: c.value);
    }).toList();
  }

  Widget _buildLowStockSection(BuildContext context, List<LowStockItem> items) {
    final theme = Theme.of(context);

    return ClayCard(
      padding: const EdgeInsets.all(18),
      accentColor: ClayPalette.coral,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PanelHeader(
            title: 'Low Stock Items',
            dotColor: ClayPalette.coral,
            count: items.length,
            alertCount: true,
            actionLabel:
                widget.authStore.canViewInventory ? 'View All →' : null,
            onAction: widget.authStore.canViewInventory
                ? () => widget.onNavigateModule('inventory')
                : null,
          ),
          const SizedBox(height: 12),
          ...items.take(5).map(
                (item) => ClayRowTile(
                  accentColor: ClayPalette.coral,
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.itemName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: ClayPalette.inkPrimary,
                              ),
                            ),
                            Text(
                              item.itemCode,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: ClayPalette.inkSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      ClayPill(
                        label:
                            '${_formatQty(item.quantity)} / ${_formatQty(item.minStockLevel)}',
                        color: ClayPalette.coral,
                        softBg: ClayPalette.coralSoft,
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }

  Widget _buildTopUsedSection(BuildContext context, List<TopUsedItem> items) {
    final theme = Theme.of(context);

    return ClayCard(
      padding: const EdgeInsets.all(18),
      accentColor: ClayPalette.indigo,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PanelHeader(
            title: 'Top Used Items',
            dotColor: ClayPalette.indigo,
            count: items.length,
            actionLabel:
                widget.authStore.canViewInventory ? 'View All →' : null,
            onAction: widget.authStore.canViewInventory
                ? () => widget.onNavigateModule('inventory')
                : null,
          ),
          const SizedBox(height: 12),
          ...items.take(5).map(
                (item) => ClayRowTile(
                  accentColor: ClayPalette.indigo,
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.itemName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: ClayPalette.inkPrimary,
                              ),
                            ),
                            Text(
                              item.itemCode,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: ClayPalette.inkSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      ClayPill(
                        label: '${_formatQty(item.quantity)} units',
                        color: ClayPalette.indigo,
                        softBg: ClayPalette.indigoSoft,
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }

  Widget _buildExpiringSection(
    BuildContext context,
    List<ExpiringBatch> batches,
  ) {
    final theme = Theme.of(context);

    return ClayCard(
      padding: const EdgeInsets.all(18),
      accentColor: ClayPalette.amber,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PanelHeader(
            title: 'Expiry Tracking · Next 30 Days',
            dotColor: ClayPalette.amber,
            count: batches.length,
          ),
          const SizedBox(height: 12),
          ...batches.take(5).map(
                (b) => ClayRowTile(
                  accentColor: ClayPalette.amber,
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              b.itemName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: ClayPalette.inkPrimary,
                              ),
                            ),
                            Text(
                              '${b.itemCode} • Exp: ${b.expiryDate}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: ClayPalette.inkSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      ClayPill(
                        label: '${_formatQty(b.remainingQty)} left',
                        color: const Color(0xFFB45309),
                        softBg: ClayPalette.amberSoft,
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }

  Widget _buildRecentActivitySection(
    BuildContext context,
    List<AuditLogItem> logs,
  ) {
    final theme = Theme.of(context);

    return ClayCard(
      padding: const EdgeInsets.all(18),
      accentColor: ClayPalette.sky,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PanelHeader(
            title: 'Recent Activity',
            dotColor: ClayPalette.sky,
            count: logs.length,
            actionLabel: widget.authStore.canReceiveStock
                ? 'View All →'
                : (widget.authStore.canViewAuditLogs ? 'Audit Logs →' : null),
            onAction: widget.authStore.canReceiveStock
                ? () => widget.onNavigateModule('stock-in')
                : (widget.authStore.canViewAuditLogs
                    ? () => widget.onNavigateModule('audit-logs')
                    : null),
          ),
          const SizedBox(height: 12),
          if (logs.isEmpty)
            Text(
              'No recent activity recorded.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: ClayPalette.inkSecondary,
              ),
            )
          else
            ...logs.take(6).map(
                  (log) => ClayRowTile(
                    child: Row(
                      children: [
                        StatusBadge(status: log.actionType),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                log.tableName.replaceAll('INV_', ''),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: ClayPalette.inkPrimary,
                                ),
                              ),
                              Text(
                                'By ${log.userId ?? '-'} • ${log.actionDate}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: ClayPalette.inkSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildLedgerSummarySection(
    BuildContext context,
    List<StockLedgerRow> rows,
  ) {
    final theme = Theme.of(context);

    return ClayCard(
      padding: const EdgeInsets.all(18),
      accentColor: ClayPalette.emerald,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PanelHeader(
            title: 'Current Stock Ledger',
            dotColor: ClayPalette.emerald,
            count: rows.length,
            actionLabel: 'View All →',
            onAction: () => widget.onNavigateModule('reports'),
          ),
          const SizedBox(height: 12),
          ...rows.take(5).map(
                (r) => ClayRowTile(
                  accentColor: ClayPalette.emerald,
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              r.itemName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: ClayPalette.inkPrimary,
                              ),
                            ),
                            Text(
                              '${r.itemCode} • Closing: ${_formatQty(r.closingStock)}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: ClayPalette.inkSecondary,
                                fontFeatures: AppTheme.tabularFigures,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      StatusBadge(status: r.status),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }

  String _formatInr(double value) {
    if (value >= 10000000) {
      return '₹ ${(value / 10000000).toStringAsFixed(2)}Cr';
    }
    if (value >= 100000) {
      return '₹ ${(value / 100000).toStringAsFixed(2)}L';
    }
    return '₹ ${value.toStringAsFixed(value == value.roundToDouble() ? 0 : 2)}';
  }

  String _formatQty(double qty) {
    return qty == qty.roundToDouble()
        ? qty.toInt().toString()
        : qty.toStringAsFixed(2);
  }
}

class _ClayKpiCard extends StatelessWidget {
  const _ClayKpiCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    this.onTap,
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canTap = onTap != null;

    return ClayCard(
      onTap: onTap,
      accentColor: accentColor,
      borderRadius: 24,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              ClayIconBubble(
                icon: icon,
                color: accentColor,
                size: 38,
                iconSize: 19,
              ),
              const Spacer(),
              if (canTap)
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ClayPalette.surfaceTint,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                  child: const Icon(
                    Icons.chevron_right_rounded,
                    size: 16,
                    color: ClayPalette.inkSecondary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                maxLines: 1,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: ClayPalette.inkPrimary,
                  fontFeatures: AppTheme.tabularNumberStyle.fontFeatures,
                ),
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: ClayPalette.inkPrimary,
            ),
          ),
          Row(
            children: [
              Container(
                width: 14,
                height: 4,
                margin: const EdgeInsets.only(right: 6),
                decoration: BoxDecoration(
                  color: accentColor,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: [
                    BoxShadow(
                      color: accentColor.withValues(alpha: 0.35),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: ClayPalette.inkSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PanelHeader extends StatelessWidget {
  const _PanelHeader({
    required this.title,
    required this.dotColor,
    required this.count,
    this.alertCount = false,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final Color dotColor;
  final int count;
  final bool alertCount;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pillColor = alertCount ? ClayPalette.coral : dotColor;

    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: dotColor,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: dotColor.withValues(alpha: 0.45),
                blurRadius: 5,
                offset: const Offset(1, 2),
              ),
            ],
          ),
        ),
        const SizedBox(width: 9),
        Flexible(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: ClayPalette.inkPrimary,
            ),
          ),
        ),
        if (count > 0) ...[
          const SizedBox(width: 8),
          ClayPill(
            label: '$count',
            color: pillColor,
          ),
        ],
        const Spacer(),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: ClayPalette.indigo,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              actionLabel!,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
            ),
          ),
      ],
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ClayCard(
      onTap: onTap,
      accentColor: color,
      borderRadius: 22,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClayIconBubble(
            icon: icon,
            color: color,
            size: 44,
            iconSize: 21,
            isCircle: true,
          ),
          const SizedBox(height: 9),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: ClayPalette.inkPrimary,
                ),
          ),
        ],
      ),
    );
  }
}


