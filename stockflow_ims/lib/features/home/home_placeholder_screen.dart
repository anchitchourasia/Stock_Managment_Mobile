import 'package:flutter/material.dart';

import '../../core/auth/auth_store.dart';
import '../../core/theme/app_theme.dart';

/// Temporary post-login verification screen for Phase 1.
/// Will be replaced by the BottomNav Shell & Role-Scoped Dashboard in Phase 2.
class HomePlaceholderScreen extends StatelessWidget {
  const HomePlaceholderScreen({
    super.key,
    required this.authStore,
    required this.themeStore,
  });

  final AuthStore authStore;
  final ThemeStore themeStore;

  @override
  Widget build(BuildContext context) {
    final session = authStore.session!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('StockFlow IMS'),
        actions: [
          IconButton(
            tooltip: 'Toggle Theme',
            onPressed: themeStore.toggle,
            icon: Icon(
              themeStore.isDark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
          ),
          IconButton(
            tooltip: 'Sign Out',
            onPressed: authStore.logout,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: scheme.primaryContainer,
                        child: Icon(
                          Icons.verified_user_rounded,
                          color: scheme.primary,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              session.empName?.isNotEmpty == true
                                  ? session.empName!
                                  : 'Employee #${session.empCode}',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'Emp Code: ${session.empCode}'
                              '${session.deptName != null ? ' • ${session.deptName}' : ''}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Assigned Roles',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: session.roles
                        .map(
                          (role) => Chip(
                            label: Text(role),
                            visualDensity: VisualDensity.compact,
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Active Permissions (Phase 1 Connected)',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _permRow('View Inventory', authStore.canViewInventory),
                  _permRow('Manage Catalog', authStore.canManageCatalog),
                  _permRow('Receive Stock (IN)', authStore.canReceiveStock),
                  _permRow('Issue Stock (OUT)', authStore.canIssueStock),
                  _permRow('Review Approvals', authStore.canReviewApprovals),
                  _permRow('Review Returns', authStore.canReviewReturns),
                  _permRow('View Audit Logs', authStore.canViewAuditLogs),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _permRow(String label, bool allowed) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            allowed ? Icons.check_circle_rounded : Icons.cancel_outlined,
            size: 18,
            color: allowed ? AppTheme.successGreen : Colors.grey,
          ),
          const SizedBox(width: 10),
          Text(label),
        ],
      ),
    );
  }
}
