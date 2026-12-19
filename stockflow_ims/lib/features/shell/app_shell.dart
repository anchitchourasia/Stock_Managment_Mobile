import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/auth/auth_store.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/confirm_action_sheet.dart';
import '../../shared/widgets/count_badge.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/liquid_glass_bar.dart';
import '../../shared/widgets/stockflow_3d_cube.dart';
import '../audit_logs/audit_logs_screen.dart';
import '../catalog/catalog_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../home/home_hub_screen.dart';
import '../inventory_ops/stock_in_screen.dart';
import '../inventory_ops/stock_out_screen.dart';
import '../profile/profile_screen.dart';
import '../reports/reports_screen.dart';
import '../requests/requests_screen.dart';
import '../returns/returns_screen.dart';
import '../settings/settings_screen.dart';
import 'data/shell_notification_service.dart';

class _ModuleDestination {
  const _ModuleDestination({
    required this.key,
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.selectedIcon,
    required this.inBottomNav,
  });

  final String key;
  final String label;
  final String subtitle;
  final IconData icon;
  final IconData selectedIcon;
  final bool inBottomNav;
}

/// Web-replicated application shell: Branded Topbar, Quick Jump Search,
/// Workflow Notification Bell, Dark Slate-Navy Drawer & Bottom NavigationBar.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.authStore,
    required this.themeStore,
  });

  final AuthStore authStore;
  final ThemeStore themeStore;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String _activeKey = 'home';
  late final ShellNotificationService _notificationService;
  List<ShellNotificationItem> _notifications = const [];
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    _notificationService = ShellNotificationService(widget.authStore);
    _refreshNotifications();
    _pollTimer = Timer.periodic(
      const Duration(seconds: 20),
      (_) => _refreshNotifications(),
    );
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _refreshNotifications() async {
    final items = await _notificationService.fetchNotifications();
    if (!mounted) return;
    setState(() => _notifications = items);
  }

  List<_ModuleDestination> _buildDestinations() {
    final auth = widget.authStore;
    return [
      const _ModuleDestination(
        key: 'home',
        label: 'Home',
        subtitle: 'All modules & quick access',
        icon: Icons.home_outlined,
        selectedIcon: Icons.home_rounded,
        inBottomNav: true,
      ),
      const _ModuleDestination(
        key: 'dashboard',
        label: 'Dashboard',
        subtitle: 'KPIs, valuation & alerts',
        icon: Icons.dashboard_outlined,
        selectedIcon: Icons.dashboard_rounded,
        inBottomNav: true,
      ),
      const _ModuleDestination(
        key: 'requests',
        label: 'Requests',
        subtitle: 'Material Requests & 2-stage approvals',
        icon: Icons.assignment_outlined,
        selectedIcon: Icons.assignment_rounded,
        inBottomNav: true,
      ),
      if (auth.canViewInventory)
        const _ModuleDestination(
          key: 'inventory',
          label: 'Inventory',
          subtitle: 'Item Master, categories & units',
          icon: Icons.inventory_2_outlined,
          selectedIcon: Icons.inventory_2_rounded,
          inBottomNav: true,
        ),
      const _ModuleDestination(
        key: 'returns',
        label: 'Returns',
        subtitle: 'Department & supplier returns',
        icon: Icons.assignment_return_outlined,
        selectedIcon: Icons.assignment_return_rounded,
        inBottomNav: true,
      ),
      if (auth.canReceiveStock)
        const _ModuleDestination(
          key: 'stock-in',
          label: 'Stock IN',
          subtitle: 'FIFO batch receipts & QR labels',
          icon: Icons.move_to_inbox_outlined,
          selectedIcon: Icons.move_to_inbox_rounded,
          inBottomNav: false,
        ),
      if (auth.canIssueStock)
        const _ModuleDestination(
          key: 'stock-out',
          label: 'Dispatch',
          subtitle: 'FIFO issue against approved requests',
          icon: Icons.local_shipping_outlined,
          selectedIcon: Icons.local_shipping_rounded,
          inBottomNav: false,
        ),
      if (auth.canViewAuditLogs)
        const _ModuleDestination(
          key: 'audit-logs',
          label: 'Audit Logs',
          subtitle: 'Immutable trail & JSON diff',
          icon: Icons.history_edu_outlined,
          selectedIcon: Icons.history_edu_rounded,
          inBottomNav: false,
        ),
      const _ModuleDestination(
        key: 'reports',
        label: 'Reports',
        subtitle: 'Stock ledger, usage & CSV export',
        icon: Icons.analytics_outlined,
        selectedIcon: Icons.analytics_rounded,
        inBottomNav: false,
      ),
      const _ModuleDestination(
        key: 'profile',
        label: 'Profile',
        subtitle: 'Employee ID, roles, department & avatar',
        icon: Icons.person_outline_rounded,
        selectedIcon: Icons.person_rounded,
        inBottomNav: false,
      ),
      const _ModuleDestination(
        key: 'settings',
        label: 'Settings',
        subtitle: 'About StockFlow & account',
        icon: Icons.settings_outlined,
        selectedIcon: Icons.settings_rounded,
        inBottomNav: false,
      ),
    ];
  }

  void _selectModule(String key) {
    setState(() => _activeKey = key);
    _refreshNotifications();
  }

  void _openQuickSearch(List<_ModuleDestination> destinations) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) {
        String query = '';
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final filtered = destinations.where((d) {
              if (query.trim().isEmpty) return true;
              final q = query.trim().toLowerCase();
              return d.label.toLowerCase().contains(q) ||
                  d.subtitle.toLowerCase().contains(q);
            }).toList();

            final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
            return Padding(
              padding: EdgeInsets.fromLTRB(16, 14, 16, 20 + bottomInset),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    autofocus: true,
                    onChanged: (v) => setSheetState(() => query = v),
                    decoration: const InputDecoration(
                      hintText: 'Quick jump to module...',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 6),
                      itemBuilder: (_, idx) {
                        final dest = filtered[idx];
                        final active = dest.key == _activeKey;
                        return ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          tileColor: active
                              ? Theme.of(ctx)
                                  .colorScheme
                                  .primary
                                  .withValues(alpha: 0.08)
                              : null,
                          leading: Icon(
                            active ? dest.selectedIcon : dest.icon,
                            color: active
                                ? Theme.of(ctx).colorScheme.primary
                                : null,
                          ),
                          title: Text(
                            dest.label,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(dest.subtitle),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () {
                            Navigator.pop(ctx);
                            _selectModule(dest.key);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _openNotificationsSheet() {
    _refreshNotifications();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        final scheme = theme.colorScheme;
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Workflow Notifications',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (_notifications.isNotEmpty)
                    TextButton(
                      onPressed: () async {
                        final keys =
                            _notifications.map((n) => n.dismissKey).toList();
                        await _notificationService.dismissAll(keys);
                        if (!mounted) return;
                        setState(() => _notifications = const []);
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      child: const Text('Clear All'),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              if (_notifications.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: Column(
                    children: [
                      Icon(
                        Icons.notifications_none_rounded,
                        size: 40,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'All caught up!',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'No pending workflow items in your queue.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 380),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _notifications.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, idx) {
                      final item = _notifications[idx];
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                          leading: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.brandPrimary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              item.badgeLabel,
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.brandPrimary,
                              ),
                            ),
                          ),
                          title: Text(
                            item.title,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: Text(
                            item.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                          onTap: () async {
                            await _notificationService.dismiss(item.dismissKey);
                            if (ctx.mounted) Navigator.pop(ctx);
                            _selectModule(item.targetModule);
                          },
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _openCenterQuickActionSheet(List<_ModuleDestination> destinations) {
    final auth = widget.authStore;
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Quick Actions',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  if (auth.canReceiveStock)
                    _QuickSheetTile(
                      icon: Icons.move_to_inbox_rounded,
                      label: 'Stock IN',
                      color: AppTheme.brandPrimary,
                      onTap: () {
                        Navigator.pop(ctx);
                        _selectModule('stock-in');
                      },
                    ),
                  if (auth.canIssueStock)
                    _QuickSheetTile(
                      icon: Icons.local_shipping_rounded,
                      label: 'Dispatch',
                      color: AppTheme.successGreen,
                      onTap: () {
                        Navigator.pop(ctx);
                        _selectModule('stock-out');
                      },
                    ),
                  _QuickSheetTile(
                    icon: Icons.assignment_add,
                    label: 'Requests',
                    color: AppTheme.brandAccent,
                    onTap: () {
                      Navigator.pop(ctx);
                      _selectModule('requests');
                    },
                  ),
                  _QuickSheetTile(
                    icon: Icons.assignment_return_rounded,
                    label: 'Returns',
                    color: AppTheme.warningAmber,
                    onTap: () {
                      Navigator.pop(ctx);
                      _selectModule('returns');
                    },
                  ),
                  _QuickSheetTile(
                    icon: Icons.search_rounded,
                    label: 'Quick Jump',
                    color: AppTheme.slateText,
                    onTap: () {
                      Navigator.pop(ctx);
                      _openQuickSearch(destinations);
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final destinations = _buildDestinations();
    final currentDest = destinations.firstWhere(
      (d) => d.key == _activeKey,
      orElse: () => destinations.first,
    );
    final auth = widget.authStore;
    final secondKey = auth.canViewInventory ? 'inventory' : 'requests';
    final secondLabel = auth.canViewInventory ? 'Inventory' : 'Requests';
    final secondIcon = auth.canViewInventory
        ? Icons.inventory_2_outlined
        : Icons.assignment_outlined;
    final secondSelectedIcon = auth.canViewInventory
        ? Icons.inventory_2_rounded
        : Icons.assignment_rounded;

    return Scaffold(
      key: _scaffoldKey,
      extendBody: true,
      appBar: AppBar(
        leading: currentDest.key != 'home'
            ? IconButton(
                tooltip: 'Back to Home',
                onPressed: () => _selectModule('home'),
                icon: const Icon(Icons.arrow_back_rounded),
              )
            : null,
        titleSpacing: 4,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/heg logo.jpg',
                height: 26,
                width: 26,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.inventory_2_rounded,
                  size: 22,
                  color: AppTheme.brandPrimary,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                currentDest.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Quick Jump',
            onPressed: () => _openQuickSearch(destinations),
            icon: const Icon(Icons.search_rounded),
          ),
          IconButton(
            tooltip: 'Notifications',
            onPressed: _openNotificationsSheet,
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.notifications_outlined),
                if (_notifications.isNotEmpty)
                  Positioned(
                    right: -6,
                    top: -6,
                    child: CountBadge(
                      count: _notifications.length,
                      alert: true,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      drawer: _buildWebSidebarDrawer(context, destinations, currentDest.key),
      body: AmbientGlassBackground(
        child: LiquidGlassBarInset(
          bottomInset: 86,
          child: _buildBody(currentDest.key),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: LiquidGlassBar(
          activeIndex: currentDest.key == 'home'
              ? 0
              : currentDest.key == 'dashboard'
                  ? 1
                  : currentDest.key == secondKey
                      ? 3
                      : 4,
          child: Row(
            children: [
                _NavSlot(
                  label: 'Home',
                  icon: Icons.home_outlined,
                  selectedIcon: Icons.home_rounded,
                  selected: currentDest.key == 'home',
                  onTap: () => _selectModule('home'),
                ),
                _NavSlot(
                  label: 'Dashboard',
                  icon: Icons.dashboard_outlined,
                  selectedIcon: Icons.dashboard_rounded,
                  selected: currentDest.key == 'dashboard',
                  onTap: () => _selectModule('dashboard'),
                ),
                Expanded(
                  child: Center(
                    child: InkWell(
                      onTap: () => _openCenterQuickActionSheet(destinations),
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppTheme.brandAccent,
                              AppTheme.brandPrimary,
                            ],
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color:
                                  AppTheme.brandPrimary.withValues(alpha: 0.42),
                              blurRadius: 14,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.qr_code_scanner_rounded,
                          color: AppTheme.onBrandPrimary,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                ),
                _NavSlot(
                  label: secondLabel,
                  icon: secondIcon,
                  selectedIcon: secondSelectedIcon,
                  selected: currentDest.key == secondKey,
                  onTap: () => _selectModule(secondKey),
                ),
                _NavSlot(
                  label: 'More',
                  icon: Icons.menu_rounded,
                  selectedIcon: Icons.menu_rounded,
                  selected: false,
                  onTap: () => _scaffoldKey.currentState?.openDrawer(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWebSidebarDrawer(
    BuildContext context,
    List<_ModuleDestination> destinations,
    String activeKey,
  ) {
    final session = widget.authStore.session;
    final displayName = session?.empName?.isNotEmpty == true
        ? session!.empName!
        : 'Employee #${session?.empCode ?? ''}';
    final dept = session?.deptName?.isNotEmpty == true
        ? session!.deptName!
        : 'HEG IMS';
    final rolesText = (session?.roles ?? const []).join(' · ');

    return Drawer(
      backgroundColor: Colors.transparent,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppTheme.spotlightBg, AppTheme.spotlightBgDeep],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Brand header (matches web .brand)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppTheme.brandAccent.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppTheme.brandAccent.withValues(alpha: 0.35),
                        ),
                      ),
                      child: const StockFlow3dCube(size: 34, animate: false),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Inventory &',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              height: 1.2,
                            ),
                          ),
                          Text(
                            'Asset Management',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Perforated dot strip (matches web .perf-strip)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(
                    18,
                    (_) => Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.28),
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  ),
                ),
              ),
              // User identity pill (tap to open Profile)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    Navigator.pop(context);
                    _selectModule('profile');
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                    child: Row(
                      children: [
                        if (widget.authStore.avatarAsset != null) ...[
                          ClipOval(
                            child: Image.asset(
                              widget.authStore.avatarAsset!,
                              width: 38,
                              height: 38,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 10),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Emp #${session?.empCode ?? ''} • $dept',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFF94A3B8),
                                  fontSize: 11.5,
                                  fontFeatures: AppTheme.tabularFigures,
                                ),
                              ),
                              if (rolesText.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.brandPrimary
                                        .withValues(alpha: 0.20),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    rolesText,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppTheme.brandPrimary,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: Colors.white54,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  itemCount: destinations.length,
                  itemBuilder: (_, idx) {
                    final d = destinations[idx];
                    final selected = d.key == activeKey;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Material(
                        color: selected
                            ? const Color(0xFF3B82F6).withValues(alpha: 0.22)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () {
                            Navigator.pop(context);
                            _selectModule(d.key);
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  selected ? d.selectedIcon : d.icon,
                                  size: 20,
                                  color: selected
                                      ? const Color(0xFF93C5FD)
                                      : const Color(0xFF94A3B8),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    d.label,
                                    style: TextStyle(
                                      color: selected
                                          ? Colors.white
                                          : const Color(0xFFCBD5E1),
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                if (selected)
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF60A5FA),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
                child: ListTile(
                  leading: const Icon(
                    Icons.logout_rounded,
                    color: Color(0xFFFCA5A5),
                  ),
                  title: const Text(
                    'Logout',
                    style: TextStyle(
                      color: Color(0xFFFCA5A5),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _confirmSignOut();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(String key) {
    switch (key) {
      case 'home':
        return HomeHubScreen(
          authStore: widget.authStore,
          onNavigateModule: _selectModule,
          pendingNotifications: _notifications.length,
        );
      case 'dashboard':
        return DashboardScreen(
          authStore: widget.authStore,
          onNavigateModule: _selectModule,
        );
      case 'requests':
        return RequestsScreen(authStore: widget.authStore);
      case 'inventory':
        return CatalogScreen(authStore: widget.authStore);
      case 'returns':
        return ReturnsScreen(authStore: widget.authStore);
      case 'stock-in':
        return StockInScreen(authStore: widget.authStore);
      case 'stock-out':
        return StockOutScreen(authStore: widget.authStore);
      case 'audit-logs':
        return AuditLogsScreen(authStore: widget.authStore);
      case 'reports':
        return ReportsScreen(authStore: widget.authStore);
      case 'profile':
        return ProfileScreen(authStore: widget.authStore);
      case 'settings':
        return SettingsScreen(
          authStore: widget.authStore,
          themeStore: widget.themeStore,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Future<void> _confirmSignOut() async {
    final result = await showConfirmActionSheet(
      context,
      title: 'Sign Out',
      message: 'Are you sure you want to sign out of StockFlow IMS?',
      confirmLabel: 'Logout',
      tone: ConfirmTone.danger,
    );
    if (result.confirmed) {
      await widget.authStore.logout();
    }
  }
}

class _NavSlot extends StatelessWidget {
  const _NavSlot({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.white : const Color(0x99E2E8F0);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 360),
              curve: Curves.easeOutCubic,
              transform: Matrix4.translationValues(
                0,
                selected ? -9.0 : 0.0,
                0,
              )..scaleByDouble(
                  selected ? 1.12 : 1.0,
                  selected ? 1.12 : 1.0,
                  1.0,
                  1.0,
                ),
              transformAlignment: Alignment.center,
              child: Icon(selected ? selectedIcon : icon, size: 22, color: color),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickSheetTile extends StatelessWidget {
  const _QuickSheetTile({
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
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 98,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: AppTheme.paperCardDecoration(context, radius: 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
