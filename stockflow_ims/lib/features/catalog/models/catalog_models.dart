// Models for catalog-service (Item Master, Categories, Sub-Categories, Units, Vendors).

class CategoryItem {
  const CategoryItem({
    required this.id,
    required this.name,
    required this.active,
  });

  final int id;
  final String name;
  final bool active;

  factory CategoryItem.fromJson(Map<String, dynamic> json) {
    return CategoryItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      active: json['active'] != false,
    );
  }
}

class SubCategoryItem {
  const SubCategoryItem({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.active,
  });

  final int id;
  final int categoryId;
  final String name;
  final bool active;

  factory SubCategoryItem.fromJson(Map<String, dynamic> json) {
    return SubCategoryItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      categoryId: (json['categoryId'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      active: json['active'] != false,
    );
  }
}

class UnitItem {
  const UnitItem({
    required this.id,
    required this.unitCode,
    required this.unitName,
    this.description,
    required this.status,
  });

  final int id;
  final String unitCode;
  final String unitName;
  final String? description;
  final String status;

  factory UnitItem.fromJson(Map<String, dynamic> json) {
    return UnitItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      unitCode: json['unitCode']?.toString() ?? '',
      unitName: json['unitName']?.toString() ?? '',
      description: json['description']?.toString(),
      status: json['status']?.toString() ?? 'ACTIVE',
    );
  }
}

class CatalogVendorItem {
  const CatalogVendorItem({
    required this.id,
    required this.vendorCode,
    required this.vendorName,
    this.contactPerson,
    this.phone,
    this.email,
    this.gstNumber,
    required this.status,
  });

  final int id;
  final String vendorCode;
  final String vendorName;
  final String? contactPerson;
  final String? phone;
  final String? email;
  final String? gstNumber;
  final String status;

  factory CatalogVendorItem.fromJson(Map<String, dynamic> json) {
    return CatalogVendorItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      vendorCode: json['vendorCode']?.toString() ?? '',
      vendorName: json['vendorName']?.toString() ?? '',
      contactPerson: json['contactPerson']?.toString(),
      phone: json['phone']?.toString(),
      email: json['email']?.toString(),
      gstNumber: json['gstNumber']?.toString(),
      status: json['status']?.toString() ?? 'ACTIVE',
    );
  }
}

class CatalogItem {
  const CatalogItem({
    required this.id,
    required this.itemCode,
    required this.itemName,
    this.subCategoryId,
    required this.unitId,
    this.vendorId,
    this.barcodeQrValue,
    this.erpItemCode,
    required this.minStockLevel,
    this.autoApproveMaxQty,
    this.costPrice,
    this.lastPurchasePrice,
    this.quantity,
    required this.blockedForIssue,
    required this.active,
    required this.createdAt,
    required this.updatedAt,
    required this.version,
  });

  final int id;
  final String itemCode;
  final String itemName;
  final int? subCategoryId;
  final int unitId;
  final String? vendorId;
  final String? barcodeQrValue;
  final String? erpItemCode;
  final int minStockLevel;
  final int? autoApproveMaxQty;
  final double? costPrice;
  final double? lastPurchasePrice;
  final int? quantity;
  final bool blockedForIssue;
  final bool active;
  final String createdAt;
  final String updatedAt;
  final int version;

  bool get isLowStock =>
      quantity != null && minStockLevel > 0 && quantity! <= minStockLevel;

  factory CatalogItem.fromJson(Map<String, dynamic> json) {
    return CatalogItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      itemCode: json['itemCode']?.toString() ?? '',
      itemName: json['itemName']?.toString() ?? '',
      subCategoryId: (json['subCategoryId'] as num?)?.toInt(),
      unitId: (json['unitId'] as num?)?.toInt() ?? 0,
      vendorId: json['vendorId']?.toString(),
      barcodeQrValue: json['barcodeQrValue']?.toString(),
      erpItemCode: json['erpItemCode']?.toString(),
      minStockLevel: (json['minStockLevel'] as num?)?.toInt() ?? 0,
      autoApproveMaxQty: (json['autoApproveMaxQty'] as num?)?.toInt(),
      costPrice: (json['costPrice'] as num?)?.toDouble(),
      lastPurchasePrice: (json['lastPurchasePrice'] as num?)?.toDouble(),
      quantity: (json['quantity'] as num?)?.toInt(),
      blockedForIssue: json['blockedForIssue'] == true,
      active: json['active'] != false,
      createdAt: json['createdAt']?.toString() ?? '',
      updatedAt: json['updatedAt']?.toString() ?? '',
      version: (json['version'] as num?)?.toInt() ?? 0,
    );
  }
}
