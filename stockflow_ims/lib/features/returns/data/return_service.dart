import '../../../core/config/api_config.dart';
import '../../../core/models/api_response.dart';
import '../../../core/network/api_client.dart';
import '../models/return_models.dart';

/// Client for Material Returns endpoints in request-service.
class ReturnService {
  ReturnService(this._apiClient);

  final ApiClient _apiClient;

  Future<PageResult<MaterialReturn>> getReturns({
    String status = '',
    int page = 0,
    int size = 20,
  }) {
    return _apiClient.get<PageResult<MaterialReturn>>(
      '${ApiConfig.requestServiceUrl}/material-returns',
      queryParams: {
        'page': '$page',
        'size': '$size',
        if (status.isNotEmpty && status != 'ALL') 'status': status,
      },
      parser: (raw) => PageResult.fromJson(
        raw as Map<String, dynamic>,
        MaterialReturn.fromJson,
      ),
      fallbackError: 'Failed to load material returns',
    );
  }

  Future<Map<String, int>> getReturnCounts() {
    return _apiClient.get<Map<String, int>>(
      '${ApiConfig.requestServiceUrl}/material-returns/counts',
      parser: (raw) {
        if (raw is! Map) return const {'ALL': 0};
        return raw.map(
          (k, v) => MapEntry(k.toString(), (v as num?)?.toInt() ?? 0),
        );
      },
      fallbackError: 'Failed to load return counts',
    );
  }

  Future<List<EligibleReturnItem>> getEligibleReturnItems() {
    return _apiClient.get<List<EligibleReturnItem>>(
      '${ApiConfig.requestServiceUrl}/material-returns/eligible-items',
      parser: (raw) {
        if (raw is! List) return const [];
        return raw
            .whereType<Map<String, dynamic>>()
            .map(EligibleReturnItem.fromJson)
            .toList();
      },
      fallbackError: 'Failed to load eligible return items',
    );
  }

  Future<MaterialReturn> getReturnById(int returnId) {
    return _apiClient.get<MaterialReturn>(
      '${ApiConfig.requestServiceUrl}/material-returns/$returnId',
      parser: (raw) => MaterialReturn.fromJson(raw as Map<String, dynamic>),
      fallbackError: 'Failed to load return details',
    );
  }

  Future<MaterialReturn> createReturn(Map<String, dynamic> payload) {
    return _apiClient.post<MaterialReturn>(
      '${ApiConfig.requestServiceUrl}/material-returns',
      body: payload,
      parser: (raw) => MaterialReturn.fromJson(raw as Map<String, dynamic>),
      fallbackError: 'Failed to save material return',
    );
  }

  Future<MaterialReturn> updateReturnStatus(int returnId, String status) {
    return _apiClient.patch<MaterialReturn>(
      '${ApiConfig.requestServiceUrl}/material-returns/$returnId/status',
      queryParams: {'status': status},
      parser: (raw) => MaterialReturn.fromJson(raw as Map<String, dynamic>),
      fallbackError: 'Failed to update return status',
    );
  }
}
