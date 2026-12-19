import 'package:dio/dio.dart';

import '../models/auth_session.dart';
import '../models/current_user.dart';
import '../services/api_client.dart';
import '../services/token_storage.dart';
import '../services/api_error.dart';

class AuthRepository {
  AuthRepository({
    required ApiClient apiClient,
    required TokenStorage tokenStorage,
  }) : _apiClient = apiClient,
       _tokenStorage = tokenStorage;

  final ApiClient _apiClient;
  final TokenStorage _tokenStorage;

  Future<AuthSession> login(
    String email,
    String password, {
    String? twoFactorCode,
    String? recoveryCode,
  }) async {
    final session = await _apiClient.post<AuthSession>(
      '/api/Auth/login',
      {
        'email': email,
        'password': password,
        ...?(twoFactorCode == null ? null : {'twoFactorCode': twoFactorCode}),
        ...?(recoveryCode == null ? null : {'recoveryCode': recoveryCode}),
      },
      options: Options(extra: const {'skipAuth': true}),
      parser: (data) =>
          AuthSession.fromJson(Map<String, dynamic>.from(data as Map)),
    );
    await _tokenStorage.saveSession(
      accessToken: session.accessToken,
      tokenType: session.tokenType,
      expiresIn: session.expiresIn,
      refreshToken: session.refreshToken,
      refreshExpiresIn: session.refreshExpiresIn,
    );
    return session;
  }

  Future<CurrentUser> getCurrentUser() async {
    return _apiClient.get<CurrentUser>(
      '/api/me',
      parser: (data) =>
          CurrentUser.fromJson(Map<String, dynamic>.from(data as Map)),
    );
  }

  Future<void> logout() async {
    await _tokenStorage.clearAccessToken();
  }

  Future<AuthSession?> refreshSession() async {
    final refreshToken = await _tokenStorage.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return null;
    if (await _tokenStorage.isRefreshTokenExpired()) return null;
    final session = await _apiClient.post<AuthSession>(
      '/api/Auth/refresh',
      {'refreshToken': refreshToken},
      options: Options(extra: const {'skipAuth': true}),
      parser: (data) =>
          AuthSession.fromJson(Map<String, dynamic>.from(data as Map)),
    );
    await _tokenStorage.saveSession(
      accessToken: session.accessToken,
      tokenType: session.tokenType,
      expiresIn: session.expiresIn,
      refreshToken: session.refreshToken,
      refreshExpiresIn: session.refreshExpiresIn,
    );
    return session;
  }

  Future<void> logoutApi() async {
    var refreshToken = await _tokenStorage.readRefreshToken();
    try {
      final accessToken = await _tokenStorage.readAccessToken();
      if (refreshToken != null &&
          refreshToken.isNotEmpty &&
          (accessToken == null || await _tokenStorage.isAccessTokenExpired())) {
        final refreshed = await refreshSession();
        refreshToken = refreshed?.refreshToken;
      }

      final currentAccessToken = await _tokenStorage.readAccessToken();
      if (refreshToken != null &&
          refreshToken.isNotEmpty &&
          currentAccessToken != null &&
          currentAccessToken.isNotEmpty) {
        await _apiClient.postVoid('/api/Auth/logout', {
          'refreshToken': refreshToken,
        });
      }
    } on ApiFailure {
      // Local session cleanup must still succeed if the API is unavailable.
    } on FormatException {
      // Invalid server token responses must not prevent local sign-out.
    } finally {
      await logout();
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final session = await _apiClient.post<AuthSession>(
      '/api/Auth/change-password',
      {'currentPassword': currentPassword, 'newPassword': newPassword},
      parser: (data) =>
          AuthSession.fromJson(Map<String, dynamic>.from(data as Map)),
    );
    await _tokenStorage.saveSession(
      accessToken: session.accessToken,
      tokenType: session.tokenType,
      expiresIn: session.expiresIn,
      refreshToken: session.refreshToken,
      refreshExpiresIn: session.refreshExpiresIn,
    );
  }

  Future<Map<String, dynamic>> enrollTwoFactor() async =>
      _apiClient.post<Map<String, dynamic>>(
        '/api/Auth/2fa/enroll',
        const {},
        parser: (data) => Map<String, dynamic>.from(data as Map),
      );

  Future<List<String>> verifyTwoFactor(String code) async =>
      _apiClient.post<List<String>>(
        '/api/Auth/2fa/verify',
        {'code': code},
        parser: (data) {
          final response = Map<String, dynamic>.from(data as Map);
          return (response['recoveryCodes'] as List? ?? const [])
              .whereType<String>()
              .toList(growable: false);
        },
      );

  Future<List<String>> regenerateTwoFactorRecoveryCodes(String code) async =>
      _apiClient.post<List<String>>(
        '/api/Auth/2fa/recovery-codes/regenerate',
        {'code': code},
        parser: (data) {
          final response = Map<String, dynamic>.from(data as Map);
          return (response['recoveryCodes'] as List? ?? const [])
              .whereType<String>()
              .toList(growable: false);
        },
      );

  Future<void> disableTwoFactor(String code) =>
      _apiClient.postVoid('/api/Auth/2fa/disable', {'code': code});

  Future<String?> restoreToken() => _tokenStorage.readAccessToken();
  Future<bool> isAccessTokenExpired() =>
      _tokenStorage.isAccessTokenExpired(skew: const Duration(minutes: 1));
  Future<String?> readRememberedEmail() => _tokenStorage.readRememberedEmail();
  Future<void> saveRememberedEmail(String email) =>
      _tokenStorage.saveRememberedEmail(email);
  Future<void> clearRememberedEmail() => _tokenStorage.clearRememberedEmail();
}
