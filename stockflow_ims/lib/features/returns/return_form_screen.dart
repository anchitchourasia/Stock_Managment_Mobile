import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/auth/auth_store.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/empty_state_view.dart';
import '../inventory_ops/data/inventory_service.dart';
import '../inventory_ops/models/inventory_models.dart';
import '../requests/data/request_service.dart';
import '../requests/models/request_models.dart';
import 'data/return_service.dart';
import 'models/return_models.dart';

/// Multi-line Material Return creation screen (Department Return & Supplier Return).
class ReturnFormScreen extends StatefulWidget {
  const ReturnFormScreen({super.key, required this.authStore});

  final AuthStore authStore;

  @override
  State<ReturnFormScreen> createState() => _ReturnFormScreenState();
}

class _ReturnLine {
  _ReturnLine({
    int qty = 1,
  })  : qtyController = TextEditingController(text: qty.toString()),
        remarksController = TextEditingController();

  int? stockId;
  int? batchId;
  List<StockInRecord> availableBatches = const [];
  final TextEditingController qtyController;
  final TextEditingController remarksController;

  void dispose() {
    qtyController.dispose();
    remarksController.dispose();
  }
}

class _ReturnFormScreenState extends State<ReturnFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final ReturnService _returnService;
  late final RequestService _requestService;
  late final InventoryOpsService _inventoryService;

  late final TextEditingController _returnNumberController;
  final _reasonController = TextEditingController();

  String _returnType = 'DEPARTMENT_RETURN';
  DateTime _returnDate = DateTime.now();
  int? _departmentId;

  List<DepartmentLookup> _departments = const [];
  List<CatalogLookupItem> _catalogItems = const [];
  List<EligibleReturnItem> _eligibleItems = const [];
  final List<_ReturnLine> _lines = [_ReturnLine()];

  bool _isLoadingLookups = true;
  bool _isSubmitting = false;
  String? _lookupError;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    _returnService = ReturnService(widget.authStore.apiClient);
    _requestService = RequestService(widget.authStore.apiClient);
    _inventoryService = InventoryOpsService(widget.authStore.apiClient);

    final now = DateTime.now();
    final stamp =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-'
        '${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}';
    _returnNumberController = TextEditingController(text: 'RET-$stamp');
    _loadLookups();
  }

  @override
  void dispose() {
    _returnNumberController.dispose();
    _reasonController.dispose();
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
      final results = await Future.wait([
        _requestService.getDepartments(),
        _requestService.getActiveItems(),
        _returnService
            .getEligibleReturnItems()
            .catchError((_) => <EligibleReturnItem>[]),
      ]);
      if (!mounted) return;
      final depts = results[0] as List<DepartmentLookup>;
      final items = results[1] as List<CatalogLookupItem>;
      final eligible = results[2] as List<EligibleReturnItem>;

      int? defaultDept;
      final userDept = widget.authStore.session?.deptCode;
      if (userDept != null) {
        final match = depts.where(
          (d) => d.departmentCode.toUpperCase() == userDept.toUpperCase(),
        );
        if (match.isNotEmpty) defaultDept = match.first.id;
      }

      setState(() {
        _departments = depts;
        _catalogItems = items;
        _eligibleItems = eligible;
        _departmentId = defaultDept ?? (depts.isNotEmpty ? depts.first.id : null);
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

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _returnDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _returnDate = picked);
    }
  }

  Future<void> _onCatalogItemSelected(_ReturnLine line, int? stockId) async {
    setState(() {
      line.stockId = stockId;
      line.batchId = null;
      line.availableBatches = const [];
    });
    if (stockId == null) return;
    try {
      final batches = await _inventoryService.getAvailableBatches(stockId);
      if (!mounted) return;
      setState(() {
        line.availableBatches = batches;
        if (batches.isNotEmpty) {
          line.batchId = batches.first.stockInId;
        }
      });
    } catch (_) {
      // Leave batches empty; user can retry or pick eligible item
    }
  }

  void _addLine() {
    setState(() => _lines.add(_ReturnLine()));
  }

  void _removeLine(int idx) {
    if (_lines.length <= 1) return;
    setState(() {
      final removed = _lines.removeAt(idx);
      removed.dispose();
    });
  }

  String _formatDate(DateTime d) {
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  Future<void> _submit(String targetStatus) async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final payloadItems = <Map<String, dynamic>>[];
    for (final line in _lines) {
      if (line.stockId == null || line.batchId == null) {
        setState(() {
          _submitError = 'Every return line must have an Item and Batch selected.';
        });
        return;
      }
      final qty = int.tryParse(line.qtyController.text.trim()) ?? 0;
      if (qty <= 0) {
        setState(() {
          _submitError = 'Return quantity must be greater than 0.';
        });
        return;
      }
      final rem = line.remarksController.text.trim();
      payloadItems.add({
        'stockId': line.stockId,
        'batchId': line.batchId,
        'returnQty': qty,
        if (rem.isNotEmpty) 'remarks': rem,
      });
    }

    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });

    try {
      await _returnService.createReturn({
        'returnNumber': _returnNumberController.text.trim(),
        'returnDate': _formatDate(_returnDate),
        'returnType': _returnType,
        if (_returnType == 'DEPARTMENT_RETURN' && _departmentId != null)
          'departmentId': _departmentId,
        'status': targetStatus,
        if (_reasonController.text.trim().isNotEmpty)
          'reason': _reasonController.text.trim(),
        'items': payloadItems,
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            targetStatus == 'DRAFT'
                ? 'Return saved as Draft.'
                : 'Return submitted.',
          ),
        ),
      );
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _submitError = e.message;
        _isSubmitting = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _submitError = e.toString();
        _isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('New Material Return')),
      body: _isLoadingLookups
          ? const Center(child: CircularProgressIndicator())
          : _lookupError != null
              ? EmptyStateView(
                  icon: Icons.cloud_off_rounded,
                  title: 'Unable to load return form',
                  message: _lookupError!,
                  actionLabel: 'Retry',
                  onAction: _loadLookups,
                )
              : SafeArea(
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        if (_submitError != null) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: scheme.errorContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _submitError!,
                              style: TextStyle(color: scheme.onErrorContainer),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Return Header',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                SegmentedButton<String>(
                                  segments: const [
                                    ButtonSegment(
                                      value: 'DEPARTMENT_RETURN',
                                      label: Text('Department'),
                                      icon: Icon(Icons.apartment_rounded),
                                    ),
                                    ButtonSegment(
                                      value: 'SUPPLIER_RETURN',
                                      label: Text('Supplier'),
                                      icon: Icon(Icons.local_shipping_outlined),
                                    ),
                                  ],
                                  selected: {_returnType},
                                  onSelectionChanged: (sel) => setState(
                                    () => _returnType = sel.first,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _returnNumberController,
                                  decoration: const InputDecoration(
                                    labelText: 'Return Number *',
                                  ),
                                  validator: (v) =>
                                      (v == null || v.trim().isEmpty)
                                          ? 'Return Number is required'
                                          : null,
                                ),
                                const SizedBox(height: 10),
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading:
                                      const Icon(Icons.calendar_today_rounded),
                                  title: const Text('Return Date'),
                                  subtitle: Text(_formatDate(_returnDate)),
                                  trailing: const Icon(Icons.edit_calendar),
                                  onTap: _pickDate,
                                ),
                                if (_returnType == 'DEPARTMENT_RETURN') ...[
                                  const SizedBox(height: 8),
                                  DropdownButtonFormField<int>(
                                    initialValue: _departmentId,
                                    isExpanded: true,
                                    decoration: const InputDecoration(
                                      labelText: 'Department',
                                    ),
                                    items: _departments
                                        .map(
                                          (d) => DropdownMenuItem<int>(
                                            value: d.id,
                                            child: Text(d.departmentName),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (val) =>
                                        setState(() => _departmentId = val),
                                  ),
                                ],
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _reasonController,
                                  maxLines: 2,
                                  decoration: const InputDecoration(
                                    labelText: 'Reason / Notes (Optional)',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Return Items (${_lines.length})',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            TextButton.icon(
                              onPressed: _addLine,
                              icon: const Icon(Icons.add_rounded),
                              label: const Text('Add Line'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ...List.generate(_lines.length, (idx) {
                          final line = _lines[idx];
                          final useEligible = _returnType == 'DEPARTMENT_RETURN' &&
                              _eligibleItems.isNotEmpty;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Line ${idx + 1}',
                                          style: theme.textTheme.labelLarge
                                              ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        if (_lines.length > 1)
                                          IconButton(
                                            icon: const Icon(
                                              Icons.delete_outline_rounded,
                                            ),
                                            onPressed: () => _removeLine(idx),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    if (useEligible)
                                      DropdownButtonFormField<int>(
                                        initialValue: line.batchId,
                                        isExpanded: true,
                                        decoration: const InputDecoration(
                                          labelText:
                                              'Eligible Issued Item & Batch *',
                                        ),
                                        items: _eligibleItems
                                            .map(
                                              (e) => DropdownMenuItem<int>(
                                                value: e.batchId,
                                                child: Text(
                                                  '${e.itemName} (${e.batchQrCode}) • Max ${e.returnableQty}',
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            )
                                            .toList(),
                                        onChanged: (batchId) {
                                          if (batchId == null) return;
                                          final match = _eligibleItems.firstWhere(
                                            (e) => e.batchId == batchId,
                                          );
                                          setState(() {
                                            line.batchId = match.batchId;
                                            line.stockId = match.itemId;
                                          });
                                        },
                                      )
                                    else ...[
                                      DropdownButtonFormField<int>(
                                        initialValue: line.stockId,
                                        isExpanded: true,
                                        decoration: const InputDecoration(
                                          labelText: 'Item *',
                                        ),
                                        items: _catalogItems
                                            .map(
                                              (c) => DropdownMenuItem<int>(
                                                value: c.id,
                                                child: Text(
                                                  '${c.itemName} (${c.itemCode})',
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            )
                                            .toList(),
                                        onChanged: (val) =>
                                            _onCatalogItemSelected(line, val),
                                      ),
                                      const SizedBox(height: 10),
                                      DropdownButtonFormField<int>(
                                        initialValue: line.batchId,
                                        isExpanded: true,
                                        decoration: const InputDecoration(
                                          labelText: 'Batch *',
                                        ),
                                        items: line.availableBatches
                                            .map(
                                              (b) => DropdownMenuItem<int>(
                                                value: b.stockInId,
                                                child: Text(
                                                  'Batch #${b.stockInId} • ${b.inDate} (Rem: ${b.remainingQty})',
                                                  style: const TextStyle(
                                                    fontFeatures:
                                                        AppTheme.tabularFigures,
                                                  ),
                                                ),
                                              ),
                                            )
                                            .toList(),
                                        onChanged: (val) =>
                                            setState(() => line.batchId = val),
                                      ),
                                    ],
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        SizedBox(
                                          width: 110,
                                          child: TextFormField(
                                            controller: line.qtyController,
                                            keyboardType: TextInputType.number,
                                            inputFormatters: [
                                              FilteringTextInputFormatter
                                                  .digitsOnly,
                                            ],
                                            decoration: const InputDecoration(
                                              labelText: 'Qty *',
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: TextFormField(
                                            controller: line.remarksController,
                                            decoration: const InputDecoration(
                                              labelText: 'Remarks (Optional)',
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: _isSubmitting
                                    ? null
                                    : () => _submit('DRAFT'),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size.fromHeight(48),
                                ),
                                child: const Text('Save Draft'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: FilledButton(
                                onPressed: _isSubmitting
                                    ? null
                                    : () => _submit('SUBMITTED'),
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size.fromHeight(48),
                                ),
                                child: Text(
                                  _isSubmitting ? 'Saving...' : 'Submit Return',
                                ),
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
