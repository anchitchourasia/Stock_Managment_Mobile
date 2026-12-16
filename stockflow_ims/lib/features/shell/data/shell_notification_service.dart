import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/auth/auth_store.dart';
import '../../requests/data/request_service.dart';
import '../../requests/models/request_models.dart';
import '../../returns/data/return_service.dart';
import '../../returns/models/return_models.dart';

class ShellNotificationItem {
  const ShellNotificationItem({
    required this.dismissKey,
    required this.title,
    required this.subtitle,
    required this.targetModule,
    required this.badgeLabel,
  });

  final String dismissKey;
  final String title;
  final String subtitle;
  final String targetModule;
  final String badgeLabel;
}

/// Fetches role-scoped workflow notifications (requests, approvals, stock-out, returns).
class ShellNotificationService {
  ShellNotificationService(this._authStore)
      : _requestService = RequestService(_authStore.apiClient),
        _returnService = ReturnService(_authStore.apiClient);

  static const String _dismissedKey = 'ims_dismissed_notifs';

  final AuthStore _authStore;
  final RequestService _requestService;
  final ReturnService _returnService;

  Future<Set<String>> _getDismissed() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return (prefs.getStringList(_dismissedKey) ?? const []).toSet();
    } catch (_) {
      return const {};
    }
  }

  Future<void> dismiss(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final current = (prefs.getStringList(_dismissedKey) ?? const []).toSet();
      current.add(key);
      await prefs.setStringList(_dismissedKey, current.toList());
    } catch (_) {
      // Ignore storage errors
    }
  }

  Future<void> dismissAll(Iterable<String> keys) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final current = (prefs.getStringList(_dismissedKey) ?? const []).toSet();
      current.addAll(keys);
      await prefs.setStringList(_dismissedKey, current.toList());
    } catch (_) {
      // Ignore storage errors
    }
  }

  Future<List<ShellNotificationItem>> fetchNotifications() async {
    final auth = _authStore;
    final dismissed = await _getDismissed();
    final items = <ShellNotificationItem>[];

    final futures = <Future<void>>[];

    if (auth.canReviewApprovals) {
      futures.add(
        _requestService
            .getRequests(status: 'PENDING_HOD', page: 0, size: 5)
            .then((page) {
          for (final r in page.content) {
            items.add(
              ShellNotificationItem(
                dismissKey: 'req-hod-${r.requestId}',
                title: 'HOD Approval: #${r.requestId}',
                subtitle: r.purpose ?? 'Pending HOD review',
                targetModule: 'requests',
                badgeLabel: 'HOD',
              ),
            );
          }
        }).catchError((_) {}),
      );
    }

    if (auth.canAdminApprove) {
      futures.add(
        _requestService
            .getRequests(status: 'HOD_APPROVED', page: 0, size: 5)
            .then((page) {
          for (final r in page.content) {
            items.add(
              ShellNotificationItem(
                dismissKey: 'req-admin-${r.requestId}',
                title: 'Admin Approval: #${r.requestId}',
                subtitle: r.purpose ?? 'Ready for final approval',
                targetModule: 'requests',
                badgeLabel: 'ADMIN',
              ),
            );
          }
        }).catchError((_) {}),
      );
    }

    if (auth.canIssueStock) {
      futures.add(
        _requestService
            .getRequests(status: 'APPROVED', page: 0, size: 5)
            .then((page) {
          for (final r in page.content) {
            items.add(
              ShellNotificationItem(
                dismissKey: 'stockout-${r.requestId}',
                title: 'Ready for Dispatch: #${r.requestId}',
                subtitle: r.purpose ?? 'Approved · Ready for Dispatch',
                targetModule: 'stock-out',
                badgeLabel: 'DISPATCH',
              ),
            );
          }
        }).catchError((_) {}),
      );
    }

    if (auth.canReviewReturns) {
      futures.add(
        _returnService
            .getReturns(status: 'SUBMITTED', page: 0, size: 5)
            .then((page) {
          for (final MaterialReturn ret in page.content) {
            items.add(
              ShellNotificationItem(
                dismissKey: 'ret-sub-${ret.returnId}',
                title: 'Return Inspect: ${ret.returnNumber}',
                subtitle: ret.reason ?? 'Submitted return awaiting receipt',
                targetModule: 'returns',
                badgeLabel: 'RETURN',
              ),
            );
          }
        }).catchError((_) {}),
      );
    }

    if (items.isEmpty && auth.isRequesterOnly) {
      futures.add(
        _requestService
            .getRequests(status: 'MODIFY', page: 0, size: 5)
            .then((page) {
          for (final RequestSummary r in page.content) {
            items.add(
              ShellNotificationItem(
                dismissKey: 'req-mod-${r.requestId}',
                title: 'Modify Requested: #${r.requestId}',
                subtitle: r.purpose ?? 'Tap to edit and resubmit',
                targetModule: 'requests',
                badgeLabel: 'MODIFY',
              ),
            );
          }
        }).catchError((_) {}),
      );
    }

    await Future.wait(futures);

    return items
        .where((item) => !dismissed.contains(item.dismissKey))
        .toList();
  }
}
