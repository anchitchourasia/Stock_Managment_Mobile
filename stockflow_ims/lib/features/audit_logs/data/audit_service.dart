import '../../../core/config/api_config.dart';
import '../../../core/models/api_response.dart';
import '../../../core/network/api_client.dart';
import '../models/audit_models.dart';

/// Client for audit-service (/audit-service/api/v1/audit-logs).
class AuditService {
  AuditService(this._apiClient);

  final ApiClient _apiClient;

  Future<PageResult<AuditLogEntry>> getAuditLogs({
    String? fromDate,
    String? toDate,
    String actionType = 'ALL',
    String tableName = 'ALL',
    String userId = '',
    String recordId = '',
    int page = 0,
    int size = 50,
  }) {
    final queryParams = <String, String>{
      'page': '$page',
      'size': '$size',
    };
    if (fromDate != null && fromDate.isNotEmpty) {
      queryParams['fromDate'] = fromDate;
    }
    if (toDate != null && toDate.isNotEmpty) {
      queryParams['toDate'] = toDate;
    }
    if (actionType.isNotEmpty && actionType != 'ALL') {
      queryParams['actionType'] = actionType;
    }
    if (tableName.isNotEmpty && tableName != 'ALL') {
      queryParams['tableName'] = tableName;
    }
    if (userId.trim().isNotEmpty) {
      queryParams['userId'] = userId.trim();
    }
    if (recordId.trim().isNotEmpty) {
      queryParams['recordId'] = recordId.trim();
    }

    return _apiClient.get<PageResult<AuditLogEntry>>(
      '${ApiConfig.auditServiceUrl}/audit-logs',
      queryParams: queryParams,
      parser: (raw) => PageResult.fromJson(
        raw as Map<String, dynamic>,
        AuditLogEntry.fromJson,
      ),
      fallbackError: 'Failed to load audit logs',
    );
  }
}
