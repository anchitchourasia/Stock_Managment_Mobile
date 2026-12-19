import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/auth/auth_store.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/empty_state_view.dart';
import '../../shared/widgets/glass_card.dart';
import '../requests/data/request_service.dart';
import '../requests/models/request_models.dart';
import 'data/inventory_service.dart';
import 'models/inventory_models.dart';

class _ReceiveLine {
  _ReceiveLine()
      : qtyController = TextEditingController(text: '1'),
        rateController = TextEditingController(text: '0');

  int? itemId;
  String? expiryDate;
  final TextEditingController qtyController;
  final TextEditingController rateController;

  void dispose() {
    qtyController.dispose();
    rateController.dispose();
  }
}

/// Receive Stock IN form creating one or more batches under a Vendor & Invoice.
class StockInFormScreen extends StatefulWidget {
  const StockInFormScreen({super.key, required this.authStore});

  final AuthStore authStore;

  @override
  State<StockInFormScreen> createState() => _StockInFormScreenState();
}

class _StockInFormScreenState extends State<StockInFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _invoiceController = TextEditingController();
  final _poNumberController = TextEditingController();
  final _poLineController = TextEditingController();
  final _storeQtyController = TextEditingController();
  final _storeRateController = TextEditingController();

  late final InventoryOpsService _invService;
  late final RequestService _lookupService;

  String? _transactionType; // null | 'PURCHASE' | 'STORE'
  List<CatalogLookupItem> _items = const [];
  List<VendorLookup> _vendors = const [];
  final List<_ReceiveLine> _lines = [_ReceiveLine()];

  int? _vendorId;
  late String _inDate;
  String? _storeExpiryDate;
  StorePoLookup? _storePo;
  bool _isLookingUpPo = false;
  String? _poLookupError;

  bool _isLoadingLookups = true;
  bool _isSubmitting = false;
  String? _lookupError;

  @override
  void initState() {
    super.initState();
    _invService = InventoryOpsService(widget.authStore.apiClient);
    _lookupService = RequestService(widget.authStore.apiClient);
    _inDate = _formatDate(DateTime.now());
    _loadLookups();
  }

  @override
  void dispose() {
    _invoiceController.dispose();
    _poNumberController.dispose();
    _poLineController.dispose();
    _storeQtyController.dispose();
    _storeRateController.dispose();
    for (final l in _lines) {
      l.dispose();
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
        _lookupService.getActiveItems(),
        _invService.getVendors(),
      ]);
      if (!mounted) return;
      final items = results[0] as List<CatalogLookupItem>;
      final vendors = results[1] as List<VendorLookup>;
      setState(() {
        _items = items;
        _vendors = vendors;
        if (vendors.isNotEmpty) _vendorId = vendors.first.id;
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

  Future<void> _pickDate({
    required String? initial,
    required void Function(String) onSelected,
  }) async {
    final now = DateTime.now();
    final init = DateTime.tryParse(initial ?? '') ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: init,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      onSelected(_formatDate(picked));
    }
  }

  Future<void> _lookupStorePo() async {
    final poNo = _poNumberController.text.trim();
    final lineNo = _poLineController.text.trim();
    if (poNo.isEmpty || lineNo.isEmpty) {
      _showSnack('Enter both PO Number and PO Line Number.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _isLookingUpPo = true;
      _poLookupError = null;
      _storePo = null;
    });
    try {
      final res = await _invService.lookupStorePo(poNo: poNo, lineNo: lineNo);
      if (!mounted) return;
      setState(() {
        _storePo = res;
        _storeQtyController.text = res.remainingPoQty > 0
            ? (res.remainingPoQty == res.remainingPoQty.roundToDouble()
                ? res.remainingPoQty.toInt().toString()
                : res.remainingPoQty.toStringAsFixed(2))
            : '';
        _storeRateController.text = res.price.toStringAsFixed(2);
        _isLookingUpPo = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _poLookupError = e.message;
        _isLookingUpPo = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _poLookupError = e.toString();
        _isLookingUpPo = false;
      });
    }
  }

  Future<void> _submit() async {
    if (_isSubmitting || _transactionType == null) return;
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_transactionType == 'STORE') {
      final po = _storePo;
      if (po == null) {
        _showSnack('Lookup a valid Store PO first.');
        return;
      }
      if (!po.mapped || po.mappedItemId == null) {
        _showSnack('ERP item is not mapped to any catalog item.');
        return;
      }
      if (po.remainingPoQty <= 0) {
        _showSnack('No remaining PO quantity to receive.');
        return;
      }
      final qty = double.tryParse(_storeQtyController.text.trim());
      final rate = double.tryParse(_storeRateController.text.trim());
      if (qty == null || qty <= 0 || qty > po.remainingPoQty) {
        _showSnack(
          'Receive Qty must be > 0 and <= ${po.remainingPoQty}.',
        );
        return;
      }
      if (rate == null || rate < 0) {
        _showSnack('Rate must be >= 0.');
        return;
      }
      setState(() => _isSubmitting = true);
      try {
        await _invService.receiveStock(
          inDate: _inDate,
          vendorId: null,
          invoiceNo: null,
          transactionType: 'STORE',
          poNumber: _poNumberController.text.trim(),
          poLineNumber: _poLineController.text.trim(),
          items: [
            {
              'itemId': po.mappedItemId,
              'quantity': qty,
              'rate': rate,
              if (_storeExpiryDate != null) 'expiryDate': _storeExpiryDate,
            },
          ],
        );
        if (!mounted) return;
        Navigator.pop(context, true);
      } on ApiException catch (e) {
        _showSnack(e.message);
      } catch (e) {
        _showSnack(e.toString());
      } finally {
        if (mounted) setState(() => _isSubmitting = false);
      }
      return;
    }

    if (_vendorId == null) {
      _showSnack('Please select a vendor.');
      return;
    }

    final payloadItems = <Map<String, dynamic>>[];
    for (final line in _lines) {
      if (line.itemId == null) {
        _showSnack('Select an item for every line.');
        return;
      }
      final qty = double.tryParse(line.qtyController.text.trim());
      final rate = double.tryParse(line.rateController.text.trim());
      if (qty == null || qty <= 0) {
        _showSnack('Quantity must be > 0.');
        return;
      }
      if (rate == null || rate < 0) {
        _showSnack('Rate must be >= 0.');
        return;
      }
      payloadItems.add({
        'itemId': line.itemId,
        'quantity': qty,
        'rate': rate,
        if (line.expiryDate != null) 'expiryDate': line.expiryDate,
      });
    }

    setState(() => _isSubmitting = true);
    try {
      await _invService.receiveStock(
        inDate: _inDate,
        vendorId: _vendorId,
        invoiceNo: _invoiceController.text,
        transactionType: 'PURCHASE',
        items: payloadItems,
      );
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

  double _grandTotal() {
    if (_transactionType == 'STORE') {
      final qty = double.tryParse(_storeQtyController.text.trim()) ?? 0;
      final rate = double.tryParse(_storeRateController.text.trim()) ?? 0;
      return qty * rate;
    }
    double sum = 0;
    for (final line in _lines) {
      final qty = double.tryParse(line.qtyController.text.trim()) ?? 0;
      final rate = double.tryParse(line.rateController.text.trim()) ?? 0;
      sum += qty * rate;
    }
    return sum;
  }

  String _formatDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Receive Stock (IN)')),
      body: _isLoadingLookups
          ? const Center(child: CircularProgressIndicator())
          : _lookupError != null
              ? EmptyStateView(
                  icon: Icons.cloud_off_rounded,
                  title: 'Could not load lookups',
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
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Transaction Type',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: _TypeToggleButton(
                                    label: 'Purchase (Vendor)',
                                    icon: Icons.storefront_outlined,
                                    selected: _transactionType == 'PURCHASE',
                                    onTap: () => setState(
                                      () => _transactionType = 'PURCHASE',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _TypeToggleButton(
                                    label: 'Store (Baan PO)',
                                    icon: Icons.receipt_long_rounded,
                                    selected: _transactionType == 'STORE',
                                    onTap: () => setState(
                                      () => _transactionType = 'STORE',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (_transactionType == null)
                        const EmptyStateView(
                          icon: Icons.touch_app_rounded,
                          title: 'Select Transaction Type',
                          message:
                              'Select Purchase (Vendor) or Store (Baan PO) above to open the Stock IN form.',
                        )
                      else if (_transactionType == 'STORE') ...[
                        ..._buildStorePoSection(context),
                      ] else ...[
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            children: [
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: const Text('Receipt Date'),
                                subtitle: Text(_inDate),
                                trailing: const Icon(
                                  Icons.calendar_today_rounded,
                                ),
                                onTap: () => _pickDate(
                                  initial: _inDate,
                                  onSelected: (v) =>
                                      setState(() => _inDate = v),
                                ),
                              ),
                              const SizedBox(height: 8),
                              DropdownButtonFormField<int>(
                                initialValue: _vendors.any(
                                  (v) => v.id == _vendorId,
                                )
                                    ? _vendorId
                                    : null,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  labelText: 'Vendor',
                                ),
                                items: _vendors
                                    .map(
                                      (v) => DropdownMenuItem(
                                        value: v.id,
                                        child: Text(
                                          '${v.vendorCode} — ${v.vendorName}',
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) =>
                                    setState(() => _vendorId = v),
                                validator: (v) =>
                                    v == null ? 'Select a vendor' : null,
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _invoiceController,
                                decoration: const InputDecoration(
                                  labelText: 'Invoice Number (optional)',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      ..._lines.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final line = entry.value;
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      'Batch Line ${idx + 1}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const Spacer(),
                                    if (_lines.length > 1)
                                      IconButton(
                                        onPressed: () {
                                          setState(() {
                                            final removed =
                                                _lines.removeAt(idx);
                                            removed.dispose();
                                          });
                                        },
                                        icon: const Icon(
                                          Icons.delete_outline_rounded,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                DropdownButtonFormField<int>(
                                  initialValue: _items.any(
                                    (it) => it.id == line.itemId,
                                  )
                                      ? line.itemId
                                      : null,
                                  isExpanded: true,
                                  decoration: const InputDecoration(
                                    labelText: 'Item',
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
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextFormField(
                                        controller: line.qtyController,
                                        keyboardType: const TextInputType
                                            .numberWithOptions(decimal: true),
                                        inputFormatters: [
                                          FilteringTextInputFormatter.allow(
                                            RegExp(r'[0-9.]'),
                                          ),
                                        ],
                                        decoration: const InputDecoration(
                                          labelText: 'Qty IN',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: TextFormField(
                                        controller: line.rateController,
                                        keyboardType: const TextInputType
                                            .numberWithOptions(decimal: true),
                                        inputFormatters: [
                                          FilteringTextInputFormatter.allow(
                                            RegExp(r'[0-9.]'),
                                          ),
                                        ],
                                        decoration: const InputDecoration(
                                          labelText: 'Rate (₹)',
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: const Text('Expiry Date (optional)'),
                                  subtitle: Text(line.expiryDate ?? 'None'),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (line.expiryDate != null)
                                        IconButton(
                                          icon: const Icon(Icons.clear),
                                          onPressed: () => setState(
                                            () => line.expiryDate = null,
                                          ),
                                        ),
                                      const Icon(
                                        Icons.calendar_today_rounded,
                                      ),
                                    ],
                                  ),
                                  onTap: () => _pickDate(
                                    initial: line.expiryDate,
                                    onSelected: (v) =>
                                        setState(() => line.expiryDate = v),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                      OutlinedButton.icon(
                        onPressed: () =>
                            setState(() => _lines.add(_ReceiveLine())),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add Another Batch Line'),
                      ),
                      const SizedBox(height: 14),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          child: Row(
                            children: [
                              Text(
                                'Grand Total',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const Spacer(),
                              Text(
                                '₹ ${_grandTotal().toStringAsFixed(2)}',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      FilledButton(
                        onPressed: _isSubmitting ? null : _submit,
                        child: _isSubmitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Receive Stock'),
                      ),
                      ],
                    ],
                  ),
                ),
    );
  }

  List<Widget> _buildStorePoSection(BuildContext context) {
    final theme = Theme.of(context);
    final po = _storePo;
    final canSubmitPo =
        po != null && po.mapped && po.mappedItemId != null && po.remainingPoQty > 0;

    return [
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Receipt Date'),
                subtitle: Text(_inDate),
                trailing: const Icon(Icons.calendar_today_rounded),
                onTap: () => _pickDate(
                  initial: _inDate,
                  onSelected: (v) => setState(() => _inDate = v),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      controller: _poNumberController,
                      decoration: const InputDecoration(
                        labelText: 'PO Number *',
                        hintText: 'e.g., PO-10023',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _poLineController,
                      decoration: const InputDecoration(
                        labelText: 'PO Line *',
                        hintText: 'e.g., 10',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                onPressed: _isLookingUpPo ? null : _lookupStorePo,
                icon: _isLookingUpPo
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.search_rounded),
                label: Text(_isLookingUpPo ? 'Looking up PO...' : 'Lookup PO'),
              ),
              if (_poLookupError != null) ...[
                const SizedBox(height: 10),
                Text(
                  _poLookupError!,
                  style: const TextStyle(
                    color: AppTheme.dangerRed,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      if (po != null) ...[
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Baan PO Details',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text('ERP Item: ${po.erpItemCode} — ${po.erpItemDesc}'),
                Text('Vendor: ${po.vendor ?? '—'}'),
                Text(
                  'PO Qty: ${po.poQty}  •  Received: ${po.alreadyReceivedQty}  •  Remaining: ${po.remainingPoQty}',
                  style: const TextStyle(fontFeatures: AppTheme.tabularFigures),
                ),
                Text(
                  'Unit Price: ₹${po.price.toStringAsFixed(2)}',
                  style: const TextStyle(fontFeatures: AppTheme.tabularFigures),
                ),
                const SizedBox(height: 8),
                if (po.mapped)
                  Text(
                    'Mapped Catalog Item: ${po.mappedItemCode ?? ''} — ${po.mappedItemName ?? ''}',
                    style: const TextStyle(
                      color: AppTheme.successGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                if (!po.mapped || po.remainingPoQty <= 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      po.message.isNotEmpty
                          ? po.message
                          : (!po.mapped
                              ? 'ERP item is not mapped in Item Master.'
                              : 'No remaining PO quantity to receive.'),
                      style: const TextStyle(
                        color: AppTheme.dangerRed,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (canSubmitPo) ...[
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _storeQtyController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'Receive Qty *',
                          ),
                          validator: (v) {
                            final q = double.tryParse((v ?? '').trim());
                            if (q == null || q <= 0) return 'Qty > 0';
                            if (q > po.remainingPoQty) {
                              return 'Max ${po.remainingPoQty}';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _storeRateController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'Rate (₹) *',
                          ),
                          validator: (v) {
                            final r = double.tryParse((v ?? '').trim());
                            if (r == null || r < 0) return '>= 0';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Expiry Date (optional)'),
                    subtitle: Text(_storeExpiryDate ?? 'No expiry'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_storeExpiryDate != null)
                          IconButton(
                            onPressed: () =>
                                setState(() => _storeExpiryDate = null),
                            icon: const Icon(Icons.clear_rounded),
                          ),
                        const Icon(Icons.event_rounded),
                      ],
                    ),
                    onTap: () => _pickDate(
                      initial: _storeExpiryDate,
                      onSelected: (v) => setState(() => _storeExpiryDate = v),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              child: Row(
                children: [
                  Text(
                    'Grand Total',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '₹ ${_grandTotal().toStringAsFixed(2)}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: _isSubmitting ? null : _submit,
            child: _isSubmitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Receive Store PO Stock'),
          ),
        ],
      ],
    ];
  }
}

class _TypeToggleButton extends StatelessWidget {
  const _TypeToggleButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? AppTheme.brandPrimary.withValues(alpha: 0.14)
              : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppTheme.brandPrimary : const Color(0xFFCBD5E1),
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? AppTheme.brandPrimary : const Color(0xFF475569),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: selected
                      ? AppTheme.brandPrimary
                      : const Color(0xFF0F172A),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
