import 'package:flutter/material.dart';

import '../../core/auth/auth_store.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/glass_card.dart';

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
        color: Color(0xFF2563EB), // Royal Blue
      ),
      const _HomeMenuItem(
        key: 'requests',
        title: 'Requests',
        subtitle: 'Material requests & approvals',
        icon: Icons.assignment_rounded,
        color: Color(0xFFEA580C), // Rich Orange
      ),
      if (authStore.canViewInventory)
        const _HomeMenuItem(
          key: 'inventory',
          title: 'Inventory',
          subtitle: 'Item Master, SKUs & QR',
          icon: Icons.inventory_2_rounded,
          color: Color(0xFF059669), // Rich Emerald
        ),
      const _HomeMenuItem(
        key: 'returns',
        title: 'Returns',
        subtitle: 'Dept & supplier returns',
        icon: Icons.assignment_return_rounded,
        color: Color(0xFFDB2777), // Deep Rose
      ),
      if (authStore.canReceiveStock)
        const _HomeMenuItem(
          key: 'stock-in',
          title: 'Stock IN',
          subtitle: 'FIFO receipts & batch QR',
          icon: Icons.move_to_inbox_rounded,
          color: Color(0xFFD97706), // Rich Amber
        ),
      if (authStore.canIssueStock)
        const _HomeMenuItem(
          key: 'stock-out',
          title: 'Dispatch',
          subtitle: 'Issue stock & batch trace',
          icon: Icons.local_shipping_rounded,
          color: Color(0xFF0284C7), // Ocean Blue
        ),
      if (authStore.canViewAuditLogs)
        const _HomeMenuItem(
          key: 'audit-logs',
          title: 'Audit Logs',
          subtitle: 'Immutable trail & JSON diff',
          icon: Icons.history_edu_rounded,
          color: Color(0xFF7C3AED), // Royal Violet
        ),
      const _HomeMenuItem(
        key: 'reports',
        title: 'Reports',
        subtitle: 'Ledger, expiry & CSV export',
        icon: Icons.analytics_rounded,
        color: Color(0xFFE11D48), // Crimson
      ),
      const _HomeMenuItem(
        key: 'profile',
        title: 'Profile',
        subtitle: 'Emp code, role & avatar',
        icon: Icons.person_rounded,
        color: Color(0xFF0D9488), // Teal
      ),
      const _HomeMenuItem(
        key: 'settings',
        title: 'Settings',
        subtitle: 'About StockFlow & account',
        icon: Icons.settings_rounded,
        color: Color(0xFF475569), // Slate
      ),
    ];

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        // Top Identity Glass Card (tap -> Profile)
        GlassCard(
          onTap: () => onNavigateModule('profile'),
          useBlur: true,
          accentColor: AppTheme.brandPrimary,
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppTheme.brandPrimary.withValues(alpha: 0.45),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: avatarPath != null
                      ? Image.asset(avatarPath, fit: BoxFit.cover)
                      : Image.asset(
                          'assets/images/heg logo.jpg',
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const Icon(
                            Icons.person_rounded,
                            color: AppTheme.brandPrimary,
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
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$dept · EMP-${session?.empCode ?? ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (roles.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: roles
                            .take(2)
                            .map(
                              (r) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.brandPrimary.withValues(
                                    alpha: 0.16,
                                  ),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: AppTheme.brandPrimary.withValues(
                                      alpha: 0.35,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  r,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.brandPrimary,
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
              Icon(
                Icons.chevron_right_rounded,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Section Header (white on black background)
        Row(
          children: [
            Text(
              'Explore Modules',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const Spacer(),
            Text(
              '${menus.length} sections',
              style: theme.textTheme.labelMedium?.copyWith(
                color: const Color(0xFF94A3B8),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // All Menus as Interactive Glass Card Widgets
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.32,
          children: menus
              .map(
                (m) => GlassCard(
                  onTap: () => onNavigateModule(m.key),
                  accentColor: m.color,
                  borderRadius: 22,
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: m.color.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(13),
                              border: Border.all(
                                color: m.color.withValues(alpha: 0.42),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: m.color.withValues(alpha: 0.22),
                                  blurRadius: 12,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Icon(m.icon, color: m.color, size: 22),
                          ),
                          const Spacer(),
                          Icon(
                            Icons.arrow_outward_rounded,
                            size: 16,
                            color: theme.colorScheme.onSurfaceVariant,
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
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            m.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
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
