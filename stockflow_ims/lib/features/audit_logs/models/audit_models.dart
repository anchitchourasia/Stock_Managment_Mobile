// Models for audit-service (/audit-service/api/v1/audit-logs).

class AuditLogEntry {
  const AuditLogEntry({
    required this.auditId,
    this.userId,
    required this.actionType,
    required this.tableName,
    this.recordId,
    required this.actionDate,
    this.oldValue,
    this.newValue,
  });

  final int auditId;
  final int? userId;
  final String actionType;
  final String tableName;
  final int? recordId;
  final String actionDate;
  final String? oldValue;
  final String? newValue;

  bool get hasDiff =>
      (oldValue != null && oldValue!.trim().isNotEmpty) ||
      (newValue != null && newValue!.trim().isNotEmpty);

  factory AuditLogEntry.fromJson(Map<String, dynamic> json) {
    return AuditLogEntry(
      auditId: (json['auditId'] as num?)?.toInt() ?? 0,
      userId: (json['userId'] as num?)?.toInt(),
      actionType: (json['actionType'] ?? '').toString(),
      tableName: (json['tableName'] ?? '').toString(),
      recordId: (json['recordId'] as num?)?.toInt(),
      actionDate: (json['actionDate'] ?? '').toString(),
      oldValue: json['oldValue']?.toString(),
      newValue: json['newValue']?.toString(),
    );
  }
}
