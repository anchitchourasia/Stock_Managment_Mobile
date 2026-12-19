import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/auth/auth_store.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/empty_state_view.dart';
import 'data/catalog_service.dart';
import 'models/catalog_models.dart';

/// Create or Edit Item Master record with inline Category & Sub-Category creation.
class CatalogItemFormScreen extends StatefulWidget {
  const CatalogItemFormScreen({
    super.key,
    required this.authStore,
    this.existingItem,
  });

  final AuthStore authStore;
  final CatalogItem? existingItem;

  @override
  State<CatalogItemFormScreen> createState() => _CatalogItemFormScreenState();
}

class _CatalogItemFormScreenState extends State<CatalogItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final CatalogService _service;

  final _nameController = TextEditingController();
  final _barcodeController = TextEditingController();
  final _erpItemCodeController = TextEditingController();
  final _minStockController = TextEditingController(text: '5');
  final _autoApproveController = TextEditingController();
  final _costPriceController = TextEditingController();
  final _openingQtyController = TextEditingController();

  List<CategoryItem> _categories = const [];
  List<SubCategoryItem> _subCategories = const [];
  List<UnitItem> _units = const [];
  List<CatalogVendorItem> _vendors = const [];

  int? _selectedCategoryId;
  int? _selectedSubCategoryId;
  int? _selectedUnitId;
  String? _selectedVendorId;

  bool _isLoadingLookups = true;
  bool _isSubmitting = false;
  bool _hasConflict = false;
  CatalogItem? _currentItem;
  String? _lookupError;
  String? _submitError;

  bool get _isEdit => _currentItem != null;

  @override
  void initState() {
    super.initState();
    _service = CatalogService(widget.authStore.apiClient);
    _currentItem = widget.existingItem;
    if (_currentItem != null) {
      _applyItemFields(_currentItem!);
    }
    _loadLookups();
  }

  void _applyItemFields(CatalogItem item) {
    _nameController.text = item.itemName;
    _barcodeController.text = item.barcodeQrValue ?? '';
    _erpItemCodeController.text = item.erpItemCode ?? '';
    _minStockController.text = item.minStockLevel.toString();
    _autoApproveController.text =
        item.autoApproveMaxQty != null ? item.autoApproveMaxQty.toString() : '';
    _costPriceController.text =
        item.costPrice != null ? item.costPrice!.toStringAsFixed(2) : '';
    _selectedSubCategoryId = item.subCategoryId;
    _selectedUnitId = item.unitId;
    _selectedVendorId = item.vendorId;
  }

  Future<void> _refreshLatestItem() async {
    final current = _currentItem;
    if (current == null) return;
    setState(() {
      _isSubmitting = true;
      _submitError = null;
      _hasConflict = false;
    });
    try {
      final latest = await _service.getItemById(current.id);
      if (!mounted) return;
      final matchSub = _subCategories.where((s) => s.id == latest.subCategoryId);
      setState(() {
        _currentItem = latest;
        _applyItemFields(latest);
        if (matchSub.isNotEmpty) {
          _selectedCategoryId = matchSub.first.categoryId;
        }
        _isSubmitting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Refreshed ${latest.itemCode} (v${latest.version}).')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _submitError = e.toString();
        _isSubmitting = false;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _barcodeController.dispose();
    _erpItemCodeController.dispose();
    _minStockController.dispose();
    _autoApproveController.dispose();
    _costPriceController.dispose();
    _openingQtyController.dispose();
    super.dispose();
  }

  Future<void> _loadLookups() async {
    setState(() {
      _isLoadingLookups = true;
      _lookupError = null;
    });
    try {
      final results = await Future.wait([
        _service.getCategories(),
        _service.getSubCategories(),
        _service.getUnits(),
        _service.getVendors(),
      ]);
      if (!mounted) return;
      final categories = results[0] as List<CategoryItem>;
      final subCategories = results[1] as List<SubCategoryItem>;
      final units = results[2] as List<UnitItem>;
      final vendors = results[3] as List<CatalogVendorItem>;

      int? resolvedCatId = _selectedCategoryId;
      if (resolvedCatId == null && _selectedSubCategoryId != null) {
        final match = subCategories.where((s) => s.id == _selectedSubCategoryId);
        if (match.isNotEmpty) {
          resolvedCatId = match.first.categoryId;
        }
      }

      setState(() {
        _categories = categories;
        _subCategories = subCategories;
        _units = units;
        _vendors = vendors;
        _selectedCategoryId = resolvedCatId;
        _selectedUnitId ??= units.isNotEmpty ? units.first.id : null;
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

  List<SubCategoryItem> get _filteredSubCategories {
    if (_selectedCategoryId == null) return _subCategories;
    return _subCategories
        .where((s) => s.categoryId == _selectedCategoryId)
        .toList();
  }

  Future<void> _addCategoryDialog() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New Category'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Category Name',
            hintText: 'e.g., Electrical, Stationery',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final text = controller.text.trim();
              if (text.isNotEmpty) Navigator.pop(ctx, text);
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
    Future<void>.delayed(const Duration(milliseconds: 400), controller.dispose);
    if (name == null || name.isEmpty) return;

    try {
      final created = await _service.createCategory(name);
      if (!mounted) return;
      setState(() {
        _categories = [..._categories, created];
        _selectedCategoryId = created.id;
        _selectedSubCategoryId = null;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Future<void> _addSubCategoryDialog() async {
    final catId = _selectedCategoryId;
    if (catId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a Category first.')),
      );
      return;
    }
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New Sub-Category'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Sub-Category Name',
            hintText: 'e.g., Cables, Toner Cartridges',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final text = controller.text.trim();
              if (text.isNotEmpty) Navigator.pop(ctx, text);
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
    Future<void>.delayed(const Duration(milliseconds: 400), controller.dispose);
    if (name == null || name.isEmpty) return;

    try {
      final created = await _service.createSubCategory(catId, name);
      if (!mounted) return;
      setState(() {
        _subCategories = [..._subCategories, created];
        _selectedSubCategoryId = created.id;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    if (_selectedUnitId == null) {
      setState(() => _submitError = 'Please select a Unit.');
      return;
    }

    final minStock = int.tryParse(_minStockController.text.trim()) ?? 0;
    final autoApprove = int.tryParse(_autoApproveController.text.trim());
    final costPrice = double.tryParse(_costPriceController.text.trim());
    final openingQty = int.tryParse(_openingQtyController.text.trim());
    final barcode = _barcodeController.text.trim();
    final erpCode = _erpItemCodeController.text.trim();

    final payload = <String, dynamic>{
      'itemName': _nameController.text.trim(),
      'subCategoryId': _selectedSubCategoryId,
      'unitId': _selectedUnitId,
      'vendorId': _selectedVendorId,
      'barcodeQrValue': barcode.isEmpty ? null : barcode,
      'erpItemCode': erpCode.isEmpty ? null : erpCode,
      'minStockLevel': minStock,
      'autoApproveMaxQty': ?autoApprove,
      'costPrice': costPrice,
      if (!_isEdit && openingQty != null) 'quantity': openingQty,
      if (_isEdit) 'version': _currentItem!.version,
    };

    setState(() {
      _isSubmitting = true;
      _submitError = null;
      _hasConflict = false;
    });

    try {
      if (_isEdit) {
        await _service.updateItem(_currentItem!.id, payload);
      } else {
        await _service.createItem(payload);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEdit ? 'Item updated.' : 'Item created.'),
        ),
      );
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _hasConflict = e.statusCode == 409;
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
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Item' : 'New Catalog Item'),
      ),
      body: _isLoadingLookups
          ? const Center(child: CircularProgressIndicator())
          : _lookupError != null
              ? EmptyStateView(
                  icon: Icons.cloud_off_rounded,
                  title: 'Unable to load catalog lookups',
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
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _submitError!,
                                  style: TextStyle(color: scheme.onErrorContainer),
                                ),
                                if (_hasConflict && _isEdit) ...[
                                  const SizedBox(height: 8),
                                  FilledButton.tonalIcon(
                                    onPressed: _isSubmitting
                                        ? null
                                        : _refreshLatestItem,
                                    icon: const Icon(Icons.refresh_rounded, size: 18),
                                    label: const Text('Refresh Item'),
                                  ),
                                ],
                              ],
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
                                  'Basic Details',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (_isEdit) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    'Code: ${_currentItem!.itemCode} • v${_currentItem!.version}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                      fontFeatures: AppTheme.tabularFigures,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _nameController,
                                  textCapitalization: TextCapitalization.words,
                                  decoration: const InputDecoration(
                                    labelText: 'Item Name *',
                                    hintText: 'e.g., A4 Copier Paper 80gsm',
                                  ),
                                  validator: (v) =>
                                      (v == null || v.trim().isEmpty)
                                          ? 'Item Name is required'
                                          : null,
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: DropdownButtonFormField<int?>(
                                        initialValue: _selectedCategoryId,
                                        isExpanded: true,
                                        decoration: const InputDecoration(
                                          labelText: 'Category',
                                        ),
                                        items: [
                                          const DropdownMenuItem<int?>(
                                            value: null,
                                            child: Text('All / None'),
                                          ),
                                          ..._categories.map(
                                            (c) => DropdownMenuItem<int?>(
                                              value: c.id,
                                              child: Text(c.name),
                                            ),
                                          ),
                                        ],
                                        onChanged: (val) {
                                          setState(() {
                                            _selectedCategoryId = val;
                                            if (_selectedSubCategoryId !=
                                                null) {
                                              final stillValid =
                                                  _filteredSubCategories.any(
                                                (s) =>
                                                    s.id ==
                                                    _selectedSubCategoryId,
                                              );
                                              if (!stillValid) {
                                                _selectedSubCategoryId = null;
                                              }
                                            }
                                          });
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    IconButton.filledTonal(
                                      tooltip: 'New Category',
                                      onPressed: _addCategoryDialog,
                                      icon: const Icon(Icons.add_rounded),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: DropdownButtonFormField<int?>(
                                        initialValue: _selectedSubCategoryId,
                                        isExpanded: true,
                                        decoration: const InputDecoration(
                                          labelText: 'Sub-Category',
                                        ),
                                        items: [
                                          const DropdownMenuItem<int?>(
                                            value: null,
                                            child: Text('None'),
                                          ),
                                          ..._filteredSubCategories.map(
                                            (s) => DropdownMenuItem<int?>(
                                              value: s.id,
                                              child: Text(s.name),
                                            ),
                                          ),
                                        ],
                                        onChanged: (val) => setState(
                                          () => _selectedSubCategoryId = val,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    IconButton.filledTonal(
                                      tooltip: 'New Sub-Category',
                                      onPressed: _addSubCategoryDialog,
                                      icon: const Icon(Icons.add_rounded),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                DropdownButtonFormField<int>(
                                  initialValue: _selectedUnitId,
                                  isExpanded: true,
                                  decoration: const InputDecoration(
                                    labelText: 'Unit of Measure *',
                                  ),
                                  items: _units
                                      .map(
                                        (u) => DropdownMenuItem<int>(
                                          value: u.id,
                                          child: Text(
                                            '${u.unitCode} — ${u.unitName}',
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (val) =>
                                      setState(() => _selectedUnitId = val),
                                  validator: (v) =>
                                      v == null ? 'Unit is required' : null,
                                ),
                                const SizedBox(height: 12),
                                DropdownButtonFormField<String?>(
                                  initialValue: _selectedVendorId,
                                  isExpanded: true,
                                  decoration: const InputDecoration(
                                    labelText: 'Preferred Vendor (Optional)',
                                  ),
                                  items: [
                                    const DropdownMenuItem<String?>(
                                      value: null,
                                      child: Text('No preferred vendor'),
                                    ),
                                    ..._vendors.map(
                                      (v) => DropdownMenuItem<String?>(
                                        value: v.id.toString(),
                                        child: Text(
                                          '${v.vendorName} (${v.vendorCode})',
                                        ),
                                      ),
                                    ),
                                  ],
                                  onChanged: (val) =>
                                      setState(() => _selectedVendorId = val),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Stock & Pricing Controls',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextFormField(
                                        controller: _minStockController,
                                        keyboardType: TextInputType.number,
                                        inputFormatters: [
                                          FilteringTextInputFormatter
                                              .digitsOnly,
                                        ],
                                        decoration: const InputDecoration(
                                          labelText: 'Min Stock Level *',
                                        ),
                                        validator: (v) {
                                          final n = int.tryParse(v ?? '');
                                          if (n == null || n < 0) {
                                            return 'Enter >= 0';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: TextFormField(
                                        controller: _autoApproveController,
                                        keyboardType: TextInputType.number,
                                        inputFormatters: [
                                          FilteringTextInputFormatter
                                              .digitsOnly,
                                        ],
                                        decoration: const InputDecoration(
                                          labelText: 'Auto-Approve Max',
                                          hintText: 'Optional',
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextFormField(
                                        controller: _costPriceController,
                                        keyboardType: const TextInputType
                                            .numberWithOptions(decimal: true),
                                        decoration: const InputDecoration(
                                          labelText: 'Cost Price (₹)',
                                          hintText: '0.00',
                                        ),
                                      ),
                                    ),
                                    if (!_isEdit) ...[
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: TextFormField(
                                          controller: _openingQtyController,
                                          keyboardType: TextInputType.number,
                                          inputFormatters: [
                                            FilteringTextInputFormatter
                                                .digitsOnly,
                                          ],
                                          decoration: const InputDecoration(
                                            labelText: 'Opening Qty',
                                            hintText: 'Optional',
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _barcodeController,
                                  decoration: const InputDecoration(
                                    labelText: 'Barcode / QR Value (Optional)',
                                    prefixIcon: Icon(Icons.qr_code_2_rounded),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _erpItemCodeController,
                                  textCapitalization:
                                      TextCapitalization.characters,
                                  decoration: const InputDecoration(
                                    labelText: 'ERP Item Code (Optional)',
                                    hintText: 'e.g., ERP-1001',
                                    prefixIcon: Icon(Icons.tag_rounded),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        FilledButton.icon(
                          onPressed: _isSubmitting ? null : _submit,
                          icon: _isSubmitting
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.save_rounded),
                          label: Text(
                            _isSubmitting
                                ? 'Saving...'
                                : (_isEdit ? 'Update Item' : 'Create Item'),
                          ),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }
}
