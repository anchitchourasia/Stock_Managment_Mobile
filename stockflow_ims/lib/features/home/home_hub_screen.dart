import 'package:flutter/material.dart';

import '../../core/auth/auth_store.dart';
import '../../shared/widgets/clay_card.dart';

class _HomeMenuItem {
  const _HomeMenuItem({
    required this.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  final String key;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
}

/// Landing Home Page: Identity glass header + all role-accessible menu modules
/// presented as interactive frosted glass card widgets.
class HomeHubScreen extends StatelessWidget {
  const HomeHubScreen({
    super.key,
    required this.authStore,
    required this.onNavigateModule,
    this.pendingNotifications = 0,
  });

  final AuthStore authStore;
  final void Function(String moduleKey) onNavigateModule;
  final int pendingNotifications;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final session = authStore.session;
    final displayName = session?.empName?.isNotEmpty == true
        ? session!.empName!
        : 'Employee #${session?.empCode ?? ''}';
    final dept = session?.deptName?.isNotEmpty == true
        ? session!.deptName!
        : 'HEG IMS';
    final roles = session?.roles ?? const <String>[];
    final avatarPath = authStore.avatarAsset;

    final menus = <_HomeMenuItem>[
      const _HomeMenuItem(
        key: 'dashboard',
        title: 'Dashboard',
        subtitle: 'KPIs, valuation & charts',
        icon: Icons.dashboard_rounded,
        color: ClayPalette.indigo,
      ),
      const _HomeMenuItem(
        key: 'requests',
        title: 'Requests',
        subtitle: 'Material requests & approvals',
        icon: Icons.assignment_rounded,
        color: Color(0xFFEA580C),
      ),
      if (authStore.canViewInventory)
        const _HomeMenuItem(
          key: 'inventory',
          title: 'Inventory',
          subtitle: 'Item Master, SKUs & QR',
          icon: Icons.inventory_2_rounded,
          color: ClayPalette.emerald,
        ),
      const _HomeMenuItem(
        key: 'returns',
        title: 'Returns',
        subtitle: 'Dept & supplier returns',
        icon: Icons.assignment_return_rounded,
        color: ClayPalette.pink,
      ),
      if (authStore.canReceiveStock)
        const _HomeMenuItem(
          key: 'stock-in',
          title: 'Stock IN',
          subtitle: 'FIFO receipts & batch QR',
          icon: Icons.move_to_inbox_rounded,
          color: ClayPalette.amber,
        ),
      if (authStore.canIssueStock)
        const _HomeMenuItem(
          key: 'stock-out',
          title: 'Dispatch',
          subtitle: 'Issue stock & batch trace',
          icon: Icons.local_shipping_rounded,
          color: ClayPalette.sky,
        ),
      if (authStore.canViewAuditLogs)
        const _HomeMenuItem(
          key: 'audit-logs',
          title: 'Audit Logs',
          subtitle: 'Immutable trail & JSON diff',
          icon: Icons.history_edu_rounded,
          color: ClayPalette.violet,
        ),
      const _HomeMenuItem(
        key: 'reports',
        title: 'Reports',
        subtitle: 'Ledger, expiry & CSV export',
        icon: Icons.analytics_rounded,
        color: ClayPalette.coral,
      ),
      const _HomeMenuItem(
        key: 'profile',
        title: 'Profile',
        subtitle: 'Emp code, role & avatar',
        icon: Icons.person_rounded,
        color: ClayPalette.teal,
      ),
      const _HomeMenuItem(
        key: 'settings',
        title: 'Settings',
        subtitle: 'About StockFlow & account',
        icon: Icons.settings_rounded,
        color: ClayPalette.slate,
      ),
    ];

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 108),
      children: [
        // Top Identity Clay Hero Card (tap -> Profile)
        ClayCard(
          onTap: () => onNavigateModule('profile'),
          borderRadius: 28,
          depth: 1.1,
          padding: const EdgeInsets.all(18),
          gradientColors: const [
            Color(0xFF7C8CFF),
            Color(0xFF5B6CF9),
            Color(0xFF4452D6),
          ],
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  color: Colors.white.withValues(alpha: 0.24),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.72),
                    width: 1.5,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: avatarPath != null
                      ? Image.asset(avatarPath, fit: BoxFit.cover)
                      : Image.asset(
                          'assets/images/heg logo.jpg',
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const Icon(
                            Icons.person_rounded,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hello, $displayName',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$dept · EMP-${session?.empCode ?? ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.88),
                      ),
                    ),
                    if (roles.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: roles
                            .take(2)
                            .map(
                              (r) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.24),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.50),
                                  ),
                                ),
                                child: Text(
                                  r,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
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
        ),
        const SizedBox(height: 22),

        // Section Header (dark slate on light clay background)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Row(
            children: [
              Text(
                'Explore Modules',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: ClayPalette.inkPrimary,
                ),
              ),
              const Spacer(),
              ClayPill(
                label: '${menus.length} sections',
                color: ClayPalette.indigo,
                softBg: ClayPalette.indigoSoft,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // All Menus as Interactive Clay Card Widgets
        GridView.count(
          crossAxisCount: 2,
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 1.24,
          children: menus
              .map(
                (m) => ClayCard(
                  onTap: () => onNavigateModule(m.key),
                  accentColor: m.color,
                  borderRadius: 24,
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          ClayIconBubble(
                            icon: m.icon,
                            color: m.color,
                            size: 44,
                            iconSize: 22,
                          ),
                          const Spacer(),
                          Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: ClayPalette.surfaceTint,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                            child: const Icon(
                              Icons.arrow_outward_rounded,
                              size: 14,
                              color: ClayPalette.inkSecondary,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            m.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: ClayPalette.inkPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            m.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: ClayPalette.inkSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}
