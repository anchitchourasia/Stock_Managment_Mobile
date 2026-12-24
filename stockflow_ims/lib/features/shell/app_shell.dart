import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/auth/auth_store.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/clay_card.dart';
import '../../shared/widgets/confirm_action_sheet.dart';
import '../../shared/widgets/count_badge.dart';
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

    return PopScope(
      canPop: currentDest.key == 'home',
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        final scaffoldState = _scaffoldKey.currentState;
        if (scaffoldState?.isDrawerOpen == true) {
          scaffoldState?.closeDrawer();
          return;
        }
        if (_activeKey != 'home') {
          _selectModule('home');
        }
      },
      child: Scaffold(
      key: _scaffoldKey,
      extendBody: true,
      appBar: AppBar(
        backgroundColor: ClayPalette.canvasTop.withValues(alpha: 0.92),
        foregroundColor: ClayPalette.inkPrimary,
        leading: currentDest.key != 'home'
            ? Padding(
                padding: const EdgeInsets.only(left: 10),
                child: Center(
                  child: ClayIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: 'Back to Home',
                    size: 38,
                    iconSize: 20,
                    onPressed: () => _selectModule('home'),
                  ),
                ),
              )
            : Padding(
                padding: const EdgeInsets.only(left: 10),
                child: Center(
                  child: ClayIconButton(
                    icon: Icons.menu_rounded,
                    tooltip: 'Open Menu',
                    size: 38,
                    iconSize: 20,
                    onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                  ),
                ),
              ),
        titleSpacing: 10,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: ClayPalette.shadowDark.withValues(alpha: 0.45),
                    offset: const Offset(2, 3),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  'assets/images/heg logo.jpg',
                  height: 26,
                  width: 26,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.inventory_2_rounded,
                    size: 22,
                    color: ClayPalette.indigo,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                currentDest.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: ClayPalette.inkPrimary,
                ),
              ),
            ),
          ],
        ),
        actions: [
          ClayIconButton(
            tooltip: 'Quick Jump',
            icon: Icons.search_rounded,
            size: 38,
            iconSize: 19,
            onPressed: () => _openQuickSearch(destinations),
          ),
          const SizedBox(width: 8),
          ClayIconButton(
            tooltip: 'Notifications',
            icon: Icons.notifications_outlined,
            size: 38,
            iconSize: 19,
            onPressed: _openNotificationsSheet,
            badge: _notifications.isNotEmpty
                ? CountBadge(count: _notifications.length, alert: true)
                : null,
          ),
          const SizedBox(width: 12),
        ],
      ),
      drawer: _buildWebSidebarDrawer(context, destinations, currentDest.key),
      body: ClayBackground(
        child: LiquidGlassBarInset(
          bottomInset: 86,
          child: _buildBody(currentDest.key),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(14, 0, 14, 10),
          height: 72,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFFFFFF), Color(0xFFF0F4FA), Color(0xFFE5ECF6)],
              stops: [0.0, 0.55, 1.0],
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.92),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: ClayPalette.shadowDark.withValues(alpha: 0.65),
                offset: const Offset(0, 10),
                blurRadius: 22,
                spreadRadius: -2,
              ),
              const BoxShadow(
                color: Colors.white,
                offset: Offset(-4, -4),
                blurRadius: 12,
              ),
            ],
          ),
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
                  child: GestureDetector(
                    onTap: () => _openCenterQuickActionSheet(destinations),
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF7C8CFF),
                            Color(0xFF5B6CF9),
                            Color(0xFF4452D6),
                          ],
                        ),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.55),
                          width: 1.4,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: ClayPalette.indigo.withValues(alpha: 0.45),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                          const BoxShadow(
                            color: Colors.white,
                            offset: Offset(-2, -2),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.qr_code_scanner_rounded,
                        color: Colors.white,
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
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [ClayPalette.canvasTop, ClayPalette.canvasMid, ClayPalette.canvasBottom],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Brand header
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFFFFFFFF), Color(0xFFE7EDF6)],
                        ),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.9),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: ClayPalette.shadowDark.withValues(alpha: 0.45),
                            offset: const Offset(3, 4),
                            blurRadius: 8,
                          ),
                          const BoxShadow(
                            color: Colors.white,
                            offset: Offset(-2, -2),
                            blurRadius: 6,
                          ),
                        ],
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
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: ClayPalette.inkPrimary,
                              height: 1.2,
                            ),
                          ),
                          Text(
                            'Asset Management',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: ClayPalette.inkSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // User identity clay card (tap to open Profile)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                child: ClayCard(
                  borderRadius: 22,
                  padding: const EdgeInsets.all(13),
                  accentColor: ClayPalette.indigo,
                  onTap: () {
                    Navigator.pop(context);
                    _selectModule('profile');
                  },
                  child: Row(
                    children: [
                      if (widget.authStore.avatarAsset != null) ...[
                        ClipOval(
                          child: Image.asset(
                            widget.authStore.avatarAsset!,
                            width: 40,
                            height: 40,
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
                                color: ClayPalette.inkPrimary,
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Emp #${session?.empCode ?? ''} • $dept',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: ClayPalette.inkSecondary,
                                fontSize: 11.5,
                                fontFeatures: AppTheme.tabularFigures,
                              ),
                            ),
                            if (rolesText.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: ClayPalette.indigoSoft,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  rolesText,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: ClayPalette.indigo,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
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
                        color: ClayPalette.inkSecondary,
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: destinations.length,
                  itemBuilder: (_, idx) {
                    final d = destinations[idx];
                    final selected = d.key == activeKey;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(18),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () {
                            Navigator.pop(context);
                            _selectModule(d.key);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 11,
                            ),
                            decoration: selected
                                ? BoxDecoration(
                                    borderRadius: BorderRadius.circular(18),
                                    gradient: const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Color(0xFF7C8CFF),
                                        Color(0xFF5B6CF9),
                                      ],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: ClayPalette.indigo
                                            .withValues(alpha: 0.34),
                                        offset: const Offset(2, 4),
                                        blurRadius: 10,
                                      ),
                                    ],
                                  )
                                : BoxDecoration(
                                    borderRadius: BorderRadius.circular(18),
                                    color: Colors.transparent,
                                  ),
                            child: Row(
                              children: [
                                Icon(
                                  selected ? d.selectedIcon : d.icon,
                                  size: 20,
                                  color: selected
                                      ? Colors.white
                                      : ClayPalette.inkSecondary,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    d.label,
                                    style: TextStyle(
                                      color: selected
                                          ? Colors.white
                                          : ClayPalette.inkPrimary,
                                      fontWeight: selected
                                          ? FontWeight.w800
                                          : FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                if (selected)
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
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
                padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
                child: ClayCard(
                  borderRadius: 18,
                  baseColor: ClayPalette.coralSoft,
                  accentColor: ClayPalette.coral,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _confirmSignOut();
                  },
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.logout_rounded,
                        color: ClayPalette.coral,
                        size: 19,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Logout',
                        style: TextStyle(
                          color: ClayPalette.coral,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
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
    final color = selected ? ClayPalette.indigo : ClayPalette.inkSecondary;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: selected ? ClayPalette.indigoSoft : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Icon(
                selected ? selectedIcon : icon,
                size: 21,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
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
    return SizedBox(
      width: 98,
      child: ClayCard(
        onTap: onTap,
        accentColor: color,
        borderRadius: 20,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClayIconBubble(
              icon: icon,
              color: color,
              size: 42,
              iconSize: 20,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: ClayPalette.inkPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
