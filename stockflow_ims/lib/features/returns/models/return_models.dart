// Models for Material Returns (request-service).

class ReturnItemView {
  const ReturnItemView({
    this.returnItemId,
    required this.stockId,
    required this.batchId,
    required this.returnQty,
    required this.acceptedQty,
    this.remarks,
  });

  final int? returnItemId;
  final int stockId;
  final int batchId;
  final int returnQty;
  final int acceptedQty;
  final String? remarks;

  factory ReturnItemView.fromJson(Map<String, dynamic> json) {
    return ReturnItemView(
      returnItemId: (json['returnItemId'] as num?)?.toInt(),
      stockId: (json['stockId'] as num?)?.toInt() ?? 0,
      batchId: (json['batchId'] as num?)?.toInt() ?? 0,
      returnQty: (json['returnQty'] as num?)?.toInt() ?? 0,
      acceptedQty: (json['acceptedQty'] as num?)?.toInt() ?? 0,
      remarks: json['remarks']?.toString(),
    );
  }
}

class MaterialReturn {
  const MaterialReturn({
    required this.returnId,
    required this.returnNumber,
    required this.returnDate,
    required this.returnType,
    this.departmentId,
    required this.status,
    this.reason,
    required this.createdBy,
    required this.createdAt,
    required this.items,
  });

  final int returnId;
  final String returnNumber;
  final String returnDate;
  final String returnType;
  final int? departmentId;
  final String status;
  final String? reason;
  final int createdBy;
  final String createdAt;
  final List<ReturnItemView> items;

  factory MaterialReturn.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return MaterialReturn(
      returnId: (json['returnId'] as num?)?.toInt() ?? 0,
      returnNumber: json['returnNumber']?.toString() ?? '',
      returnDate: json['returnDate']?.toString() ?? '',
      returnType: json['returnType']?.toString() ?? 'DEPARTMENT_RETURN',
      departmentId: (json['departmentId'] as num?)?.toInt(),
      status: json['status']?.toString() ?? 'DRAFT',
      reason: json['reason']?.toString(),
      createdBy: (json['createdBy'] as num?)?.toInt() ?? 0,
      createdAt: json['createdAt']?.toString() ?? '',
      items: rawItems is List
          ? rawItems
              .whereType<Map<String, dynamic>>()
              .map(ReturnItemView.fromJson)
              .toList()
          : const [],
    );
  }
}

class EligibleReturnItem {
  const EligibleReturnItem({
    required this.itemId,
    required this.itemCode,
    required this.itemName,
    required this.batchId,
    required this.batchQrCode,
    required this.issuedQty,
    required this.alreadyReturnedQty,
    required this.returnableQty,
  });

  final int itemId;
  final String itemCode;
  final String itemName;
  final int batchId;
  final String batchQrCode;
  final int issuedQty;
  final int alreadyReturnedQty;
  final int returnableQty;

  factory EligibleReturnItem.fromJson(Map<String, dynamic> json) {
    return EligibleReturnItem(
      itemId: (json['itemId'] as num?)?.toInt() ?? 0,
      itemCode: json['itemCode']?.toString() ?? '',
      itemName: json['itemName']?.toString() ?? '',
      batchId: (json['batchId'] as num?)?.toInt() ?? 0,
      batchQrCode: json['batchQrCode']?.toString() ?? '',
      issuedQty: (json['issuedQty'] as num?)?.toInt() ?? 0,
      alreadyReturnedQty: (json['alreadyReturnedQty'] as num?)?.toInt() ?? 0,
      returnableQty: (json['returnableQty'] as num?)?.toInt() ?? 0,
    );
  }
}
