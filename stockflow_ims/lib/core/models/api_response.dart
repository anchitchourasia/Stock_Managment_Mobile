/// Standard backend error detail inside [ApiResponse].
class ApiErrorDetail {
  const ApiErrorDetail({
    required this.code,
    required this.message,
    required this.details,
  });

  final String code;
  final String message;
  final List<String> details;

  factory ApiErrorDetail.fromJson(Map<String, dynamic> json) {
    final rawDetails = json['details'];
    return ApiErrorDetail(
      code: (json['code'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      details: rawDetails is List
          ? rawDetails.map((e) => e.toString()).toList()
          : const [],
    );
  }
}

/// Standard response envelope returned by all StockFlow IMS microservices.
class ApiResponse<T> {
  const ApiResponse({
    required this.success,
    required this.data,
    required this.error,
    this.correlationId,
    this.timestamp,
  });

  final bool success;
  final T? data;
  final ApiErrorDetail? error;
  final String? correlationId;
  final String? timestamp;

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? raw)? fromData,
  ) {
    final rawError = json['error'];
    return ApiResponse<T>(
      success: json['success'] == true,
      data: json['data'] != null && fromData != null
          ? fromData(json['data'])
          : json['data'] as T?,
      error: rawError is Map<String, dynamic>
          ? ApiErrorDetail.fromJson(rawError)
          : null,
      correlationId: json['correlationId']?.toString(),
      timestamp: json['timestamp']?.toString(),
    );
  }
}

/// Standard Spring Data style pagination wrapper returned by list endpoints.
class PageResult<T> {
  const PageResult({
    required this.content,
    required this.page,
    required this.size,
    required this.totalElements,
    required this.totalPages,
    required this.last,
  });

  final List<T> content;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;
  final bool last;

  factory PageResult.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic> item) fromItem,
  ) {
    final rawContent = json['content'];
    return PageResult<T>(
      content: rawContent is List
          ? rawContent
              .whereType<Map<String, dynamic>>()
              .map(fromItem)
              .toList()
          : const [],
      page: (json['page'] as num?)?.toInt() ?? 0,
      size: (json['size'] as num?)?.toInt() ?? 20,
      totalElements: (json['totalElements'] as num?)?.toInt() ?? 0,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 0,
      last: json['last'] == true,
    );
  }
}
