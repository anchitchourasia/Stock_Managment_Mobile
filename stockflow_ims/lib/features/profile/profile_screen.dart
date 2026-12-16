import 'package:flutter/material.dart';

import '../../core/auth/auth_store.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/status_badge.dart';
import '../../shared/widgets/stockflow_3d_cube.dart';

/// Employee Profile screen displaying Employee Code, Department, Roles,
/// and an interactive Avatar DP picker (`assets/avtaar/`).
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.authStore,
  });

  final AuthStore authStore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: authStore,
      builder: (context, _) {
        final session = authStore.session;
        final avatar = authStore.avatarAsset;
        final displayName = session?.empName?.isNotEmpty == true
            ? session!.empName!
            : 'Employee #${session?.empCode ?? ''}';
        final dept = session?.deptName?.isNotEmpty == true
            ? session!.deptName!
            : (session?.deptCode?.isNotEmpty == true
                ? 'Dept ${session!.deptCode}'
                : 'General');
        final roles = session?.roles ?? const <String>[];

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
          children: [
            // Hero Identity Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppTheme.spotlightBg,
                    AppTheme.spotlightBgDeep,
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: AppTheme.brandPrimary.withValues(alpha: 0.38),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.35),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    width: 92,
                    height: 92,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppTheme.brandPrimary,
                        width: 2.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.brandPrimary.withValues(alpha: 0.28),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: avatar != null
                          ? Image.asset(
                              avatar,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => const StockFlow3dCube(
                                size: 84,
                                animate: false,
                              ),
                            )
                          : const Center(
                              child: StockFlow3dCube(size: 84, animate: false),
                            ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    displayName,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppTheme.paperLight,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'EMP-${session?.empCode ?? ''}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppTheme.brandPrimary,
                      fontWeight: FontWeight.w700,
                      fontFeatures: AppTheme.tabularFigures,
                    ),
                  ),
                  const SizedBox(height: 10),
                  StatusBadge(
                    status: session?.active == true ? 'ACTIVE' : 'INACTIVE',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Choose Avatar DP Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Choose Profile Avatar',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Your selected avatar replaces the HEG badge next to your name on the Dashboard.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 14,
                      runSpacing: 14,
                      children: [
                        ...AuthStore.availableAvatars.asMap().entries.map((e) {
                          final idx = e.key;
                          final path = e.value;
                          final selected = avatar == path;
                          return _AvatarChoiceTile(
                            label: 'Avatar ${idx + 1}',
                            selected: selected,
                            onTap: () async {
                              await authStore.setAvatar(path);
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Avatar ${idx + 1} applied to your profile.',
                                  ),
                                ),
                              );
                            },
                            child: ClipOval(
                              child: Image.asset(
                                path,
                                width: 64,
                                height: 64,
                                fit: BoxFit.cover,
                              ),
                            ),
                          );
                        }),
                        _AvatarChoiceTile(
                          label: 'Default',
                          selected: avatar == null,
                          onTap: () async {
                            await authStore.setAvatar(null);
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Reset to default HEG badge.'),
                              ),
                            );
                          },
                          child: const StockFlow3dCube(
                            size: 56,
                            animate: false,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Employee Details & Roles Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Employee Information',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _InfoTile(
                      icon: Icons.badge_outlined,
                      label: 'Employee Code',
                      value: 'EMP-${session?.empCode ?? ''}',
                    ),
                    const Divider(height: 20),
                    _InfoTile(
                      icon: Icons.apartment_rounded,
                      label: 'Department',
                      value: session?.deptCode?.isNotEmpty == true &&
                              session?.deptName?.isNotEmpty == true
                          ? '$dept (${session!.deptCode})'
                          : dept,
                    ),
                    const Divider(height: 20),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.verified_user_outlined,
                          size: 20,
                          color: AppTheme.brandPrimary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Assigned Roles',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 8),
                              if (roles.isEmpty)
                                Text(
                                  'No roles assigned',
                                  style: theme.textTheme.bodyMedium,
                                )
                              else
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: roles
                                      .map(
                                        (role) => Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppTheme.brandPrimary
                                                .withValues(alpha: 0.16),
                                            borderRadius:
                                                BorderRadius.circular(999),
                                            border: Border.all(
                                              color: AppTheme.brandPrimary
                                                  .withValues(alpha: 0.35),
                                            ),
                                          ),
                                          child: Text(
                                            role,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: AppTheme.brandPrimary,
                                              letterSpacing: 0.3,
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _AvatarChoiceTile extends StatelessWidget {
  const _AvatarChoiceTile({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.child,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? AppTheme.brandPrimary.withValues(alpha: 0.14)
              : scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected
                ? AppTheme.brandPrimary
                : scheme.outlineVariant.withValues(alpha: 0.5),
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                SizedBox(width: 64, height: 64, child: Center(child: child)),
                if (selected)
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: const BoxDecoration(
                        color: AppTheme.brandPrimary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 14,
                        color: AppTheme.onBrandPrimary,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: selected ? AppTheme.brandPrimary : scheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Row(
      children: [
        Icon(icon, size: 20, color: AppTheme.brandPrimary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontFeatures: AppTheme.tabularFigures,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
