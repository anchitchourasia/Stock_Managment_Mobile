import '../../../core/config/api_config.dart';
import '../../../core/models/api_response.dart';
import '../../../core/network/api_client.dart';
import '../models/inventory_models.dart';

/// Client for inventory-service (:8080/inventory-service) Stock IN & Stock OUT (FIFO).
class InventoryOpsService {
  InventoryOpsService(this._apiClient);

  final ApiClient _apiClient;

  Future<PageResult<StockInRecord>> getStockIn({int page = 0, int size = 20}) {
    return _apiClient.get<PageResult<StockInRecord>>(
      '${ApiConfig.inventoryServiceUrl}/stock-in',
      queryParams: {'page': '$page', 'size': '$size'},
      parser: (raw) => PageResult.fromJson(
        raw as Map<String, dynamic>,
        StockInRecord.fromJson,
      ),
      fallbackError: 'Failed to load Stock IN records',
    );
  }

  Future<List<StockInRecord>> receiveStock({
    required String inDate,
    int? vendorId,
    String? invoiceNo,
    String transactionType = 'PURCHASE',
    String? poNumber,
    String? poLineNumber,
    required List<Map<String, dynamic>> items,
  }) {
    return _apiClient.post<List<StockInRecord>>(
      '${ApiConfig.inventoryServiceUrl}/stock-in',
      body: {
        'inDate': inDate,
        'vendorId': vendorId,
        'transactionType': transactionType,
        if (poNumber != null && poNumber.trim().isNotEmpty)
          'poNumber': poNumber.trim(),
        if (poLineNumber != null && poLineNumber.trim().isNotEmpty)
          'poLineNumber': poLineNumber.trim(),
        if (invoiceNo != null && invoiceNo.trim().isNotEmpty)
          'invoiceNo': invoiceNo.trim(),
        'items': items,
      },
      parser: (raw) {
        if (raw is List) {
          return raw
              .whereType<Map<String, dynamic>>()
              .map(StockInRecord.fromJson)
              .toList();
        }
        if (raw is Map<String, dynamic>) {
          return [StockInRecord.fromJson(raw)];
        }
        return const [];
      },
      fallbackError: 'Failed to receive stock',
    );
  }

  Future<StockInRecord> markQrPrinted(int stockInId) {
    return _apiClient.patch<StockInRecord>(
      '${ApiConfig.inventoryServiceUrl}/stock-in/$stockInId/qr-printed',
      parser: (raw) => StockInRecord.fromJson(raw as Map<String, dynamic>),
      fallbackError: 'Failed to mark QR as printed',
    );
  }

  Future<StorePoLookup> lookupStorePo({
    required String poNo,
    required String lineNo,
  }) {
    return _apiClient.get<StorePoLookup>(
      '${ApiConfig.inventoryServiceUrl}/stock-in/store-po/lookup',
      queryParams: {
        'poNo': poNo.trim(),
        'lineNo': lineNo.trim(),
      },
      parser: (raw) => StorePoLookup.fromJson(raw as Map<String, dynamic>),
      fallbackError: 'Failed to lookup Store PO',
    );
  }

  Future<void> reconcileExpired() {
    return _apiClient.post<void>(
      '${ApiConfig.inventoryServiceUrl}/stock-in/reconcile-expired',
      body: const <String, dynamic>{},
      parser: (_) {},
      fallbackError: 'Failed to reconcile expired batches',
    );
  }

  Future<List<StockInRecord>> getAvailableBatches(int itemId) {
    return _apiClient.get<List<StockInRecord>>(
      '${ApiConfig.inventoryServiceUrl}/stock-in/available',
      queryParams: {'itemId': '$itemId'},
      parser: (raw) {
        if (raw is! List) return const [];
        return raw
            .whereType<Map<String, dynamic>>()
            .map(StockInRecord.fromJson)
            .toList();
      },
      fallbackError: 'Failed to load available FIFO batches',
    );
  }

  Future<PageResult<StockOutRecord>> getStockOut({int page = 0, int size = 20}) {
    return _apiClient.get<PageResult<StockOutRecord>>(
      '${ApiConfig.inventoryServiceUrl}/stock-out',
      queryParams: {'page': '$page', 'size': '$size'},
      parser: (raw) => PageResult.fromJson(
        raw as Map<String, dynamic>,
        StockOutRecord.fromJson,
      ),
      fallbackError: 'Failed to load Stock OUT records',
    );
  }

  Future<List<StockOutRecord>> issueStock({
    required String outDate,
    required int requestId,
    required List<Map<String, dynamic>> items,
  }) {
    return _apiClient.post<List<StockOutRecord>>(
      '${ApiConfig.inventoryServiceUrl}/stock-out',
      body: {
        'outDate': outDate,
        'requestId': requestId,
        'items': items,
      },
      parser: (raw) {
        if (raw is List) {
          return raw
              .whereType<Map<String, dynamic>>()
              .map(StockOutRecord.fromJson)
              .toList();
        }
        if (raw is Map<String, dynamic>) {
          return [StockOutRecord.fromJson(raw)];
        }
        return const [];
      },
      fallbackError: 'Failed to issue stock',
    );
  }

  Future<List<VendorLookup>> getVendors() {
    return _apiClient.get<List<VendorLookup>>(
      '${ApiConfig.catalogServiceUrl}/vendors',
      queryParams: const {'activeOnly': 'true'},
      parser: (raw) {
        if (raw is! List) return const [];
        return raw
            .whereType<Map<String, dynamic>>()
            .map(VendorLookup.fromJson)
            .toList();
      },
      fallbackError: 'Failed to load vendors',
    );
  }
}
