class StockInRecord {
  const StockInRecord({
    required this.stockInId,
    required this.inDate,
    required this.itemId,
    required this.itemCode,
    required this.itemName,
    this.vendorId,
    required this.receivedBy,
    required this.quantityIn,
    required this.rate,
    required this.totalValue,
    required this.remainingQty,
    this.expiryDate,
    this.batchStatus,
    this.expiredQty = 0,
    this.transactionType,
    this.poNumber,
    this.poLineNumber,
    this.storeVendor,
    this.invoiceNo,
    required this.batchQrCode,
    required this.qrPrinted,
  });

  final int stockInId;
  final String inDate;
  final int itemId;
  final String itemCode;
  final String itemName;
  final int? vendorId;
  final int receivedBy;
  final double quantityIn;
  final double rate;
  final double totalValue;
  final double remainingQty;
  final String? expiryDate;
  final String? batchStatus;
  final double expiredQty;
  final String? transactionType;
  final String? poNumber;
  final String? poLineNumber;
  final String? storeVendor;
  final String? invoiceNo;
  final String batchQrCode;
  final bool qrPrinted;

  factory StockInRecord.fromJson(Map<String, dynamic> json) {
    return StockInRecord(
      stockInId: (json['stockInId'] as num?)?.toInt() ?? 0,
      inDate: (json['inDate'] ?? '').toString(),
      itemId: (json['itemId'] as num?)?.toInt() ?? 0,
      itemCode: (json['itemCode'] ?? '').toString(),
      itemName: (json['itemName'] ?? '').toString(),
      vendorId: (json['vendorId'] as num?)?.toInt(),
      receivedBy: (json['receivedBy'] as num?)?.toInt() ?? 0,
      quantityIn: (json['quantityIn'] as num?)?.toDouble() ?? 0,
      rate: (json['rate'] as num?)?.toDouble() ?? 0,
      totalValue: (json['totalValue'] as num?)?.toDouble() ?? 0,
      remainingQty: (json['remainingQty'] as num?)?.toDouble() ?? 0,
      expiryDate: json['expiryDate']?.toString(),
      batchStatus: json['batchStatus']?.toString(),
      expiredQty: (json['expiredQty'] as num?)?.toDouble() ?? 0,
      transactionType: json['transactionType']?.toString(),
      poNumber: json['poNumber']?.toString(),
      poLineNumber: json['poLineNumber']?.toString(),
      storeVendor: json['storeVendor']?.toString(),
      invoiceNo: json['invoiceNo']?.toString(),
      batchQrCode: (json['batchQrCode'] ?? '').toString(),
      qrPrinted: json['qrPrinted'] == true,
    );
  }
}

class StorePoLookup {
  const StorePoLookup({
    required this.poNo,
    required this.lineNo,
    required this.erpItemCode,
    required this.erpItemDesc,
    this.vendor,
    required this.poQty,
    required this.alreadyReceivedQty,
    required this.remainingPoQty,
    required this.price,
    required this.mapped,
    this.mappedItemId,
    this.mappedItemCode,
    this.mappedItemName,
    required this.message,
  });

  final String poNo;
  final String lineNo;
  final String erpItemCode;
  final String erpItemDesc;
  final String? vendor;
  final double poQty;
  final double alreadyReceivedQty;
  final double remainingPoQty;
  final double price;
  final bool mapped;
  final int? mappedItemId;
  final String? mappedItemCode;
  final String? mappedItemName;
  final String message;

  factory StorePoLookup.fromJson(Map<String, dynamic> json) {
    return StorePoLookup(
      poNo: (json['poNo'] ?? '').toString(),
      lineNo: (json['lineNo'] ?? '').toString(),
      erpItemCode: (json['erpItemCode'] ?? '').toString(),
      erpItemDesc: (json['erpItemDesc'] ?? '').toString(),
      vendor: json['vendor']?.toString(),
      poQty: (json['poQty'] as num?)?.toDouble() ?? 0,
      alreadyReceivedQty:
          (json['alreadyReceivedQty'] as num?)?.toDouble() ?? 0,
      remainingPoQty: (json['remainingPoQty'] as num?)?.toDouble() ?? 0,
      price: (json['price'] as num?)?.toDouble() ?? 0,
      mapped: json['mapped'] == true,
      mappedItemId: (json['mappedItemId'] as num?)?.toInt(),
      mappedItemCode: json['mappedItemCode']?.toString(),
      mappedItemName: json['mappedItemName']?.toString(),
      message: (json['message'] ?? '').toString(),
    );
  }
}

class StockOutRecord {
  const StockOutRecord({
    required this.stockOutId,
    required this.outDate,
    required this.itemId,
    required this.itemCode,
    required this.itemName,
    required this.stockInId,
    required this.requestId,
    required this.outBy,
    required this.quantityOut,
    required this.rate,
    required this.totalValue,
  });

  final int stockOutId;
  final String outDate;
  final int itemId;
  final String itemCode;
  final String itemName;
  final int stockInId;
  final int requestId;
  final int outBy;
  final double quantityOut;
  final double rate;
  final double totalValue;

  factory StockOutRecord.fromJson(Map<String, dynamic> json) {
    return StockOutRecord(
      stockOutId: (json['stockOutId'] as num?)?.toInt() ?? 0,
      outDate: (json['outDate'] ?? '').toString(),
      itemId: (json['itemId'] as num?)?.toInt() ?? 0,
      itemCode: (json['itemCode'] ?? '').toString(),
      itemName: (json['itemName'] ?? '').toString(),
      stockInId: (json['stockInId'] as num?)?.toInt() ?? 0,
      requestId: (json['requestId'] as num?)?.toInt() ?? 0,
      outBy: (json['outBy'] as num?)?.toInt() ?? 0,
      quantityOut: (json['quantityOut'] as num?)?.toDouble() ?? 0,
      rate: (json['rate'] as num?)?.toDouble() ?? 0,
      totalValue: (json['totalValue'] as num?)?.toDouble() ?? 0,
    );
  }
}

class VendorLookup {
  const VendorLookup({
    required this.id,
    required this.vendorCode,
    required this.vendorName,
  });

  final int id;
  final String vendorCode;
  final String vendorName;

  factory VendorLookup.fromJson(Map<String, dynamic> json) {
    return VendorLookup(
      id: (json['id'] as num?)?.toInt() ?? 0,
      vendorCode: (json['vendorCode'] ?? '').toString(),
      vendorName: (json['vendorName'] ?? '').toString(),
    );
  }
}
