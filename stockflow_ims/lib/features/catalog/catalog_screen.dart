import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/auth/auth_store.dart';
import '../../core/models/api_response.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/confirm_action_sheet.dart';
import '../../shared/widgets/empty_state_view.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/liquid_glass_bar.dart';
import '../../shared/widgets/status_badge.dart';
import '../../shared/widgets/status_filter_dropdown.dart';
import '../../shared/widgets/stockflow_loading_skeleton.dart';
import 'catalog_item_form_screen.dart';
import 'data/catalog_service.dart';
import 'models/catalog_models.dart';

/// Item Master (/inventory) screen replicating web filters, SpotlightTabs,
/// Detail & QR preview sheet, CSV export, and ConfirmActionSheet block/unblock.
class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key, required this.authStore});

  final AuthStore authStore;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  static const List<String> _filters = [
    'ALL',
    'ACTIVE',
    'INACTIVE',
    'BLOCKED',
    'LOW_STOCK',
    'OUT_OF_STOCK',
  ];

  late final CatalogService _service;
  final _searchController = TextEditingController();
  Timer? _debounce;

  List<CatalogItem> _items = const [];
  List<CategoryItem> _categories = const [];
  List<SubCategoryItem> _subCategories = const [];
  List<UnitItem> _units = const [];
  Map<int, String> _categoryNames = const {};
  Map<int, SubCategoryItem> _subCategoryById = const {};
  Map<int, String> _unitCodes = const {};
  Map<String, String> _vendorNames = const {};

  String _selectedFilter = 'ALL';
  int? _selectedCategoryId;
  int? _selectedSubCategoryId;
  int? _selectedUnitId;
  bool _inStockOnly = false;

  int _page = 0;
  bool _isLast = true;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _service = CatalogService(widget.authStore.apiClient);
    _loadInitial();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadInitial() async {
    setState(() {
      _isLoading = true;
      _error = null;
      _page = 0;
    });

    try {
      final results = await Future.wait([
        _service.getItems(q: _searchController.text, page: 0, size: 20),
        _service.getCategories().catchError((_) => <CategoryItem>[]),
        _service.getSubCategories().catchError((_) => <SubCategoryItem>[]),
        _service.getUnits().catchError((_) => <UnitItem>[]),
        _service.getVendors().catchError((_) => <CatalogVendorItem>[]),
      ]);
      if (!mounted) return;

      final pageRes = results[0] as PageResult<CatalogItem>;
      final categories = results[1] as List<CategoryItem>;
      final subCats = results[2] as List<SubCategoryItem>;
      final units = results[3] as List<UnitItem>;
      final vendors = results[4] as List<CatalogVendorItem>;

      setState(() {
        _items = pageRes.content;
        _isLast = pageRes.last;
        _categories = categories;
        _subCategories = subCats;
        _units = units;
        _categoryNames = {for (final c in categories) c.id: c.name};
        _subCategoryById = {for (final s in subCats) s.id: s};
        _unitCodes = {for (final u in units) u.id: u.unitCode};
        _vendorNames = {for (final v in vendors) v.id.toString(): v.vendorName};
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
      final res = await _service.getItems(
        q: _searchController.text,
        page: nextPage,
        size: 20,
      );
      if (!mounted) return;
      setState(() {
        _page = nextPage;
        _items = [..._items, ...res.content];
        _isLast = res.last;
        _isLoadingMore = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoadingMore = false);
    }
  }

  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _loadInitial);
  }

  int _countForFilter(String filter) {
    return _items.where((i) => _matchesStatus(i, filter)).length;
  }

  bool _matchesStatus(CatalogItem i, String filter) {
    switch (filter) {
      case 'ACTIVE':
        return !i.blockedForIssue && i.active;
      case 'INACTIVE':
        return !i.active;
      case 'BLOCKED':
        return i.blockedForIssue;
      case 'LOW_STOCK':
        return i.isLowStock;
      case 'OUT_OF_STOCK':
        return (i.quantity ?? 0) <= 0;
      default:
        return true;
    }
  }

  int get _extraFilterCount {
    int count = 0;
    if (_selectedCategoryId != null) count++;
    if (_selectedSubCategoryId != null) count++;
    if (_selectedUnitId != null) count++;
    if (_inStockOnly) count++;
    return count;
  }

  List<CatalogItem> get _filteredItems {
    return _items.where((i) {
      if (!_matchesStatus(i, _selectedFilter)) return false;
      if (_selectedCategoryId != null) {
        final sub =
            i.subCategoryId != null ? _subCategoryById[i.subCategoryId] : null;
        if (sub == null || sub.categoryId != _selectedCategoryId) return false;
      }
      if (_selectedSubCategoryId != null &&
          i.subCategoryId != _selectedSubCategoryId) {
        return false;
      }
      if (_selectedUnitId != null && i.unitId != _selectedUnitId) {
        return false;
      }
      if (_inStockOnly && (i.quantity ?? 0) <= 0) {
        return false;
      }
      return true;
    }).toList();
  }

  Future<void> _copyCsv(List<CatalogItem> rows) async {
    final buf = StringBuffer(
      'Item Code,Item Name,Category,Sub-Category,Unit,Quantity,Min Stock,Cost Price,Last Purchase Price,Status\n',
    );
    for (final item in rows) {
      final sub = item.subCategoryId != null
          ? _subCategoryById[item.subCategoryId]
          : null;
      final catName = sub != null ? (_categoryNames[sub.categoryId] ?? '') : '';
      final subName = sub?.name ?? '';
      final unit = _unitCodes[item.unitId] ?? '';
      final status = item.blockedForIssue
          ? 'BLOCKED'
          : (item.quantity ?? 0) <= 0
              ? 'OUT_OF_STOCK'
              : item.isLowStock
                  ? 'LOW_STOCK'
                  : (item.active ? 'ACTIVE' : 'INACTIVE');
      final safeName = '"${item.itemName.replaceAll('"', '""')}"';
      buf.writeln(
        '${item.itemCode},$safeName,$catName,$subName,$unit,${item.quantity ?? 0},${item.minStockLevel},${item.costPrice ?? ''},${item.lastPurchasePrice ?? ''},$status',
      );
    }
    await Clipboard.setData(ClipboardData(text: buf.toString()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied ${rows.length} item(s) to CSV.')),
    );
  }

  void _openFiltersSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) {
        int? catId = _selectedCategoryId;
        int? subId = _selectedSubCategoryId;
        int? unitId = _selectedUnitId;
        bool inStock = _inStockOnly;

        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final filteredSubs = catId == null
                ? _subCategories
                : _subCategories.where((s) => s.categoryId == catId).toList();
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Filter Catalog',
                    style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<int?>(
                    initialValue: catId,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: [
                      const DropdownMenuItem<int?>(
                        value: null,
                        child: Text('All Categories'),
                      ),
                      ..._categories.map(
                        (c) => DropdownMenuItem<int?>(
                          value: c.id,
                          child: Text(c.name),
                        ),
                      ),
                    ],
                    onChanged: (val) {
                      setSheetState(() {
                        catId = val;
                        if (subId != null &&
                            !filteredSubs.any((s) => s.id == subId)) {
                          subId = null;
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<int?>(
                    initialValue: subId,
                    isExpanded: true,
                    decoration:
                        const InputDecoration(labelText: 'Sub-Category'),
                    items: [
                      const DropdownMenuItem<int?>(
                        value: null,
                        child: Text('All Sub-Categories'),
                      ),
                      ...filteredSubs.map(
                        (s) => DropdownMenuItem<int?>(
                          value: s.id,
                          child: Text(s.name),
                        ),
                      ),
                    ],
                    onChanged: (val) => setSheetState(() => subId = val),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<int?>(
                    initialValue: unitId,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Unit'),
                    items: [
                      const DropdownMenuItem<int?>(
                        value: null,
                        child: Text('All Units'),
                      ),
                      ..._units.map(
                        (u) => DropdownMenuItem<int?>(
                          value: u.id,
                          child: Text('${u.unitName} (${u.unitCode})'),
                        ),
                      ),
                    ],
                    onChanged: (val) => setSheetState(() => unitId = val),
                  ),
                  const SizedBox(height: 6),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('In Stock Only'),
                    value: inStock,
                    onChanged: (v) => setSheetState(() => inStock = v),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setState(() {
                              _selectedCategoryId = null;
                              _selectedSubCategoryId = null;
                              _selectedUnitId = null;
                              _inStockOnly = false;
                            });
                            Navigator.pop(ctx);
                          },
                          child: const Text('Reset'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            setState(() {
                              _selectedCategoryId = catId;
                              _selectedSubCategoryId = subId;
                              _selectedUnitId = unitId;
                              _inStockOnly = inStock;
                            });
                            Navigator.pop(ctx);
                          },
                          child: const Text('Apply'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showItemDetailSheet(CatalogItem item) {
    final sub =
        item.subCategoryId != null ? _subCategoryById[item.subCategoryId] : null;
    final catName = sub != null ? _categoryNames[sub.categoryId] : null;
    final unitCode = _unitCodes[item.unitId] ?? 'UNIT';
    final vendorName =
        item.vendorId != null ? _vendorNames[item.vendorId] : null;
    final qrValue = (item.barcodeQrValue?.isNotEmpty == true)
        ? item.barcodeQrValue!
        : item.itemCode;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        final scheme = theme.colorScheme;
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.itemName,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${item.itemCode} • v${item.version}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontFeatures: AppTheme.tabularFigures,
                          ),
                        ),
                      ],
                    ),
                  ),
                  StatusBadge(
                    status: item.blockedForIssue
                        ? 'BLOCKED'
                        : item.isLowStock
                            ? 'LOW_STOCK'
                            : 'IN_STOCK',
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.topRight,
                    radius: 1.4,
                    colors: [
                      AppTheme.brandPrimary.withValues(alpha: 0.12),
                      scheme.surfaceContainerLow,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: scheme.outlineVariant.withValues(alpha: 0.55),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.black12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: _ItemQrMatrix(value: qrValue),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Barcode / QR Identifier',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 2),
                          SelectableText(
                            qrValue,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontFeatures: AppTheme.tabularFigures,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Copy QR Value',
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: qrValue));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Copied "$qrValue"')),
                        );
                      },
                      icon: const Icon(Icons.copy_rounded, size: 18),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _DetailRow('Category', catName ?? '—'),
              _DetailRow('Sub-Category', sub?.name ?? '—'),
              if (item.erpItemCode != null && item.erpItemCode!.isNotEmpty)
                _DetailRow('ERP Item Code', item.erpItemCode!),
              _DetailRow('Unit', unitCode),
              _DetailRow('Stock Qty', '${item.quantity ?? 0} $unitCode'),
              _DetailRow('Min Stock Level', '${item.minStockLevel} $unitCode'),
              if (item.costPrice != null)
                _DetailRow(
                  'Standard Cost',
                  '₹${item.costPrice!.toStringAsFixed(2)}',
                ),
              if (item.lastPurchasePrice != null)
                _DetailRow(
                  'Last Purchase',
                  '₹${item.lastPurchasePrice!.toStringAsFixed(2)}',
                ),
              if (vendorName != null) _DetailRow('Vendor', vendorName),
            ],
          ),
        );
      },
    );
  }

  Future<void> _toggleBlock(CatalogItem item) async {
    final nextBlocked = !item.blockedForIssue;
    final res = await showConfirmActionSheet(
      context,
      title: nextBlocked ? 'Block Item for Issue?' : 'Unblock Item?',
      message: nextBlocked
          ? 'Prevent "${item.itemName}" (${item.itemCode}) from being issued in Dispatch?'
          : 'Allow "${item.itemName}" (${item.itemCode}) to be issued again?',
      confirmLabel: nextBlocked ? 'Block' : 'Unblock',
      tone: nextBlocked ? ConfirmTone.warning : ConfirmTone.primary,
    );
    if (!res.confirmed) return;

    try {
      final updated = await _service.setBlocked(item.id, nextBlocked);
      if (!mounted) return;
      setState(() {
        _items = _items.map((i) => i.id == updated.id ? updated : i).toList();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            updated.blockedForIssue
                ? '${updated.itemCode} blocked for issue.'
                : '${updated.itemCode} unblocked.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Future<void> _openForm([CatalogItem? existing]) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CatalogItemFormScreen(
          authStore: widget.authStore,
          existingItem: existing,
        ),
      ),
    );
    if (changed == true) {
      _loadInitial();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = widget.authStore;
    final visible = _filteredItems;
    final extraFilters = _extraFilterCount;

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    onSubmitted: (_) => _loadInitial(),
                    decoration: InputDecoration(
                      hintText: 'Search code, name, or QR...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded),
                              onPressed: () {
                                _searchController.clear();
                                _loadInitial();
                              },
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Badge(
                  isLabelVisible: extraFilters > 0,
                  label: Text('$extraFilters'),
                  child: IconButton.filledTonal(
                    tooltip: 'Catalog Filters',
                    onPressed: _openFiltersSheet,
                    icon: const Icon(Icons.tune_rounded),
                  ),
                ),
                const SizedBox(width: 6),
                IconButton.filledTonal(
                  tooltip: 'Copy CSV',
                  onPressed: visible.isEmpty ? null : () => _copyCsv(visible),
                  icon: const Icon(Icons.copy_all_rounded),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: StatusFilterDropdown<String>(
              label: 'Stock Status Filter',
              selectedValue: _selectedFilter,
              onChanged: (val) => setState(() => _selectedFilter = val),
              items: _filters.map((f) {
                return StatusFilterOption<String>(
                  value: f,
                  label: f.replaceAll('_', ' '),
                  count: _countForFilter(f),
                  alertCount: f == 'LOW_STOCK' ||
                      f == 'OUT_OF_STOCK' ||
                      f == 'BLOCKED',
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const StockFlowListSkeleton()
                : _error != null
                    ? EmptyStateView(
                        icon: Icons.cloud_off_rounded,
                        title: 'Unable to load Item Master',
                        message: _error!,
                        actionLabel: 'Retry',
                        onAction: _loadInitial,
                      )
                    : visible.isEmpty
                        ? EmptyStateView(
                            icon: Icons.inventory_2_outlined,
                            title: 'No items found',
                            message: _searchController.text.isNotEmpty
                                ? 'No catalog items match "${_searchController.text}".'
                                : 'No items match the selected filters.',
                            actionLabel: 'Refresh',
                            onAction: _loadInitial,
                          )
                        : RefreshIndicator(
                            onRefresh: _loadInitial,
                            child: ListView.separated(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                              itemCount: visible.length + (_isLast ? 0 : 1),
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, idx) {
                                if (idx >= visible.length) {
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
                                final item = visible[idx];
                                return _CatalogItemCard(
                                  item: item,
                                  subCategoryName: item.subCategoryId != null
                                      ? _subCategoryById[item.subCategoryId]
                                          ?.name
                                      : null,
                                  unitCode: _unitCodes[item.unitId] ?? 'UNIT',
                                  vendorName: item.vendorId != null
                                      ? _vendorNames[item.vendorId]
                                      : null,
                                  canEdit: auth.canManageCatalog,
                                  canBlock: auth.canBlockItems,
                                  onTap: () => _showItemDetailSheet(item),
                                  onEdit: () => _openForm(item),
                                  onToggleBlock: () => _toggleBlock(item),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
      floatingActionButton: auth.canManageCatalog
          ? Padding(
              padding: EdgeInsets.only(bottom: LiquidGlassBarInset.of(context)),
              child: FloatingActionButton.extended(
                onPressed: () => _openForm(),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add Item'),
              ),
            )
          : null,
    );
  }
}

class _CatalogItemCard extends StatelessWidget {
  const _CatalogItemCard({
    required this.item,
    this.subCategoryName,
    required this.unitCode,
    this.vendorName,
    required this.canEdit,
    required this.canBlock,
    required this.onTap,
    required this.onEdit,
    required this.onToggleBlock,
  });

  final CatalogItem item;
  final String? subCategoryName;
  final String unitCode;
  final String? vendorName;
  final bool canEdit;
  final bool canBlock;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onToggleBlock;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final statusLabel = item.blockedForIssue
        ? 'BLOCKED'
        : (item.quantity ?? 0) <= 0
            ? 'OUT_OF_STOCK'
            : item.isLowStock
                ? 'LOW_STOCK'
                : 'IN_STOCK';

    final qty = item.quantity ?? 0;
    final minLvl = item.minStockLevel;
    final healthRatio = minLvl > 0
        ? (qty / (minLvl * 2)).clamp(0.0, 1.0)
        : (qty > 0 ? 1.0 : 0.0);
    final healthColor = item.blockedForIssue || qty <= 0
        ? AppTheme.dangerRed
        : item.isLowStock
            ? AppTheme.warningAmber
            : AppTheme.successGreen;

    return GlassCard(
      onTap: onTap,
      accentColor: healthColor,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.itemName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.brandPrimary.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            item.itemCode,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.brandPrimary,
                              fontFeatures: AppTheme.tabularFigures,
                            ),
                          ),
                        ),
                        if (item.erpItemCode != null &&
                            item.erpItemCode!.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.brandAccent.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'ERP: ${item.erpItemCode!}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.brandAccent,
                                fontFeatures: AppTheme.tabularFigures,
                              ),
                            ),
                          ),
                        if (subCategoryName != null)
                          Text(
                            subCategoryName!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusBadge(status: statusLabel),
            ],
          ),
          const SizedBox(height: 12),
          // 3-Column High-Contrast Stat Strip
          Row(
            children: [
              Expanded(
                child: _StatCell(
                  label: 'Available',
                  value: item.quantity != null
                      ? '${_fmtNum(item.quantity!)} $unitCode'
                      : '—',
                  valueColor: healthColor,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatCell(
                  label: 'Min Level',
                  value: _fmtNum(item.minStockLevel),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatCell(
                  label: 'Cost Price',
                  value: item.costPrice != null
                      ? '₹${item.costPrice!.toStringAsFixed(2)}'
                      : '—',
                ),
              ),
            ],
          ),
          if (item.quantity != null) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: healthRatio,
                minHeight: 7,
                backgroundColor: Colors.white.withValues(alpha: 0.10),
                valueColor: AlwaysStoppedAnimation<Color>(healthColor),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                Icons.qr_code_2_rounded,
                size: 16,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  vendorName != null ? vendorName! : 'Tap for QR & details',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              if (canBlock)
                TextButton.icon(
                  onPressed: onToggleBlock,
                  icon: Icon(
                    item.blockedForIssue
                        ? Icons.lock_open_rounded
                        : Icons.block_rounded,
                    size: 18,
                  ),
                  label: Text(
                    item.blockedForIssue ? 'Unblock' : 'Block',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              if (canEdit)
                TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text(
                    'Edit',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _fmtNum(num v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);
}

class _StatCell extends StatelessWidget {
  const _StatCell({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: valueColor ?? theme.colorScheme.onSurface,
              fontFeatures: AppTheme.tabularFigures,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: AppTheme.tabularFigures,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// High-contrast deterministic 21x21 QR-style matrix preview for item codes.
class _ItemQrMatrix extends StatelessWidget {
  const _ItemQrMatrix({required this.value});

  final String value;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ItemQrPainter(value: value),
      child: const SizedBox.expand(),
    );
  }
}

class _ItemQrPainter extends CustomPainter {
  const _ItemQrPainter({required this.value});

  final String value;

  @override
  void paint(Canvas canvas, Size size) {
    const grid = 21;
    final cell = size.width / grid;
    final paint = Paint()..color = const Color(0xFF0F172A);

    bool isFinder(int r, int c) {
      return (r < 7 && c < 7) ||
          (r < 7 && c >= grid - 7) ||
          (r >= grid - 7 && c < 7);
    }

    void drawFinder(int topR, int leftC) {
      canvas.drawRect(
        Rect.fromLTWH(leftC * cell, topR * cell, 7 * cell, 7 * cell),
        paint,
      );
      canvas.drawRect(
        Rect.fromLTWH((leftC + 1) * cell, (topR + 1) * cell, 5 * cell, 5 * cell),
        Paint()..color = Colors.white,
      );
      canvas.drawRect(
        Rect.fromLTWH((leftC + 2) * cell, (topR + 2) * cell, 3 * cell, 3 * cell),
        paint,
      );
    }

    drawFinder(0, 0);
    drawFinder(0, grid - 7);
    drawFinder(grid - 7, 0);

    var seed = 2166136261;
    for (final code in value.codeUnits) {
      seed ^= code;
      seed = (seed * 16777619) & 0xFFFFFFFF;
    }

    for (var r = 0; r < grid; r++) {
      for (var c = 0; c < grid; c++) {
        if (isFinder(r, c)) continue;
        final mix = ((seed ^ (r * 31 + c * 17)) * 2654435761) & 0xFFFFFFFF;
        if ((mix & 1) == 1) {
          canvas.drawRect(
            Rect.fromLTWH(c * cell, r * cell, cell * 0.96, cell * 0.96),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ItemQrPainter oldDelegate) =>
      oldDelegate.value != value;
}
