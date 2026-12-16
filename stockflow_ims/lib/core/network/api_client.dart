import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/api_response.dart';

/// User-facing exception thrown by [ApiClient] for HTTP, network, or API errors.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Centralized HTTP client that attaches X-Emp-Code / X-Roles headers
/// and normalizes StockFlow IMS API responses and error codes.
class ApiClient {
  ApiClient({
    required Map<String, String> Function() authHeadersProvider,
    required void Function() onUnauthorized,
    http.Client? httpClient,
  })  : _authHeadersProvider = authHeadersProvider,
        _onUnauthorized = onUnauthorized,
        _httpClient = httpClient ?? http.Client();

  final Map<String, String> Function() _authHeadersProvider;
  final void Function() _onUnauthorized;
  final http.Client _httpClient;

  Future<T> get<T>(
    String url, {
    Map<String, String>? queryParams,
    required T Function(Object? raw) parser,
    String fallbackError = 'Request failed',
  }) async {
    final uri = _buildUri(url, queryParams);
    return _send(
      () => _httpClient
          .get(uri, headers: _headers())
          .timeout(ApiConfig.requestTimeout),
      uri: uri,
      parser: parser,
      fallbackError: fallbackError,
    );
  }

  Future<T> post<T>(
    String url, {
    Object? body,
    Map<String, String>? queryParams,
    required T Function(Object? raw) parser,
    String fallbackError = 'Request failed',
  }) async {
    final uri = _buildUri(url, queryParams);
    return _send(
      () => _httpClient
          .post(
            uri,
            headers: _headers(),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(ApiConfig.requestTimeout),
      uri: uri,
      parser: parser,
      fallbackError: fallbackError,
    );
  }

  Future<T> put<T>(
    String url, {
    Object? body,
    required T Function(Object? raw) parser,
    String fallbackError = 'Request failed',
  }) async {
    final uri = _buildUri(url, null);
    return _send(
      () => _httpClient
          .put(
            uri,
            headers: _headers(),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(ApiConfig.requestTimeout),
      uri: uri,
      parser: parser,
      fallbackError: fallbackError,
    );
  }

  Future<T> patch<T>(
    String url, {
    Object? body,
    Map<String, String>? queryParams,
    required T Function(Object? raw) parser,
    String fallbackError = 'Request failed',
  }) async {
    final uri = _buildUri(url, queryParams);
    return _send(
      () => _httpClient
          .patch(
            uri,
            headers: _headers(),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(ApiConfig.requestTimeout),
      uri: uri,
      parser: parser,
      fallbackError: fallbackError,
    );
  }

  Uri _buildUri(String url, Map<String, String>? queryParams) {
    final parsed = Uri.parse(url);
    if (queryParams == null || queryParams.isEmpty) return parsed;
    return parsed.replace(
      queryParameters: {
        ...parsed.queryParameters,
        ...queryParams,
      },
    );
  }

  Map<String, String> _headers() {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      ..._authHeadersProvider(),
    };
  }

  Future<T> _send<T>(
    Future<http.Response> Function() requestFn, {
    required Uri uri,
    required T Function(Object? raw) parser,
    required String fallbackError,
  }) async {
    try {
      final response = await requestFn();
      final decoded = _tryDecodeMap(response.body);
      final apiRes = decoded != null
          ? ApiResponse<Object?>.fromJson(decoded, (raw) => raw)
          : null;

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (apiRes == null || !apiRes.success || apiRes.data == null) {
          throw ApiException(
            apiRes?.error?.message.isNotEmpty == true
                ? apiRes!.error!.message
                : fallbackError,
            statusCode: response.statusCode,
          );
        }
        return parser(apiRes.data);
      }

      throw _mapHttpError(
        statusCode: response.statusCode,
        uri: uri,
        apiError: apiRes?.error,
        fallbackError: fallbackError,
      );
    } on ApiException {
      rethrow;
    } on SocketException {
      throw const ApiException(
        'Cannot reach StockFlow server (${ApiConfig.gatewayBaseUrl}). Check Wi-Fi / LAN connectivity.',
      );
    } on TimeoutException {
      throw const ApiException(
        'Server request timed out. Please try again.',
      );
    } on FormatException {
      throw const ApiException('Invalid response format from server.');
    }
  }

  ApiException _mapHttpError({
    required int statusCode,
    required Uri uri,
    required ApiErrorDetail? apiError,
    required String fallbackError,
  }) {
    final isLoginCall = uri.path.contains('/auth/login');

    if (statusCode == 401 && !isLoginCall) {
      _onUnauthorized();
      return ApiException(
        apiError?.message.isNotEmpty == true
            ? apiError!.message
            : 'Session expired. Please sign in again.',
        statusCode: statusCode,
      );
    }
    if (statusCode == 403) {
      return ApiException('Permission Denied', statusCode: statusCode);
    }
    if (statusCode == 400 && apiError != null && apiError.details.isNotEmpty) {
      return ApiException(
        apiError.details.join(', '),
        statusCode: statusCode,
      );
    }
    if (statusCode == 409) {
      return ApiException(
        apiError?.message.isNotEmpty == true
            ? apiError!.message
            : 'Duplicate or conflicting record',
        statusCode: statusCode,
      );
    }
    if (statusCode == 429) {
      return ApiException(
        apiError?.message.isNotEmpty == true
            ? apiError!.message
            : 'Too many requests. Please wait a few seconds and try again.',
        statusCode: statusCode,
      );
    }
    if (apiError != null && apiError.message.isNotEmpty) {
      return ApiException(apiError.message, statusCode: statusCode);
    }
    return ApiException(
      '$fallbackError ($statusCode)',
      statusCode: statusCode,
    );
  }

  Map<String, dynamic>? _tryDecodeMap(String body) {
    if (body.trim().isEmpty) return null;
    final decoded = jsonDecode(body);
    return decoded is Map<String, dynamic> ? decoded : null;
  }
}
