import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/auth/auth_store.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/count_badge.dart';
import '../../shared/widgets/empty_state_view.dart';
import '../../shared/widgets/kpi_card.dart';
import '../../shared/widgets/status_badge.dart';
import '../../shared/widgets/stockflow_3d_cube.dart';
import '../../shared/widgets/stockflow_spline_chart.dart';
import '../inventory_ops/data/inventory_service.dart';
import 'data/dashboard_service.dart';
import 'models/dashboard_models.dart';
import 'widgets/category_donut_chart.dart';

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
      return const Center(child: CircularProgressIndicator());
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
      onRefresh: _loadData,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          if (_error != null) _buildInlineError(context, _error!),
          _buildWelcomeBanner(context),
          const SizedBox(height: 14),
          _buildKpiGrid(context, bundle),
          const SizedBox(height: 16),
          _buildQuickActions(context),
          const SizedBox(height: 16),
          _buildCategorySection(context, bundle),
          const SizedBox(height: 16),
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
            const SizedBox(height: 16),
          ],
          if (!widget.authStore.isDeptScopedOnly &&
              bundle.summary.lowStockItems.isNotEmpty) ...[
            _buildLowStockSection(context, bundle.summary.lowStockItems),
            const SizedBox(height: 16),
          ],
          if (bundle.summary.topUsedItems.isNotEmpty) ...[
            _buildTopUsedSection(context, bundle.summary.topUsedItems),
            const SizedBox(height: 16),
          ],
          if (!widget.authStore.isDeptScopedOnly &&
              bundle.ledger.content.isNotEmpty) ...[
            _buildLedgerSummarySection(context, bundle.ledger.content),
            const SizedBox(height: 16),
          ],
          if (!widget.authStore.isDeptScopedOnly &&
              bundle.expiring.isNotEmpty) ...[
            _buildExpiringSection(context, bundle.expiring),
            const SizedBox(height: 16),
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

        return Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: () => widget.onNavigateModule('profile'),
            child: Ink(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppTheme.spotlightBg,
                    AppTheme.spotlightBgDeep,
                  ],
                ),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: AppTheme.brandPrimary.withValues(alpha: 0.38),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.spotlightBg.withValues(alpha: 0.26),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                children: [
                  if (avatar != null)
                    Container(
                      width: 54,
                      height: 54,
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppTheme.brandPrimary,
                          width: 2,
                        ),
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
                    const StockFlow3dCube(size: 52, animate: true),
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
                            color: AppTheme.brandPrimary,
                          ),
                        ),
                        if (session?.roles.isNotEmpty == true) ...[
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              session!.roles.first,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: AppTheme.brandPrimary.withValues(alpha: 0.85),
                  ),
                ],
              ),
            ),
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
        KpiCard(
          title: 'Dept Consumption',
          value: _formatInr(deptVal),
          subtitle: widget.authStore.session?.deptName ?? 'Department',
          icon: Icons.account_balance_wallet_outlined,
          accentColor: AppTheme.brandPrimary,
        ),
        KpiCard(
          title: 'Dept Units Issued',
          value: _formatQty(deptQty),
          subtitle: '${summary.topUsedItems.length} active items',
          icon: Icons.inventory_2_outlined,
          accentColor: AppTheme.successGreen,
        ),
        KpiCard(
          title: 'Categories Used',
          value: '${analytics.categoryConsumption.length}',
          subtitle: 'Department',
          icon: Icons.category_outlined,
          accentColor: const Color(0xFF6366F1),
        ),
      ]);
      if (!requesterOnly) {
        cards.add(
          KpiCard(
            title: 'Pending Approvals',
            value: '${summary.pendingApprovalsCount}',
            subtitle: 'Requests awaiting action',
            icon: Icons.pending_actions_rounded,
            accentColor: AppTheme.warningAmber,
            onTap: () => widget.onNavigateModule('requests'),
          ),
        );
      }
    } else {
      cards.addAll([
        KpiCard(
          title: 'Inventory Value',
          value: _formatInr(summary.totalInventoryValue),
          subtitle: 'Current stock valuation',
          icon: Icons.currency_rupee_rounded,
          accentColor: AppTheme.brandPrimary,
          onTap: () => widget.onNavigateModule('inventory'),
        ),
        KpiCard(
          title: 'Total Stock Items',
          value: '${summary.totalStockItems}',
          subtitle: 'Catalog SKUs',
          icon: Icons.inventory_2_outlined,
          accentColor: AppTheme.successGreen,
          onTap: () => widget.onNavigateModule('inventory'),
        ),
        KpiCard(
          title: 'Low Stock Alerts',
          value: '${summary.lowStockCount}',
          subtitle: 'At or below min level',
          icon: Icons.warning_amber_rounded,
          accentColor: summary.lowStockCount > 0
              ? AppTheme.dangerRed
              : AppTheme.successGreen,
          onTap: () => widget.onNavigateModule('inventory'),
        ),
        KpiCard(
          title: 'Pending Approvals',
          value: '${summary.pendingApprovalsCount}',
          subtitle: 'Material requests',
          icon: Icons.pending_actions_rounded,
          accentColor: AppTheme.warningAmber,
          onTap: () => widget.onNavigateModule('requests'),
        ),
      ]);
    }

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.18,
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
          color: AppTheme.brandPrimary,
          onTap: () => widget.onNavigateModule('stock-in'),
        ),
      if (auth.canIssueStock)
        _QuickActionTile(
          icon: Icons.local_shipping_rounded,
          label: 'Dispatch',
          color: AppTheme.successGreen,
          onTap: () => widget.onNavigateModule('stock-out'),
        ),
      _QuickActionTile(
        icon: Icons.assignment_add,
        label: 'Request',
        color: AppTheme.brandAccent,
        onTap: () => widget.onNavigateModule('requests'),
      ),
      _QuickActionTile(
        icon: Icons.assignment_return_rounded,
        label: 'Returns',
        color: AppTheme.warningAmber,
        onTap: () => widget.onNavigateModule('returns'),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: actions
              .map(
                (a) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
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

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PanelHeader(
              title: deptScoped
                  ? 'Department Spend by Category'
                  : 'Inventory Value by Category',
              dotColor: AppTheme.brandPrimary,
              count: items.length,
            ),
            const SizedBox(height: 14),
            CategoryDonutChart(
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
    final scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PanelHeader(
              title: 'Low Stock Items',
              dotColor: AppTheme.dangerRed,
              count: items.length,
              alertCount: true,
              actionLabel:
                  widget.authStore.canViewInventory ? 'View All →' : null,
              onAction: widget.authStore.canViewInventory
                  ? () => widget.onNavigateModule('inventory')
                  : null,
            ),
            const SizedBox(height: 10),
            ...items.take(5).map(
                  (item) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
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
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                item.itemCode,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${_formatQty(item.quantity)} / ${_formatQty(item.minStockLevel)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppTheme.dangerRed,
                            fontWeight: FontWeight.w700,
                            fontFeatures:
                                AppTheme.tabularNumberStyle.fontFeatures,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopUsedSection(BuildContext context, List<TopUsedItem> items) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PanelHeader(
              title: 'Top Used Items',
              dotColor: AppTheme.brandPrimary,
              count: items.length,
              actionLabel:
                  widget.authStore.canViewInventory ? 'View All →' : null,
              onAction: widget.authStore.canViewInventory
                  ? () => widget.onNavigateModule('inventory')
                  : null,
            ),
            const SizedBox(height: 10),
            ...items.take(5).map(
                  (item) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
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
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                item.itemCode,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${_formatQty(item.quantity)} units',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontFeatures:
                                AppTheme.tabularNumberStyle.fontFeatures,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpiringSection(
    BuildContext context,
    List<ExpiringBatch> batches,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PanelHeader(
              title: 'Expiry Tracking · Next 30 Days',
              dotColor: AppTheme.warningAmber,
              count: batches.length,
            ),
            const SizedBox(height: 10),
            ...batches.take(5).map(
                  (b) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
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
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '${b.itemCode} • Exp: ${b.expiryDate}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${_formatQty(b.remainingQty)} left',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppTheme.warningAmber,
                            fontWeight: FontWeight.w700,
                            fontFeatures:
                                AppTheme.tabularNumberStyle.fontFeatures,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivitySection(
    BuildContext context,
    List<AuditLogItem> logs,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PanelHeader(
              title: 'Recent Activity',
              dotColor: AppTheme.brandAccent,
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
            const SizedBox(height: 10),
            if (logs.isEmpty)
              Text(
                'No recent activity recorded.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              )
            else
              ...logs.take(6).map(
                    (log) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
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
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  'By ${log.userId ?? '-'} • ${log.actionDate}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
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
      ),
    );
  }

  Widget _buildLedgerSummarySection(
    BuildContext context,
    List<StockLedgerRow> rows,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PanelHeader(
              title: 'Current Stock Ledger',
              dotColor: AppTheme.successGreen,
              count: rows.length,
              actionLabel: 'View All →',
              onAction: () => widget.onNavigateModule('reports'),
            ),
            const SizedBox(height: 10),
            ...rows.take(5).map(
                  (r) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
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
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '${r.itemCode} • Closing: ${_formatQty(r.closingStock)}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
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
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: dotColor,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        if (count > 0) ...[
          const SizedBox(width: 8),
          CountBadge(count: count, alert: alertCount),
        ],
        const Spacer(),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              actionLabel!,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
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
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                  border: Border.all(color: color.withValues(alpha: 0.25)),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
