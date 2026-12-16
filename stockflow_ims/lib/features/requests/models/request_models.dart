class RequestSummary {
  const RequestSummary({
    required this.requestId,
    required this.requestDate,
    required this.departmentId,
    this.departmentName,
    required this.requestedBy,
    this.approvedBy,
    required this.status,
    this.purpose,
    required this.createdAt,
  });

  final int requestId;
  final String requestDate;
  final int departmentId;
  final String? departmentName;
  final int requestedBy;
  final int? approvedBy;
  final String status;
  final String? purpose;
  final String createdAt;

  factory RequestSummary.fromJson(Map<String, dynamic> json) {
    return RequestSummary(
      requestId: (json['requestId'] as num?)?.toInt() ?? 0,
      requestDate: (json['requestDate'] ?? '').toString(),
      departmentId: (json['departmentId'] as num?)?.toInt() ?? 0,
      departmentName: json['departmentName']?.toString(),
      requestedBy: (json['requestedBy'] as num?)?.toInt() ?? 0,
      approvedBy: (json['approvedBy'] as num?)?.toInt(),
      status: (json['status'] ?? '').toString(),
      purpose: json['purpose']?.toString(),
      createdAt: (json['createdAt'] ?? '').toString(),
    );
  }
}

class RequestItemView {
  const RequestItemView({
    required this.requestItemId,
    required this.stockId,
    this.batchId,
    required this.requestQty,
    required this.approvedQty,
    required this.issuedQty,
    this.remarks,
  });

  final int requestItemId;
  final int stockId;
  final int? batchId;
  final double requestQty;
  final double approvedQty;
  final double issuedQty;
  final String? remarks;

  factory RequestItemView.fromJson(Map<String, dynamic> json) {
    return RequestItemView(
      requestItemId: (json['requestItemId'] as num?)?.toInt() ?? 0,
      stockId: (json['stockId'] as num?)?.toInt() ?? 0,
      batchId: (json['batchId'] as num?)?.toInt(),
      requestQty: (json['requestQty'] as num?)?.toDouble() ?? 0,
      approvedQty: (json['approvedQty'] as num?)?.toDouble() ?? 0,
      issuedQty: (json['issuedQty'] as num?)?.toDouble() ?? 0,
      remarks: json['remarks']?.toString(),
    );
  }
}

class RequestHistoryView {
  const RequestHistoryView({
    required this.id,
    required this.action,
    required this.actionBy,
    this.actionByName,
    required this.actionAt,
    this.remark,
  });

  final int id;
  final String action;
  final int actionBy;
  final String? actionByName;
  final String actionAt;
  final String? remark;

  factory RequestHistoryView.fromJson(Map<String, dynamic> json) {
    return RequestHistoryView(
      id: (json['id'] as num?)?.toInt() ?? 0,
      action: (json['action'] ?? '').toString(),
      actionBy: (json['actionBy'] as num?)?.toInt() ?? 0,
      actionByName: json['actionByName']?.toString(),
      actionAt: (json['actionAt'] ?? '').toString(),
      remark: json['remark']?.toString(),
    );
  }
}

class RequestDetail extends RequestSummary {
  const RequestDetail({
    required super.requestId,
    required super.requestDate,
    required super.departmentId,
    super.departmentName,
    required super.requestedBy,
    super.approvedBy,
    required super.status,
    super.purpose,
    required super.createdAt,
    required this.version,
    required this.items,
    required this.history,
  });

  final int version;
  final List<RequestItemView> items;
  final List<RequestHistoryView> history;

  factory RequestDetail.fromJson(Map<String, dynamic> json) {
    final summary = RequestSummary.fromJson(json);
    final rawItems = json['items'];
    final rawHistory = json['history'];
    return RequestDetail(
      requestId: summary.requestId,
      requestDate: summary.requestDate,
      departmentId: summary.departmentId,
      departmentName: summary.departmentName,
      requestedBy: summary.requestedBy,
      approvedBy: summary.approvedBy,
      status: summary.status,
      purpose: summary.purpose,
      createdAt: summary.createdAt,
      version: (json['version'] as num?)?.toInt() ?? 0,
      items: rawItems is List
          ? rawItems
              .whereType<Map<String, dynamic>>()
              .map(RequestItemView.fromJson)
              .toList()
          : const [],
      history: rawHistory is List
          ? rawHistory
              .whereType<Map<String, dynamic>>()
              .map(RequestHistoryView.fromJson)
              .toList()
          : const [],
    );
  }
}

class CatalogLookupItem {
  const CatalogLookupItem({
    required this.id,
    required this.itemCode,
    required this.itemName,
    required this.blockedForIssue,
    required this.active,
  });

  final int id;
  final String itemCode;
  final String itemName;
  final bool blockedForIssue;
  final bool active;

  factory CatalogLookupItem.fromJson(Map<String, dynamic> json) {
    return CatalogLookupItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      itemCode: (json['itemCode'] ?? '').toString(),
      itemName: (json['itemName'] ?? '').toString(),
      blockedForIssue: json['blockedForIssue'] == true,
      active: json['active'] != false,
    );
  }
}

class DepartmentLookup {
  const DepartmentLookup({
    required this.id,
    required this.departmentCode,
    required this.departmentName,
  });

  final int id;
  final String departmentCode;
  final String departmentName;

  factory DepartmentLookup.fromJson(Map<String, dynamic> json) {
    return DepartmentLookup(
      id: (json['id'] as num?)?.toInt() ?? 0,
      departmentCode: (json['departmentCode'] ?? '').toString(),
      departmentName: (json['departmentName'] ?? '').toString(),
    );
  }
}
