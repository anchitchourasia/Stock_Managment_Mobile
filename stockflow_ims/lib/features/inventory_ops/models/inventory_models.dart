class StockInRecord {
  const StockInRecord({
    required this.stockInId,
    required this.inDate,
    required this.itemId,
    required this.itemCode,
    required this.itemName,
    required this.vendorId,
    required this.receivedBy,
    required this.quantityIn,
    required this.rate,
    required this.totalValue,
    required this.remainingQty,
    this.expiryDate,
    this.batchStatus,
    this.expiredQty = 0,
    this.invoiceNo,
    required this.batchQrCode,
    required this.qrPrinted,
  });

  final int stockInId;
  final String inDate;
  final int itemId;
  final String itemCode;
  final String itemName;
  final int vendorId;
  final int receivedBy;
  final double quantityIn;
  final double rate;
  final double totalValue;
  final double remainingQty;
  final String? expiryDate;
  final String? batchStatus;
  final double expiredQty;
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
      vendorId: (json['vendorId'] as num?)?.toInt() ?? 0,
      receivedBy: (json['receivedBy'] as num?)?.toInt() ?? 0,
      quantityIn: (json['quantityIn'] as num?)?.toDouble() ?? 0,
      rate: (json['rate'] as num?)?.toDouble() ?? 0,
      totalValue: (json['totalValue'] as num?)?.toDouble() ?? 0,
      remainingQty: (json['remainingQty'] as num?)?.toDouble() ?? 0,
      expiryDate: json['expiryDate']?.toString(),
      batchStatus: json['batchStatus']?.toString(),
      expiredQty: (json['expiredQty'] as num?)?.toDouble() ?? 0,
      invoiceNo: json['invoiceNo']?.toString(),
      batchQrCode: (json['batchQrCode'] ?? '').toString(),
      qrPrinted: json['qrPrinted'] == true,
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
