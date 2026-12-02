import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class SecureKeyValueStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class FlutterSecureKeyValueStore implements SecureKeyValueStore {
  FlutterSecureKeyValueStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

class TokenStorage {
  TokenStorage({SecureKeyValueStore? storage})
    : _storage = storage ?? FlutterSecureKeyValueStore();

  static const _accessTokenKey = 'medtrack_access_token';
  static const _refreshTokenKey = 'medtrack_refresh_token';
  static const _expiresAtKey = 'medtrack_access_expires_at';
  static const _tokenTypeKey = 'medtrack_token_type';
  static const _rememberEmailKey = 'medtrack_remember_email';
  final SecureKeyValueStore _storage;

  Future<void> saveAccessToken(String token) async {
    await _storage.write(_accessTokenKey, token);
  }

  Future<void> saveSession({
    required String accessToken,
    required String tokenType,
    required int expiresIn,
    String? refreshToken,
    int? refreshExpiresIn,
  }) async {
    if (expiresIn <= 0) {
      throw ArgumentError.value(expiresIn, 'expiresIn', 'Must be positive.');
    }
    await _storage.write(_accessTokenKey, accessToken);
    await _storage.write(_tokenTypeKey, tokenType);
    final jwtExpiration = _readJwtExpiration(accessToken);
    final expiresAt =
        jwtExpiration ??
        DateTime.now().add(Duration(seconds: expiresIn)).millisecondsSinceEpoch;
    await _storage.write(_expiresAtKey, expiresAt.toString());
    if (refreshToken == null || refreshToken.isEmpty) {
      await _storage.delete(_refreshTokenKey);
    } else {
      await _storage.write(_refreshTokenKey, refreshToken);
      if (refreshExpiresIn != null && refreshExpiresIn > 0) {
        await _storage.write(
          '${_refreshTokenKey}_expires_at',
          DateTime.now()
              .add(Duration(seconds: refreshExpiresIn))
              .millisecondsSinceEpoch
              .toString(),
        );
      }
    }
  }

  Future<String?> readAccessToken() => _storage.read(_accessTokenKey);
  Future<String?> readRefreshToken() => _storage.read(_refreshTokenKey);

  Future<bool> isRefreshTokenExpired({Duration skew = Duration.zero}) async {
    final value = await _storage.read('${_refreshTokenKey}_expires_at');
    if (value == null) return false;
    final expiresAt = int.tryParse(value);
    if (expiresAt == null) return false;
    return DateTime.now().millisecondsSinceEpoch + skew.inMilliseconds >=
        expiresAt;
  }

  Future<String> readTokenType() async =>
      await _storage.read(_tokenTypeKey) ?? 'Bearer';

  Future<bool> isAccessTokenExpired({Duration skew = Duration.zero}) async {
    final value = await _storage.read(_expiresAtKey);
    final expiresAt = value == null ? null : int.tryParse(value);
    if (expiresAt == null) return false;
    return DateTime.now().millisecondsSinceEpoch + skew.inMilliseconds >=
        expiresAt;
  }

  Future<void> clearAccessToken() async {
    await _storage.delete(_accessTokenKey);
    await _storage.delete(_expiresAtKey);
    await _storage.delete(_tokenTypeKey);
    await _storage.delete(_refreshTokenKey);
    await _storage.delete('${_refreshTokenKey}_expires_at');
  }

  Future<void> saveRememberedEmail(String email) async {
    await _storage.write(_rememberEmailKey, email);
  }

  Future<String?> readRememberedEmail() => _storage.read(_rememberEmailKey);

  Future<void> clearRememberedEmail() => _storage.delete(_rememberEmailKey);

  int? _readJwtExpiration(String token) {
    final parts = token.split('.');
    if (parts.length != 3) return null;
    try {
      final payload = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );
      final claims = jsonDecode(payload);
      if (claims is! Map<String, dynamic>) return null;
      final expiration = claims['exp'];
      return expiration is int ? expiration * 1000 : null;
    } on FormatException {
      return null;
    }
  }
}
