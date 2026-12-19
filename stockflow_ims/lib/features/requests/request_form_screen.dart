import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/auth/auth_store.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/empty_state_view.dart';
import '../../shared/widgets/glass_card.dart';
import 'data/request_service.dart';
import 'models/request_models.dart';

class _DraftLine {
  _DraftLine({this.itemId, String qty = '1', String remarks = ''})
      : qtyController = TextEditingController(text: qty),
        remarksController = TextEditingController(text: remarks);

  int? itemId;
  final TextEditingController qtyController;
  final TextEditingController remarksController;

  void dispose() {
    qtyController.dispose();
    remarksController.dispose();
  }
}

/// Create New Material Request or Edit & Resubmit a MODIFY request.
class RequestFormScreen extends StatefulWidget {
  const RequestFormScreen({
    super.key,
    required this.authStore,
    this.existingRequest,
  });

  final AuthStore authStore;
  final RequestDetail? existingRequest;

  @override
  State<RequestFormScreen> createState() => _RequestFormScreenState();
}

class _RequestFormScreenState extends State<RequestFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _purposeController = TextEditingController();
  late final RequestService _service;

  List<CatalogLookupItem> _items = const [];
  final List<_DraftLine> _lines = [];

  int? _departmentId;
  String? _resolvedDeptName;
  late String _requestDate;
  bool _isLoadingLookups = true;
  bool _isSubmitting = false;
  String? _lookupError;

  bool get _isEdit => widget.existingRequest != null;

  @override
  void initState() {
    super.initState();
    _service = RequestService(widget.authStore.apiClient);
    final existing = widget.existingRequest;
    if (existing != null) {
      _departmentId = existing.departmentId;
      _requestDate = existing.requestDate;
      _purposeController.text = existing.purpose ?? '';
      for (final it in existing.items) {
        _lines.add(
          _DraftLine(
            itemId: it.stockId,
            qty: it.requestQty == it.requestQty.roundToDouble()
                ? it.requestQty.toInt().toString()
                : it.requestQty.toString(),
            remarks: it.remarks ?? '',
          ),
        );
      }
    } else {
      final now = DateTime.now();
      _requestDate =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      final deptCode = int.tryParse(widget.authStore.session?.deptCode ?? '');
      _departmentId = deptCode;
      _lines.add(_DraftLine());
    }
    _loadLookups();
  }

  @override
  void dispose() {
    _purposeController.dispose();
    for (final line in _lines) {
      line.dispose();
    }
    super.dispose();
  }

  Future<void> _loadLookups() async {
    setState(() {
      _isLoadingLookups = true;
      _lookupError = null;
    });

    try {
      final results = await Future.wait<Object>([
        _service.getActiveItems(),
        _service.getDepartments().catchError((_) => const <DepartmentLookup>[]),
      ]);
      if (!mounted) return;
      final items = results[0] as List<CatalogLookupItem>;
      final depts = results[1] as List<DepartmentLookup>;
      final session = widget.authStore.session;

      int? resolvedId = _departmentId;
      String? resolvedName = session?.deptName;

      if (resolvedId == null && session != null) {
        final byId = depts.where(
          (d) => d.id.toString() == (session.deptCode ?? ''),
        );
        if (byId.isNotEmpty) {
          resolvedId = byId.first.id;
          resolvedName = byId.first.departmentName;
        } else if (session.deptName != null && session.deptName!.isNotEmpty) {
          final byName = depts.where(
            (d) =>
                d.departmentName.toLowerCase() ==
                session.deptName!.toLowerCase(),
          );
          if (byName.isNotEmpty) {
            resolvedId = byName.first.id;
            resolvedName = byName.first.departmentName;
          }
        }
      } else if (resolvedId != null) {
        final match = depts.where((d) => d.id == resolvedId);
        if (match.isNotEmpty) {
          resolvedName = match.first.departmentName;
        }
      }

      if (resolvedId == null && depts.isNotEmpty) {
        resolvedId = depts.first.id;
        resolvedName = depts.first.departmentName;
      }

      setState(() {
        _items = items;
        _departmentId = resolvedId;
        _resolvedDeptName = resolvedName;
        _isLoadingLookups = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _lookupError = e.message;
        _isLoadingLookups = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _lookupError = e.toString();
        _isLoadingLookups = false;
      });
    }
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final payloadItems = <Map<String, dynamic>>[];
    for (final line in _lines) {
      if (line.itemId == null) {
        _showSnack('Please select an item for every line.');
        return;
      }
      final qty = double.tryParse(line.qtyController.text.trim());
      if (qty == null || qty <= 0) {
        _showSnack('Quantity must be greater than 0.');
        return;
      }
      payloadItems.add({
        'itemId': line.itemId,
        'quantity': qty,
        if (line.remarksController.text.trim().isNotEmpty)
          'remarks': line.remarksController.text.trim(),
      });
    }

    setState(() => _isSubmitting = true);
    try {
      if (_isEdit) {
        await _service.resubmitRequest(
          requestId: widget.existingRequest!.requestId,
          departmentId: _departmentId,
          requestDate: _requestDate,
          purpose: _purposeController.text,
          items: payloadItems,
        );
      } else {
        await _service.createRequest(
          departmentId: _departmentId,
          requestDate: _requestDate,
          purpose: _purposeController.text,
          items: payloadItems,
        );
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      _showSnack(e.message);
    } catch (e) {
      _showSnack(e.toString());
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEdit
              ? 'Resubmit REQ-${widget.existingRequest!.requestId}'
              : 'New Material Request',
        ),
      ),
      body: AmbientGlassBackground(
        child: _isLoadingLookups
            ? const Center(child: CircularProgressIndicator())
            : _lookupError != null
                ? EmptyStateView(
                    icon: Icons.cloud_off_rounded,
                    title: 'Could not load items',
                    message: _lookupError!,
                    actionLabel: 'Retry',
                    onAction: _loadLookups,
                  )
                : Form(
                    key: _formKey,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                      children: [
                        GlassCard(
                          useBlur: true,
                          accentColor: AppTheme.brandPrimary,
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: AppTheme.brandPrimary.withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: AppTheme.brandPrimary.withValues(alpha: 0.28),
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.description_outlined,
                                      size: 17,
                                      color: AppTheme.brandPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    'Request Details',
                                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.06),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: Colors.white.withValues(alpha: 0.12),
                                      ),
                                    ),
                                    child: Text(
                                      _requestDate,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        fontFeatures: AppTheme.tabularFigures,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              _MetaLine(
                                icon: Icons.person_outline_rounded,
                                label: 'Requested By',
                                value:
                                    'EMP-${widget.authStore.session?.empCode ?? ''}'
                                    '${widget.authStore.session?.empName?.isNotEmpty == true ? ' · ${widget.authStore.session!.empName}' : ''}',
                              ),
                              const SizedBox(height: 6),
                              _MetaLine(
                                icon: Icons.apartment_rounded,
                                label: 'Department',
                                value: _resolvedDeptName ??
                                    (_departmentId != null
                                        ? 'Dept #$_departmentId'
                                        : 'Unassigned'),
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _purposeController,
                                maxLines: 2,
                                decoration: const InputDecoration(
                                  labelText: 'Purpose / Notes *',
                                  hintText: 'Why are these items needed?',
                                ),
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty)
                                        ? 'Purpose is required'
                                        : null,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Text(
                              'Requested Items',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                            ),
                            const Spacer(),
                            Text(
                              '${_lines.length} item${_lines.length == 1 ? '' : 's'}',
                              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                    color: const Color(0xFF94A3B8),
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ..._lines.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final line = entry.value;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: GlassCard(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 9,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppTheme.brandPrimary.withValues(alpha: 0.14),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          'ITEM #${idx + 1}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800,
                                            color: AppTheme.brandPrimary,
                                          ),
                                        ),
                                      ),
                                      const Spacer(),
                                      if (_lines.length > 1)
                                        IconButton(
                                          tooltip: 'Remove line',
                                          visualDensity: VisualDensity.compact,
                                          onPressed: () {
                                            setState(() {
                                              final removed = _lines.removeAt(idx);
                                              removed.dispose();
                                            });
                                          },
                                          icon: const Icon(
                                            Icons.delete_outline_rounded,
                                            size: 20,
                                            color: AppTheme.dangerRed,
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  DropdownButtonFormField<int>(
                                    initialValue: _items.any(
                                      (it) => it.id == line.itemId,
                                    )
                                        ? line.itemId
                                        : null,
                                    isExpanded: true,
                                    decoration: const InputDecoration(
                                      labelText: 'Select Item *',
                                    ),
                                    items: _items
                                        .map(
                                          (it) => DropdownMenuItem(
                                            value: it.id,
                                            child: Text(
                                              '${it.itemCode} — ${it.itemName}',
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (v) =>
                                        setState(() => line.itemId = v),
                                    validator: (v) =>
                                        v == null ? 'Select an item' : null,
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      SizedBox(
                                        width: 110,
                                        child: TextFormField(
                                          controller: line.qtyController,
                                          keyboardType:
                                              const TextInputType.numberWithOptions(
                                            decimal: true,
                                          ),
                                          inputFormatters: [
                                            FilteringTextInputFormatter.allow(
                                              RegExp(r'[0-9.]'),
                                            ),
                                          ],
                                          decoration: const InputDecoration(
                                            labelText: 'Qty *',
                                          ),
                                          validator: (v) {
                                            final parsed = double.tryParse(
                                              (v ?? '').trim(),
                                            );
                                            if (parsed == null || parsed <= 0) {
                                              return '> 0';
                                            }
                                            return null;
                                          },
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: TextFormField(
                                          controller: line.remarksController,
                                          decoration: const InputDecoration(
                                            labelText: 'Remarks (optional)',
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white54),
                          ),
                          onPressed: () =>
                              setState(() => _lines.add(_DraftLine())),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Add Another Item'),
                        ),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: _isSubmitting ? null : _submit,
                          child: _isSubmitting
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: AppTheme.onBrandPrimary,
                                  ),
                                )
                              : Text(
                                  _isEdit
                                      ? 'Resubmit Request'
                                      : 'Submit Request',
                                ),
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }
}

class _MetaLine extends StatelessWidget {
  const _MetaLine({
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
    return Row(
      children: [
        Icon(icon, size: 15, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 6),
        Text(
          '$label: ',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}


