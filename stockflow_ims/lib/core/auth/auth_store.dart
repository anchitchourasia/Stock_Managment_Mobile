import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';
import '../network/api_client.dart';

/// User session returned by POST /user-service/api/v1/auth/login.
class LoginResponse {
  const LoginResponse({
    required this.empCode,
    this.empName,
    this.deptCode,
    this.deptName,
    required this.roles,
    required this.active,
  });

  final int empCode;
  final String? empName;
  final String? deptCode;
  final String? deptName;
  final List<String> roles;
  final bool active;

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    final rawRoles = json['roles'];
    return LoginResponse(
      empCode: (json['empCode'] as num).toInt(),
      empName: json['empName']?.toString(),
      deptCode: json['deptCode']?.toString(),
      deptName: json['deptName']?.toString(),
      roles: rawRoles is List
          ? rawRoles.map((r) => r.toString().toUpperCase()).toList()
          : const [],
      active: json['active'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'empCode': empCode,
        'empName': empName,
        'deptCode': deptCode,
        'deptName': deptName,
        'roles': roles,
        'active': active,
      };
}

/// Manages authentication state, session persistence, and role-based UI flags.
class AuthStore extends ChangeNotifier {
  static const String _sessionKey = 'ims_auth_session';
  static const String _avatarKeyPrefix = 'ims_avatar_';

  static const List<String> availableAvatars = [
    'assets/avtaar/avatar_1.jpg',
    'assets/avtaar/avatar_3.jpg',
  ];

  LoginResponse? _session;
  String? _avatarAsset;
  bool _initialized = false;
  late final ApiClient _apiClient;

  AuthStore() {
    _apiClient = ApiClient(
      authHeadersProvider: getAuthHeaders,
      onUnauthorized: () {
        logout();
      },
    );
  }

  LoginResponse? get session => _session;
  String? get avatarAsset => _avatarAsset;
  bool get isAuthenticated => _session != null && _session!.active;
  bool get isInitialized => _initialized;
  ApiClient get apiClient => _apiClient;

  Future<void> setAvatar(String? assetPath) async {
    _avatarAsset = assetPath;
    notifyListeners();
    final empCode = _session?.empCode;
    if (empCode == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = '$_avatarKeyPrefix$empCode';
      if (assetPath == null || assetPath.isEmpty) {
        await prefs.remove(key);
      } else {
        await prefs.setString(key, assetPath);
      }
    } catch (_) {
      // Ignore storage errors
    }
  }

  // Role-based capability flags mirroring the Angular AuthService & Dashboard
  bool get canManageCatalog => hasAnyRole(['ADMIN']);
  bool get canBlockItems => hasAnyRole(['ADMIN', 'STOREKEEPER']);
  bool get canReceiveStock =>
      hasAnyRole(['ADMIN', 'ITEMRECEIVER', 'STOREKEEPER']);
  bool get canIssueStock =>
      hasAnyRole(['ADMIN', 'ITEMISSUER', 'STOREKEEPER']);
  bool get canReviewApprovals => hasAnyRole(['ADMIN', 'APPROVER']);
  bool get canAdminApprove => hasAnyRole(['ADMIN']);
  bool get canReviewReturns =>
      hasAnyRole(['ADMIN', 'APPROVER', 'ITEMRECEIVER', 'STOREKEEPER']);
  bool get canViewAuditLogs => hasAnyRole(['ADMIN', 'APPROVER', 'AUDITOR']);
  bool get canViewInventory => hasAnyRole([
        'ADMIN',
        'APPROVER',
        'ITEMISSUER',
        'ITEMRECEIVER',
        'STOREKEEPER',
        'AUDITOR',
      ]);
  bool get isDeptScopedOnly => !hasAnyRole([
        'ADMIN',
        'ITEMISSUER',
        'ITEMRECEIVER',
        'STOREKEEPER',
        'AUDITOR',
      ]);
  bool get isRequesterOnly => !hasAnyRole([
        'ADMIN',
        'APPROVER',
        'ITEMISSUER',
        'ITEMRECEIVER',
        'STOREKEEPER',
        'AUDITOR',
      ]);

  /// Loads any saved session from SharedPreferences on app startup.
  Future<void> init() async {
    if (_initialized) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_sessionKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          final stored = LoginResponse.fromJson(decoded);
          if (stored.active) {
            _session = stored;
            _avatarAsset = prefs.getString('$_avatarKeyPrefix${stored.empCode}');
          }
        }
      }
    } catch (_) {
      _session = null;
    } finally {
      _initialized = true;
      notifyListeners();
    }
  }

  /// Signs in with [empCode] via POST /user-service/api/v1/auth/login.
  Future<LoginResponse> login(int empCode, {bool rememberMe = true}) async {
    final data = await _apiClient.post<LoginResponse>(
      '${ApiConfig.userServiceUrl}/auth/login',
      body: {'empCode': empCode},
      parser: (raw) {
        if (raw is! Map<String, dynamic>) {
          throw const ApiException('Unexpected login response');
        }
        return LoginResponse.fromJson(raw);
      },
      fallbackError: 'Login failed',
    );

    if (!data.active) {
      throw const ApiException('User is inactive or has no active roles.');
    }

    _session = data;
    final prefs = await SharedPreferences.getInstance();
    _avatarAsset = prefs.getString('$_avatarKeyPrefix${data.empCode}');
    notifyListeners();

    if (rememberMe) {
      await prefs.setString(_sessionKey, jsonEncode(data.toJson()));
    } else {
      await prefs.remove(_sessionKey);
    }

    return data;
  }

  /// Clears the active session and removes persisted credentials.
  Future<void> logout() async {
    _session = null;
    _avatarAsset = null;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_sessionKey);
    } catch (_) {
      // Ignore storage errors on logout
    }
  }

  Map<String, String> getAuthHeaders() {
    final current = _session;
    if (current == null) return const {};
    return {
      'X-Emp-Code': current.empCode.toString(),
      if (current.roles.isNotEmpty) 'X-Roles': current.roles.join(','),
    };
  }

  bool hasRole(String role) {
    final roles = _session?.roles ?? const [];
    final target = role.toUpperCase();
    return roles.any((r) => r.toUpperCase() == target);
  }

  bool hasAnyRole(List<String> allowed) {
    final roles = _session?.roles ?? const [];
    return allowed.any((target) =>
        roles.any((r) => r.toUpperCase() == target.toUpperCase()));
  }
}
