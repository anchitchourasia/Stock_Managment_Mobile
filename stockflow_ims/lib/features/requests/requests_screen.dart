import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/auth/auth_store.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/empty_state_view.dart';
import '../../shared/widgets/liquid_glass_bar.dart';
import '../../shared/widgets/status_filter_dropdown.dart';
import '../../shared/widgets/status_badge.dart';
import 'data/request_service.dart';
import 'models/request_models.dart';
import 'request_detail_screen.dart';
import 'request_form_screen.dart';

/// Material Requests list with live status filter chips, pagination, and New Request FAB.
class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key, required this.authStore});

  final AuthStore authStore;

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  static const List<String> _statuses = [
    'ALL',
    'PENDING_HOD',
    'MODIFY',
    'HOD_APPROVED',
    'APPROVED',
    'PARTIALLY_ISSUED',
    'ISSUED',
    'REJECTED',
    'CANCELLED',
  ];

  late final RequestService _service;

  String _selectedStatus = 'ALL';
  List<RequestSummary> _requests = const [];
  Map<String, int> _counts = const {};
  int _page = 0;
  bool _isLast = true;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _service = RequestService(widget.authStore.apiClient);
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    setState(() {
      _isLoading = true;
      _error = null;
      _page = 0;
    });

    try {
      final results = await Future.wait<Object>([
        _service.getRequests(status: _selectedStatus, page: 0, size: 20),
        _service.getRequestCounts().catchError((_) => const <String, int>{}),
      ]);

      if (!mounted) return;
      final pageRes = results[0] as dynamic;
      final counts = results[1] as Map<String, int>;
      setState(() {
        _requests = pageRes.content as List<RequestSummary>;
        _isLast = pageRes.last as bool;
        _counts = counts;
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

  Future<void> _loadMore() async {
    if (_isLoadingMore || _isLast) return;
    setState(() => _isLoadingMore = true);
    try {
      final nextPage = _page + 1;
      final res = await _service.getRequests(
        status: _selectedStatus,
        page: nextPage,
        size: 20,
      );
      if (!mounted) return;
      setState(() {
        _page = nextPage;
        _requests = [..._requests, ...res.content];
        _isLast = res.last;
        _isLoadingMore = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoadingMore = false);
    }
  }

  Future<void> _openCreateForm() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => RequestFormScreen(authStore: widget.authStore),
      ),
    );
    if (created == true) {
      await _loadInitial();
    }
  }

  Future<void> _openDetail(RequestSummary item) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => RequestDetailScreen(
          authStore: widget.authStore,
          requestId: item.requestId,
        ),
      ),
    );
    if (changed == true) {
      await _loadInitial();
    }
  }

  Future<void> _copyCsv() async {
    final buf = StringBuffer(
      'Request ID,Request Date,Department,Requested By,Status,Purpose\n',
    );
    for (final r in _requests) {
      final dept = r.departmentName ?? 'Dept #${r.departmentId}';
      final purpose = '"${(r.purpose ?? '').replaceAll('"', '""')}"';
      buf.writeln(
        'REQ-${r.requestId},${r.requestDate},$dept,${r.requestedBy},${r.status},$purpose',
      );
    }
    await Clipboard.setData(ClipboardData(text: buf.toString()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied ${_requests.length} request(s) to CSV.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${_requests.length} request(s) loaded',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: const Color(0xFFE2E8F0),
                          fontWeight: FontWeight.w600,
                          fontFeatures: AppTheme.tabularFigures,
                        ),
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'Copy CSV',
                  onPressed: _requests.isEmpty ? null : _copyCsv,
                  icon: const Icon(Icons.copy_all_rounded),
                ),
              ],
            ),
          ),
          _buildStatusChips(),
          Expanded(child: _buildBody()),
        ],
      ),
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: LiquidGlassBarInset.of(context)),
        child: FloatingActionButton.extended(
          onPressed: _openCreateForm,
          icon: const Icon(Icons.add_rounded),
          label: const Text('New Request'),
        ),
      ),
    );
  }

  Widget _buildStatusChips() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: StatusFilterDropdown<String>(
        label: 'Request Status Filter',
        selectedValue: _selectedStatus,
        onChanged: (status) {
          if (_selectedStatus == status) return;
          setState(() => _selectedStatus = status);
          _loadInitial();
        },
        items: _statuses
            .map(
              (status) => StatusFilterOption<String>(
                value: status,
                label: status.replaceAll('_', ' '),
                count: _counts[status],
                alertCount: status == 'MODIFY' || status == 'PENDING_HOD',
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading && _requests.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _requests.isEmpty) {
      return EmptyStateView(
        icon: Icons.cloud_off_rounded,
        title: 'Could not load requests',
        message: _error!,
        actionLabel: 'Retry',
        onAction: _loadInitial,
      );
    }
    if (_requests.isEmpty) {
      return EmptyStateView(
        icon: Icons.assignment_outlined,
        title: 'No material requests',
        message: 'No requests found for ${_selectedStatus.replaceAll('_', ' ')}.',
        actionLabel: 'Refresh',
        onAction: _loadInitial,
      );
    }

    return RefreshIndicator(
      onRefresh: _loadInitial,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
        itemCount: _requests.length + (_isLast ? 0 : 1),
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          if (index >= _requests.length) {
            return Center(
              child: TextButton.icon(
                onPressed: _isLoadingMore ? null : _loadMore,
                icon: _isLoadingMore
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.expand_more_rounded),
                label: Text(_isLoadingMore ? 'Loading...' : 'Load More'),
              ),
            );
          }
          return _RequestCard(
            item: _requests[index],
            onTap: () => _openDetail(_requests[index]),
          );
        },
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.item, required this.onTap});

  final RequestSummary item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dept = item.departmentName?.isNotEmpty == true
        ? item.departmentName!
        : 'Dept #${item.departmentId}';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'REQ-${item.requestId}',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontFeatures: AppTheme.tabularNumberStyle.fontFeatures,
                    ),
                  ),
                  const Spacer(),
                  StatusBadge(status: item.status),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                item.purpose?.isNotEmpty == true
                    ? item.purpose!
                    : 'No purpose specified',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    Icons.apartment_rounded,
                    size: 15,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '$dept • Emp ${item.requestedBy}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Text(
                    item.requestDate,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontFeatures: AppTheme.tabularNumberStyle.fontFeatures,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
