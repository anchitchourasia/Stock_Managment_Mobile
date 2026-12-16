import '../../../core/config/api_config.dart';
import '../../../core/models/api_response.dart';
import '../../../core/network/api_client.dart';
import '../models/dashboard_models.dart';

/// Fetches role-scoped Dashboard aggregations from audit-service and inventory-service.
class DashboardService {
  DashboardService(this._apiClient);

  final ApiClient _apiClient;

  Future<DashboardSummary> getSummary() {
    return _apiClient.get<DashboardSummary>(
      '${ApiConfig.auditServiceUrl}/dashboard/summary',
      parser: (raw) => DashboardSummary.fromJson(raw as Map<String, dynamic>),
      fallbackError: 'Failed to load dashboard summary',
    );
  }

  Future<DashboardAnalytics> getAnalytics() {
    return _apiClient.get<DashboardAnalytics>(
      '${ApiConfig.auditServiceUrl}/dashboard/analytics',
      parser: (raw) =>
          DashboardAnalytics.fromJson(raw as Map<String, dynamic>),
      fallbackError: 'Failed to load dashboard analytics',
    );
  }

  Future<PageResult<StockLedgerRow>> getStockLedger({
    int page = 0,
    int size = 8,
  }) {
    return _apiClient.get<PageResult<StockLedgerRow>>(
      '${ApiConfig.inventoryServiceUrl}/stock/ledger',
      queryParams: {'page': '$page', 'size': '$size'},
      parser: (raw) => PageResult.fromJson(
        raw as Map<String, dynamic>,
        StockLedgerRow.fromJson,
      ),
      fallbackError: 'Failed to load stock ledger',
    );
  }

  Future<List<ExpiringBatch>> getExpiringStock({int days = 30}) {
    return _apiClient.get<List<ExpiringBatch>>(
      '${ApiConfig.inventoryServiceUrl}/stock/expiring',
      queryParams: {'days': '$days'},
      parser: (raw) {
        if (raw is! List) return const [];
        return raw
            .whereType<Map<String, dynamic>>()
            .map(ExpiringBatch.fromJson)
            .toList();
      },
      fallbackError: 'Failed to load expiring stock',
    );
  }

  /// Loads all dashboard widgets in parallel.
  /// Department-scoped users skip warehouse ledger & expiry endpoints.
  Future<DashboardBundle> loadBundle({required bool deptScopedOnly}) async {
    final emptyLedger = const PageResult<StockLedgerRow>(
      content: [],
      page: 0,
      size: 8,
      totalElements: 0,
      totalPages: 0,
      last: true,
    );

    final summaryFuture = getSummary();
    final analyticsFuture = getAnalytics();
    final ledgerFuture = deptScopedOnly
        ? Future.value(emptyLedger)
        : getStockLedger().catchError((_) => emptyLedger);
    final expiringFuture = deptScopedOnly
        ? Future.value(const <ExpiringBatch>[])
        : getExpiringStock().catchError((_) => const <ExpiringBatch>[]);

    final results = await Future.wait<Object>([
      summaryFuture,
      analyticsFuture,
      ledgerFuture,
      expiringFuture,
    ]);

    return DashboardBundle(
      summary: results[0] as DashboardSummary,
      analytics: results[1] as DashboardAnalytics,
      ledger: results[2] as PageResult<StockLedgerRow>,
      expiring: results[3] as List<ExpiringBatch>,
    );
  }
}
