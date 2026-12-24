import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/auth/auth_store.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/empty_state_view.dart';
import '../../shared/widgets/liquid_glass_bar.dart';
import '../../shared/widgets/status_filter_dropdown.dart';
import '../../shared/widgets/status_badge.dart';
import 'data/return_service.dart';
import 'models/return_models.dart';
import 'return_detail_screen.dart';
import 'return_form_screen.dart';

/// Material Returns list with status filter chips, counts, pagination, and New Return FAB.
class ReturnsScreen extends StatefulWidget {
  const ReturnsScreen({super.key, required this.authStore});

  final AuthStore authStore;

  @override
  State<ReturnsScreen> createState() => _ReturnsScreenState();
}

class _ReturnsScreenState extends State<ReturnsScreen> {
  static const List<String> _statuses = [
    'ALL',
    'DRAFT',
    'SUBMITTED',
    'RECEIVED',
    'APPROVED',
    'CANCELLED',
  ];

  late final ReturnService _service;

  String _selectedStatus = 'ALL';
  List<MaterialReturn> _returns = const [];
  Map<String, int> _counts = const {};
  int _page = 0;
  bool _isLast = true;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _service = ReturnService(widget.authStore.apiClient);
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    setState(() {
      _isLoading = true;
      _error = null;
      _page = 0;
    });

    try {
      final results = await Future.wait([
        _service.getReturns(status: _selectedStatus, page: 0, size: 20),
        _service.getReturnCounts().catchError((_) => const <String, int>{}),
      ]);
      if (!mounted) return;
      final pageRes = results[0] as dynamic;
      final counts = results[1] as Map<String, int>;

      setState(() {
        _returns = pageRes.content as List<MaterialReturn>;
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
      final res = await _service.getReturns(
        status: _selectedStatus,
        page: nextPage,
        size: 20,
      );
      if (!mounted) return;
      setState(() {
        _page = nextPage;
        _returns = [..._returns, ...res.content];
        _isLast = res.last;
        _isLoadingMore = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoadingMore = false);
    }
  }

  Future<void> _openDetail(MaterialReturn item) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ReturnDetailScreen(
          authStore: widget.authStore,
          returnId: item.returnId,
        ),
      ),
    );
    if (changed == true) {
      _loadInitial();
    }
  }

  Future<void> _openForm() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ReturnFormScreen(authStore: widget.authStore),
      ),
    );
    if (created == true) {
      _loadInitial();
    }
  }

  Future<void> _copyCsv() async {
    final buf = StringBuffer(
      'Return Number,Return Type,Return Date,Status,Items,Created By,Reason\n',
    );
    for (final r in _returns) {
      final reason = '"${(r.reason ?? '').replaceAll('"', '""')}"';
      buf.writeln(
        '${r.returnNumber},${r.returnType},${r.returnDate},${r.status},${r.items.length},${r.createdBy},$reason',
      );
    }
    await Clipboard.setData(ClipboardData(text: buf.toString()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied ${_returns.length} return(s) to CSV.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${_returns.length} return(s) loaded',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: const Color(0xFF64748B),
                      fontWeight: FontWeight.w700,
                      fontFeatures: AppTheme.tabularFigures,
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'Copy CSV',
                  onPressed: _returns.isEmpty ? null : _copyCsv,
                  icon: const Icon(Icons.copy_all_rounded),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: StatusFilterDropdown<String>(
              label: 'Return Status Filter',
              selectedValue: _selectedStatus,
              onChanged: (status) {
                if (_selectedStatus != status) {
                  setState(() => _selectedStatus = status);
                  _loadInitial();
                }
              },
              items: _statuses
                  .map(
                    (status) => StatusFilterOption<String>(
                      value: status,
                      label: status.replaceAll('_', ' '),
                      count: _counts[status],
                      alertCount: status == 'SUBMITTED' || status == 'RECEIVED',
                    ),
                  )
                  .toList(),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? EmptyStateView(
                        icon: Icons.cloud_off_rounded,
                        title: 'Unable to load Material Returns',
                        message: _error!,
                        actionLabel: 'Retry',
                        onAction: _loadInitial,
                      )
                    : _returns.isEmpty
                        ? EmptyStateView(
                            icon: Icons.assignment_return_outlined,
                            title: 'No material returns',
                            message:
                                'No returns found for $_selectedStatus status.',
                            actionLabel: 'Refresh',
                            onAction: _loadInitial,
                          )
                        : RefreshIndicator(
                            onRefresh: _loadInitial,
                            child: ListView.separated(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                              itemCount: _returns.length + (_isLast ? 0 : 1),
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, idx) {
                                if (idx >= _returns.length) {
                                  return Center(
                                    child: TextButton.icon(
                                      onPressed:
                                          _isLoadingMore ? null : _loadMore,
                                      icon: _isLoadingMore
                                          ? const SizedBox(
                                              width: 16,
                                              height: 16,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : const Icon(
                                              Icons.expand_more_rounded,
                                            ),
                                      label: Text(
                                        _isLoadingMore
                                            ? 'Loading...'
                                            : 'Load More',
                                      ),
                                    ),
                                  );
                                }
                                final ret = _returns[idx];
                                return Card(
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(20),
                                    onTap: () => _openDetail(ret),
                                    child: Padding(
                                      padding: const EdgeInsets.all(14),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  ret.returnNumber,
                                                  style: theme
                                                      .textTheme.titleSmall
                                                      ?.copyWith(
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                              StatusBadge(status: ret.status),
                                            ],
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            '${ret.returnType.replaceAll('_', ' ')} • ${ret.returnDate} • ${ret.items.length} item(s)',
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                              color: scheme.onSurfaceVariant,
                                              fontFeatures:
                                                  AppTheme.tabularFigures,
                                            ),
                                          ),
                                          if (ret.reason != null &&
                                              ret.reason!.isNotEmpty) ...[
                                            const SizedBox(height: 6),
                                            Text(
                                              ret.reason!,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: theme.textTheme.bodySmall,
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: LiquidGlassBarInset.of(context)),
        child: FloatingActionButton.extended(
          onPressed: _openForm,
          icon: const Icon(Icons.add_rounded),
          label: const Text('New Return'),
        ),
      ),
    );
  }
}
