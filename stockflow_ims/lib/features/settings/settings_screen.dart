import 'package:flutter/material.dart';

import '../../core/auth/auth_store.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/confirm_action_sheet.dart';
import '../../shared/widgets/status_badge.dart';
import '../../shared/widgets/stockflow_3d_cube.dart';

/// Settings & Appearance screen (Screen 18 of StockFlow 3D Design Spec).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.authStore,
    required this.themeStore,
  });

  final AuthStore authStore;
  final ThemeStore themeStore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final session = authStore.session;
    final displayName = session?.empName?.isNotEmpty == true
        ? session!.empName!
        : 'Employee #${session?.empCode ?? ''}';
    final initials = displayName
        .split(' ')
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        // Employee Identity Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: AppTheme.brandPrimary.withValues(alpha: 0.14),
                  child: Text(
                    initials.isEmpty ? 'SF' : initials,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppTheme.brandPrimary,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'EMP-${session?.empCode ?? ''} • ${session?.deptName ?? 'HEG IMS'}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontFeatures: AppTheme.tabularFigures,
                        ),
                      ),
                      if (session?.roles.isNotEmpty == true) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: session!.roles
                              .map((r) => StatusBadge(status: r))
                              .toList(),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // About StockFlow Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                const StockFlow3dCube(size: 48, animate: false),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'HEG StockFlow IMS',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Version 1.0.0 • Inventory & Asset Management',
                        style: theme.textTheme.bodySmall?.copyWith(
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
        const SizedBox(height: 18),

        // Logout Button
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppTheme.dangerRed,
            minimumSize: const Size.fromHeight(48),
            side: BorderSide(color: AppTheme.dangerRed.withValues(alpha: 0.45)),
          ),
          onPressed: () async {
            final res = await showConfirmActionSheet(
              context,
              title: 'Sign Out',
              message: 'Are you sure you want to sign out of StockFlow IMS?',
              confirmLabel: 'Logout',
              tone: ConfirmTone.danger,
            );
            if (res.confirmed) {
              await authStore.logout();
            }
          },
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Logout'),
        ),
      ],
    );
  }
}
