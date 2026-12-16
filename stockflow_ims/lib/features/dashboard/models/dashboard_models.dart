import '../../../core/models/api_response.dart';

class CategoryValuationItem {
  const CategoryValuationItem({
    required this.name,
    required this.value,
    required this.percent,
  });

  final String name;
  final double value;
  final double percent;

  factory CategoryValuationItem.fromJson(Map<String, dynamic> json) {
    return CategoryValuationItem(
      name: (json['name'] ?? 'Uncategorized').toString(),
      value: (json['value'] as num?)?.toDouble() ?? 0,
      percent: (json['percent'] as num?)?.toDouble() ?? 0,
    );
  }
}

class TopUsedItem {
  const TopUsedItem({
    required this.itemId,
    required this.itemCode,
    required this.itemName,
    required this.quantity,
  });

  final int itemId;
  final String itemCode;
  final String itemName;
  final double quantity;

  factory TopUsedItem.fromJson(Map<String, dynamic> json) {
    return TopUsedItem(
      itemId: (json['itemId'] as num?)?.toInt() ?? 0,
      itemCode: (json['itemCode'] ?? '').toString(),
      itemName: (json['itemName'] ?? '').toString(),
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
    );
  }
}

class LowStockItem {
  const LowStockItem({
    required this.itemId,
    required this.itemCode,
    required this.itemName,
    required this.quantity,
    required this.minStockLevel,
  });

  final int itemId;
  final String itemCode;
  final String itemName;
  final double quantity;
  final double minStockLevel;

  factory LowStockItem.fromJson(Map<String, dynamic> json) {
    return LowStockItem(
      itemId: (json['itemId'] as num?)?.toInt() ?? 0,
      itemCode: (json['itemCode'] ?? '').toString(),
      itemName: (json['itemName'] ?? '').toString(),
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
      minStockLevel: (json['minStockLevel'] as num?)?.toDouble() ?? 0,
    );
  }
}

class AuditLogItem {
  const AuditLogItem({
    required this.auditId,
    required this.userId,
    required this.actionType,
    required this.tableName,
    required this.recordId,
    required this.actionDate,
  });

  final int auditId;
  final int? userId;
  final String actionType;
  final String tableName;
  final int? recordId;
  final String actionDate;

  factory AuditLogItem.fromJson(Map<String, dynamic> json) {
    return AuditLogItem(
      auditId: (json['auditId'] as num?)?.toInt() ?? 0,
      userId: (json['userId'] as num?)?.toInt(),
      actionType: (json['actionType'] ?? '').toString(),
      tableName: (json['tableName'] ?? '').toString(),
      recordId: (json['recordId'] as num?)?.toInt(),
      actionDate: (json['actionDate'] ?? '').toString(),
    );
  }
}

class DashboardSummary {
  const DashboardSummary({
    required this.totalInventoryValue,
    required this.totalStockItems,
    required this.lowStockCount,
    required this.pendingApprovalsCount,
    required this.categoryValuation,
    required this.topUsedItems,
    required this.lowStockItems,
    required this.recentActivity,
  });

  final double totalInventoryValue;
  final int totalStockItems;
  final int lowStockCount;
  final int pendingApprovalsCount;
  final List<CategoryValuationItem> categoryValuation;
  final List<TopUsedItem> topUsedItems;
  final List<LowStockItem> lowStockItems;
  final List<AuditLogItem> recentActivity;

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    return DashboardSummary(
      totalInventoryValue:
          (json['totalInventoryValue'] as num?)?.toDouble() ?? 0,
      totalStockItems: (json['totalStockItems'] as num?)?.toInt() ?? 0,
      lowStockCount: (json['lowStockCount'] as num?)?.toInt() ?? 0,
      pendingApprovalsCount:
          (json['pendingApprovalsCount'] as num?)?.toInt() ?? 0,
      categoryValuation: _parseList(
        json['categoryValuation'],
        CategoryValuationItem.fromJson,
      ),
      topUsedItems: _parseList(json['topUsedItems'], TopUsedItem.fromJson),
      lowStockItems: _parseList(json['lowStockItems'], LowStockItem.fromJson),
      recentActivity: _parseList(json['recentActivity'], AuditLogItem.fromJson),
    );
  }
}

class CategoryConsumption {
  const CategoryConsumption({
    required this.name,
    required this.quantity,
    required this.value,
  });

  final String name;
  final double quantity;
  final double value;

  factory CategoryConsumption.fromJson(Map<String, dynamic> json) {
    return CategoryConsumption(
      name: (json['name'] ?? 'Uncategorized').toString(),
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
      value: (json['value'] as num?)?.toDouble() ?? 0,
    );
  }
}

class DepartmentConsumption {
  const DepartmentConsumption({
    required this.departmentId,
    required this.departmentName,
    required this.quantity,
    required this.value,
  });

  final int departmentId;
  final String departmentName;
  final double quantity;
  final double value;

  factory DepartmentConsumption.fromJson(Map<String, dynamic> json) {
    return DepartmentConsumption(
      departmentId: (json['departmentId'] as num?)?.toInt() ?? 0,
      departmentName: (json['departmentName'] ?? '').toString(),
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
      value: (json['value'] as num?)?.toDouble() ?? 0,
    );
  }
}

class MonthlyUsageItem {
  const MonthlyUsageItem({
    required this.month,
    required this.inQty,
    required this.outQty,
    required this.outValue,
  });

  final String month;
  final double inQty;
  final double outQty;
  final double outValue;

  factory MonthlyUsageItem.fromJson(Map<String, dynamic> json) {
    return MonthlyUsageItem(
      month: (json['month'] ?? '').toString(),
      inQty: (json['inQty'] as num?)?.toDouble() ?? 0,
      outQty: (json['outQty'] as num?)?.toDouble() ?? 0,
      outValue: (json['outValue'] as num?)?.toDouble() ?? 0,
    );
  }
}

class DashboardAnalytics {
  const DashboardAnalytics({
    required this.categoryConsumption,
    required this.departmentConsumption,
    this.monthlyUsage = const [],
  });

  final List<CategoryConsumption> categoryConsumption;
  final List<DepartmentConsumption> departmentConsumption;
  final List<MonthlyUsageItem> monthlyUsage;

  factory DashboardAnalytics.fromJson(Map<String, dynamic> json) {
    return DashboardAnalytics(
      categoryConsumption: _parseList(
        json['categoryConsumption'],
        CategoryConsumption.fromJson,
      ),
      departmentConsumption: _parseList(
        json['departmentConsumption'],
        DepartmentConsumption.fromJson,
      ),
      monthlyUsage: _parseList(
        json['monthlyUsage'],
        MonthlyUsageItem.fromJson,
      ),
    );
  }
}

class StockLedgerRow {
  const StockLedgerRow({
    required this.itemId,
    required this.itemCode,
    required this.itemName,
    required this.totalIn,
    required this.totalOut,
    this.expiredQty,
    required this.closingStock,
    required this.minStockLevel,
    required this.blockedForIssue,
    required this.status,
  });

  final int itemId;
  final String itemCode;
  final String itemName;
  final double totalIn;
  final double totalOut;
  final double? expiredQty;
  final double closingStock;
  final double minStockLevel;
  final bool blockedForIssue;
  final String status;

  factory StockLedgerRow.fromJson(Map<String, dynamic> json) {
    return StockLedgerRow(
      itemId: (json['itemId'] as num?)?.toInt() ?? 0,
      itemCode: (json['itemCode'] ?? '').toString(),
      itemName: (json['itemName'] ?? '').toString(),
      totalIn: (json['totalIn'] as num?)?.toDouble() ?? 0,
      totalOut: (json['totalOut'] as num?)?.toDouble() ?? 0,
      expiredQty: (json['expiredQty'] as num?)?.toDouble(),
      closingStock: (json['closingStock'] as num?)?.toDouble() ?? 0,
      minStockLevel: (json['minStockLevel'] as num?)?.toDouble() ?? 0,
      blockedForIssue: json['blockedForIssue'] == true,
      status: (json['status'] ?? 'IN_STOCK').toString(),
    );
  }
}

class ExpiringBatch {
  const ExpiringBatch({
    required this.stockInId,
    required this.itemCode,
    required this.itemName,
    required this.remainingQty,
    required this.expiryDate,
  });

  final int stockInId;
  final String itemCode;
  final String itemName;
  final double remainingQty;
  final String expiryDate;

  factory ExpiringBatch.fromJson(Map<String, dynamic> json) {
    return ExpiringBatch(
      stockInId: (json['stockInId'] as num?)?.toInt() ?? 0,
      itemCode: (json['itemCode'] ?? '').toString(),
      itemName: (json['itemName'] ?? '').toString(),
      remainingQty: (json['remainingQty'] as num?)?.toDouble() ?? 0,
      expiryDate: (json['expiryDate'] ?? '').toString(),
    );
  }
}

class DashboardBundle {
  const DashboardBundle({
    required this.summary,
    required this.analytics,
    required this.ledger,
    required this.expiring,
  });

  final DashboardSummary summary;
  final DashboardAnalytics analytics;
  final PageResult<StockLedgerRow> ledger;
  final List<ExpiringBatch> expiring;
}

List<T> _parseList<T>(
  Object? raw,
  T Function(Map<String, dynamic> json) mapper,
) {
  if (raw is! List) return const [];
  return raw.whereType<Map<String, dynamic>>().map(mapper).toList();
}
