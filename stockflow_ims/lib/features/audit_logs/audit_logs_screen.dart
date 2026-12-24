import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/auth/auth_store.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/empty_state_view.dart';
import '../../../shared/widgets/smart_date_range_picker.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../../shared/widgets/stockflow_loading_skeleton.dart';
import 'data/audit_service.dart';
import 'models/audit_models.dart';

/// Filterable, paginated Audit Logs screen with JSON diff inspection.
class AuditLogsScreen extends StatefulWidget {
  const AuditLogsScreen({super.key, required this.authStore});

  final AuthStore authStore;

  @override
  State<AuditLogsScreen> createState() => _AuditLogsScreenState();
}

class _AuditLogsScreenState extends State<AuditLogsScreen> {
  static const List<String> _actionTypes = [
    'ALL',
    'SUBMITTED',
    'DRAFT',
    'MODIFY_REQUESTED',
    'RESUBMITTED',
    'HOD_APPROVED',
    'HOD_MODIFIED',
    'APPROVED',
    'PARTIAL_ISSUED',
    'ISSUED',
    'REJECTED',
    'CANCELLED',
    'RECEIVED',
    'STOCK_IN',
    'STOCK_OUT',
    'BATCH_EXPIRED',
    'INSERT',
    'UPDATE',
  ];

  static const List<String> _tableNames = [
    'ALL',
    'INV_CATEGORY_MASTER',
    'INV_SUB_CATEGORY_GROUPS',
    'INV_ITEM_MASTER',
    'INV_STOCK_IN_DETAIL',
    'INV_STOCK_OUT_DETAIL',
    'INV_MATERIAL_REQUESTS',
    'INV_MATERIAL_RETURNS',
  ];

  late final AuditService _service;
  final _userIdController = TextEditingController();
  final _recordIdController = TextEditingController();

  bool _showFilters = false;
  DateTime? _fromDate;
  DateTime? _toDate;
  String _selectedActionType = 'ALL';
  String _selectedTableName = 'ALL';

  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _error;
  List<AuditLogEntry> _logs = const [];
  int _page = 0;
  int _totalElements = 0;
  bool _isLastPage = true;

  @override
  void initState() {
    super.initState();
    _service = AuditService(widget.authStore.apiClient);
    _loadInitial();
  }

  @override
  void dispose() {
    _userIdController.dispose();
    _recordIdController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  int get _activeFilterCount {
    int count = 0;
    if (_fromDate != null) count++;
    if (_toDate != null) count++;
    if (_selectedActionType != 'ALL') count++;
    if (_selectedTableName != 'ALL') count++;
    if (_userIdController.text.trim().isNotEmpty) count++;
    if (_recordIdController.text.trim().isNotEmpty) count++;
    return count;
  }

  Future<void> _loadInitial() async {
    if (_fromDate != null && _toDate != null && _fromDate!.isAfter(_toDate!)) {
      setState(() {
        _isLoading = false;
        _error = 'From Date cannot be after To Date.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final res = await _service.getAuditLogs(
        fromDate: _fromDate != null ? _formatDate(_fromDate!) : null,
        toDate: _toDate != null ? _formatDate(_toDate!) : null,
        actionType: _selectedActionType,
        tableName: _selectedTableName,
        userId: _userIdController.text,
        recordId: _recordIdController.text,
        page: 0,
        size: 50,
      );
      if (!mounted) return;
      setState(() {
        _logs = res.content;
        _page = res.page;
        _totalElements = res.totalElements;
        _isLastPage = res.last;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load audit logs.';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore || _isLastPage) return;
    setState(() => _isLoadingMore = true);
    try {
      final nextPage = _page + 1;
      final res = await _service.getAuditLogs(
        fromDate: _fromDate != null ? _formatDate(_fromDate!) : null,
        toDate: _toDate != null ? _formatDate(_toDate!) : null,
        actionType: _selectedActionType,
        tableName: _selectedTableName,
        userId: _userIdController.text,
        recordId: _recordIdController.text,
        page: nextPage,
        size: 50,
      );
      if (!mounted) return;
      setState(() {
        _logs = [..._logs, ...res.content];
        _page = res.page;
        _totalElements = res.totalElements;
        _isLastPage = res.last;
        _isLoadingMore = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoadingMore = false);
    }
  }

  Future<void> _copyCsv() async {
    final buf = StringBuffer(
      'Audit ID,Action Date,User ID,Action Type,Table Name,Record ID\n',
    );
    for (final e in _logs) {
      buf.writeln(
        '${e.auditId},${e.actionDate},${e.userId ?? ''},${e.actionType},${e.tableName},${e.recordId ?? ''}',
      );
    }
    await Clipboard.setData(ClipboardData(text: buf.toString()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied ${_logs.length} audit entry(ies) to CSV.'),
      ),
    );
  }

  void _clearFilters() {
    setState(() {
      _fromDate = null;
      _toDate = null;
      _selectedActionType = 'ALL';
      _selectedTableName = 'ALL';
      _userIdController.clear();
      _recordIdController.clear();
    });
    _loadInitial();
  }

  String _prettyJson(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '—';
    try {
      final decoded = jsonDecode(raw);
      return const JsonEncoder.withIndent('  ').convert(decoded);
    } catch (_) {
      return raw;
    }
  }

  void _showJsonDiffSheet(AuditLogEntry entry) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        minChildSize: 0.4,
        maxChildSize: 0.92,
        builder: (_, controller) => Padding(
          padding: const EdgeInsets.all(16),
          child: ListView(
            controller: controller,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Audit #${entry.auditId}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontFeatures: AppTheme.tabularFigures,
                      ),
                    ),
                  ),
                  StatusBadge(status: entry.actionType),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${entry.tableName}'
                '${entry.recordId != null ? ' • Record #${entry.recordId}' : ''}'
                '${entry.userId != null ? ' • User #${entry.userId}' : ''}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontFeatures: AppTheme.tabularFigures,
                ),
              ),
              Text(
                entry.actionDate,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontFeatures: AppTheme.tabularFigures,
                ),
              ),
              const SizedBox(height: 16),
              _JsonBlock(
                title: 'Old Value',
                content: _prettyJson(entry.oldValue),
                accentColor: AppTheme.dangerRed,
              ),
              const SizedBox(height: 12),
              _JsonBlock(
                title: 'New Value',
                content: _prettyJson(entry.newValue),
                accentColor: AppTheme.successGreen,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final filterCount = _activeFilterCount;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '$_totalElements audit entries',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF64748B),
                    fontWeight: FontWeight.w700,
                    fontFeatures: AppTheme.tabularFigures,
                  ),
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: () => setState(() => _showFilters = !_showFilters),
                icon: Icon(
                  _showFilters
                      ? Icons.filter_list_off_rounded
                      : Icons.filter_list_rounded,
                  size: 18,
                ),
                label: Text(
                  filterCount > 0 ? 'Filters ($filterCount)' : 'Filters',
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: 'Copy CSV',
                onPressed: _logs.isEmpty ? null : _copyCsv,
                icon: const Icon(Icons.copy_all_rounded),
              ),
            ],
          ),
        ),
        if (_showFilters)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SmartDateRangeBar(
                      fromDate: _fromDate,
                      toDate: _toDate,
                      onChanged: (range) {
                        setState(() {
                          _fromDate = range.from;
                          _toDate = range.to;
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedActionType,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Action Type',
                      ),
                      items: _actionTypes
                          .map(
                            (a) => DropdownMenuItem(
                              value: a,
                              child: Text(a == 'ALL' ? 'All Actions' : a),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedActionType = val);
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedTableName,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Table',
                      ),
                      items: _tableNames
                          .map(
                            (t) => DropdownMenuItem(
                              value: t,
                              child: Text(t == 'ALL' ? 'All Tables' : t),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedTableName = val);
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _userIdController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: const InputDecoration(
                              labelText: 'User ID',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _recordIdController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: const InputDecoration(
                              labelText: 'Record ID',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: _clearFilters,
                          child: const Text('Clear'),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: () {
                            FocusScope.of(context).unfocus();
                            _loadInitial();
                          },
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(110, 42),
                          ),
                          child: const Text('Apply'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadInitial,
            child: _isLoading
                ? const StockFlowListSkeleton()
                : _error != null
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          EmptyStateView(
                            icon: Icons.error_outline_rounded,
                            title: 'Could not load audit logs',
                            message: _error!,
                            actionLabel: 'Retry',
                            onAction: _loadInitial,
                          ),
                        ],
                      )
                    : _logs.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: const [
                              EmptyStateView(
                                icon: Icons.history_edu_outlined,
                                title: 'No audit entries',
                                message:
                                    'No audit logs match the selected filters.',
                              ),
                            ],
                          )
                        : ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                            itemCount: _logs.length + (_isLastPage ? 0 : 1),
                            itemBuilder: (context, index) {
                              if (index == _logs.length) {
                                return Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                  child: Center(
                                    child: _isLoadingMore
                                        ? const CircularProgressIndicator()
                                        : OutlinedButton(
                                            onPressed: _loadMore,
                                            child: const Text('Load More'),
                                          ),
                                  ),
                                );
                              }

                              final entry = _logs[index];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Card(
                                  clipBehavior: Clip.antiAlias,
                                  child: InkWell(
                                    onTap: () => _showJsonDiffSheet(entry),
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
                                                  entry.tableName,
                                                  style: theme
                                                      .textTheme.titleSmall
                                                      ?.copyWith(
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                              StatusBadge(
                                                status: entry.actionType,
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            'Audit #${entry.auditId}'
                                            '${entry.recordId != null ? ' • Record #${entry.recordId}' : ''}'
                                            '${entry.userId != null ? ' • User #${entry.userId}' : ''}',
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                              color: scheme.onSurfaceVariant,
                                              fontFeatures:
                                                  AppTheme.tabularFigures,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  entry.actionDate,
                                                  style: theme
                                                      .textTheme.labelSmall
                                                      ?.copyWith(
                                                    color:
                                                        scheme.onSurfaceVariant,
                                                    fontFeatures:
                                                        AppTheme.tabularFigures,
                                                  ),
                                                ),
                                              ),
                                              if (entry.hasDiff)
                                                Text(
                                                  'Tap for JSON diff',
                                                  style: theme
                                                      .textTheme.labelSmall
                                                      ?.copyWith(
                                                    color: scheme.primary,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                            ],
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
        ),
      ],
    );
  }
}

class _JsonBlock extends StatelessWidget {
  const _JsonBlock({
    required this.title,
    required this.content,
    required this.accentColor,
  });

  final String title;
  final String content;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accentColor.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.labelMedium?.copyWith(
              color: accentColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          SelectableText(
            content,
            style: theme.textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
