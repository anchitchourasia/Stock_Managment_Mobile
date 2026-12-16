import '../../../core/config/api_config.dart';
import '../../../core/models/api_response.dart';
import '../../../core/network/api_client.dart';
import '../models/request_models.dart';

/// Client for request-service (:8080/request-service) and catalog lookups.
class RequestService {
  RequestService(this._apiClient);

  final ApiClient _apiClient;

  Future<PageResult<RequestSummary>> getRequests({
    String status = '',
    int page = 0,
    int size = 20,
  }) {
    final query = <String, String>{
      'page': '$page',
      'size': '$size',
      if (status.isNotEmpty && status != 'ALL') 'status': status,
    };
    return _apiClient.get<PageResult<RequestSummary>>(
      '${ApiConfig.requestServiceUrl}/material-requests',
      queryParams: query,
      parser: (raw) => PageResult.fromJson(
        raw as Map<String, dynamic>,
        RequestSummary.fromJson,
      ),
      fallbackError: 'Failed to load material requests',
    );
  }

  Future<Map<String, int>> getRequestCounts() {
    return _apiClient.get<Map<String, int>>(
      '${ApiConfig.requestServiceUrl}/material-requests/counts',
      parser: (raw) {
        if (raw is! Map) return const {'ALL': 0};
        return raw.map(
          (k, v) => MapEntry(k.toString(), (v as num?)?.toInt() ?? 0),
        );
      },
      fallbackError: 'Failed to load request counts',
    );
  }

  Future<RequestDetail> getRequestById(int requestId) {
    return _apiClient.get<RequestDetail>(
      '${ApiConfig.requestServiceUrl}/material-requests/$requestId',
      parser: (raw) => RequestDetail.fromJson(raw as Map<String, dynamic>),
      fallbackError: 'Failed to load request details',
    );
  }

  Future<RequestDetail> createRequest({
    int? departmentId,
    required String requestDate,
    String? purpose,
    required List<Map<String, dynamic>> items,
  }) {
    return _apiClient.post<RequestDetail>(
      '${ApiConfig.requestServiceUrl}/material-requests',
      body: {
        'departmentId': ?departmentId,
        'requestDate': requestDate,
        if (purpose != null && purpose.trim().isNotEmpty)
          'purpose': purpose.trim(),
        'items': items,
      },
      parser: (raw) => RequestDetail.fromJson(raw as Map<String, dynamic>),
      fallbackError: 'Failed to submit material request',
    );
  }

  Future<RequestDetail> resubmitRequest({
    required int requestId,
    int? departmentId,
    required String requestDate,
    String? purpose,
    required List<Map<String, dynamic>> items,
  }) {
    return _apiClient.put<RequestDetail>(
      '${ApiConfig.requestServiceUrl}/material-requests/$requestId',
      body: {
        'departmentId': ?departmentId,
        'requestDate': requestDate,
        if (purpose != null && purpose.trim().isNotEmpty)
          'purpose': purpose.trim(),
        'items': items,
      },
      parser: (raw) => RequestDetail.fromJson(raw as Map<String, dynamic>),
      fallbackError: 'Failed to resubmit request',
    );
  }

  Future<RequestDetail> hodApproveRequest({
    required int requestId,
    String? remark,
    required List<Map<String, dynamic>> items,
  }) {
    return _apiClient.post<RequestDetail>(
      '${ApiConfig.requestServiceUrl}/material-requests/$requestId/hod-approve',
      body: {
        if (remark != null && remark.trim().isNotEmpty) 'remark': remark.trim(),
        'items': items,
      },
      parser: (raw) => RequestDetail.fromJson(raw as Map<String, dynamic>),
      fallbackError: 'Failed to confirm HOD approval',
    );
  }

  Future<RequestDetail> approveRequest({
    required int requestId,
    String? remark,
    required List<Map<String, dynamic>> items,
  }) {
    return _apiClient.post<RequestDetail>(
      '${ApiConfig.requestServiceUrl}/material-requests/$requestId/approve',
      body: {
        if (remark != null && remark.trim().isNotEmpty) 'remark': remark.trim(),
        'items': items,
      },
      parser: (raw) => RequestDetail.fromJson(raw as Map<String, dynamic>),
      fallbackError: 'Failed to approve request',
    );
  }

  Future<RequestDetail> rejectRequest({
    required int requestId,
    required String reason,
  }) {
    return _apiClient.post<RequestDetail>(
      '${ApiConfig.requestServiceUrl}/material-requests/$requestId/reject',
      body: {'reason': reason.trim(), 'remark': reason.trim()},
      parser: (raw) => RequestDetail.fromJson(raw as Map<String, dynamic>),
      fallbackError: 'Failed to reject request',
    );
  }

  Future<RequestDetail> requestModification({
    required int requestId,
    required String remark,
  }) {
    return _apiClient.post<RequestDetail>(
      '${ApiConfig.requestServiceUrl}/material-requests/$requestId/request-modification',
      body: {'remark': remark.trim()},
      parser: (raw) => RequestDetail.fromJson(raw as Map<String, dynamic>),
      fallbackError: 'Failed to request modification',
    );
  }

  Future<RequestDetail> cancelRequest(int requestId) {
    return _apiClient.post<RequestDetail>(
      '${ApiConfig.requestServiceUrl}/material-requests/$requestId/cancel',
      body: const {},
      parser: (raw) => RequestDetail.fromJson(raw as Map<String, dynamic>),
      fallbackError: 'Failed to cancel request',
    );
  }

  Future<List<CatalogLookupItem>> getActiveItems({String query = ''}) async {
    final page = await _apiClient.get<PageResult<CatalogLookupItem>>(
      '${ApiConfig.catalogServiceUrl}/items',
      queryParams: {'q': query, 'page': '0', 'size': '100'},
      parser: (raw) => PageResult.fromJson(
        raw as Map<String, dynamic>,
        CatalogLookupItem.fromJson,
      ),
      fallbackError: 'Failed to load catalog items',
    );
    return page.content
        .where((it) => it.active && !it.blockedForIssue)
        .toList();
  }

  Future<List<DepartmentLookup>> getDepartments() {
    return _apiClient.get<List<DepartmentLookup>>(
      '${ApiConfig.catalogServiceUrl}/departments',
      queryParams: const {'activeOnly': 'true'},
      parser: (raw) {
        if (raw is! List) return const [];
        return raw
            .whereType<Map<String, dynamic>>()
            .map(DepartmentLookup.fromJson)
            .toList();
      },
      fallbackError: 'Failed to load departments',
    );
  }
}
