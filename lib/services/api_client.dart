import 'dart:convert';

import 'package:dio/dio.dart';

import 'api_error.dart';
import 'token_storage.dart';

typedef UnauthorizedHandler = void Function();
typedef RefreshAccessToken = Future<bool> Function();

class ApiClient {
  ApiClient({
    required TokenStorage tokenStorage,
    required String baseUrl,
    UnauthorizedHandler? onUnauthorized,
    RefreshAccessToken? refreshAccessToken,
    Dio? dioOverride,
  }) : _tokenStorage = tokenStorage,
       _onUnauthorized = onUnauthorized,
       _refreshAccessToken = refreshAccessToken {
    dio =
        dioOverride ??
        Dio(
          BaseOptions(
            baseUrl: baseUrl,
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 20),
            headers: const {'Accept': 'application/json'},
          ),
        );
    dio.options.baseUrl = baseUrl;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (options.extra['skipAuth'] == true) {
            options.headers.remove('Authorization');
            handler.next(options);
            return;
          }
          final token = await _tokenStorage.readAccessToken();
          if (token != null && token.isNotEmpty) {
            final tokenType = await _tokenStorage.readTokenType();
            options.headers['Authorization'] = '$tokenType $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode != 401 ||
              error.requestOptions.extra['skipAuth'] == true ||
              error.requestOptions.extra['skipRefresh'] == true) {
            handler.next(error);
            return;
          }

          final requestOptions = error.requestOptions;
          Future<void> retryWithToken(String token, String tokenType) async {
            requestOptions.extra['skipRefresh'] = true;
            requestOptions.headers['Authorization'] = '$tokenType $token';
            try {
              final response = await dio.fetch<dynamic>(requestOptions);
              handler.resolve(response);
            } on DioException catch (retryError) {
              if (retryError.response?.statusCode == 401) {
                await _tokenStorage.clearAccessToken();
                _onUnauthorized?.call();
              }
              handler.next(retryError);
            }
          }

          final sentAuthorization = requestOptions.headers['Authorization']
              ?.toString();
          final currentToken = await _tokenStorage.readAccessToken();
          if (sentAuthorization != null) {
            if (currentToken == null) {
              handler.next(error);
              return;
            }
            final currentTokenType = await _tokenStorage.readTokenType();
            final currentAuthorization = '$currentTokenType $currentToken';
            if (sentAuthorization != currentAuthorization) {
              if (_hasSameTokenSubject(
                sentAuthorization,
                currentAuthorization,
              )) {
                await retryWithToken(currentToken, currentTokenType);
              } else {
                handler.next(error);
              }
              return;
            }
          }

          final refresh = _refreshAccessToken;
          if (refresh == null) {
            try {
              await _tokenStorage.clearAccessToken();
            } finally {
              _onUnauthorized?.call();
            }
            handler.next(error);
            return;
          }

          final refreshFuture = _refreshFuture ??= refresh();
          late final bool refreshed;
          try {
            refreshed = await refreshFuture;
          } on ApiFailure {
            if (identical(_refreshFuture, refreshFuture)) {
              _refreshFuture = null;
            }
            await _tokenStorage.clearAccessToken();
            _onUnauthorized?.call();
            handler.next(error);
            return;
          } on FormatException {
            if (identical(_refreshFuture, refreshFuture)) {
              _refreshFuture = null;
            }
            await _tokenStorage.clearAccessToken();
            _onUnauthorized?.call();
            handler.next(error);
            return;
          }
          if (identical(_refreshFuture, refreshFuture)) {
            _refreshFuture = null;
          }
          if (!refreshed) {
            await _tokenStorage.clearAccessToken();
            _onUnauthorized?.call();
            handler.next(error);
            return;
          }

          final token = await _tokenStorage.readAccessToken();
          if (token != null) {
            final tokenType = await _tokenStorage.readTokenType();
            await retryWithToken(token, tokenType);
          } else {
            handler.next(error);
          }
        },
      ),
    );
  }

  final TokenStorage _tokenStorage;
  UnauthorizedHandler? _onUnauthorized;
  RefreshAccessToken? _refreshAccessToken;
  Future<bool>? _refreshFuture;
  late final Dio dio;

  void setBaseUrl(String baseUrl) {
    dio.options.baseUrl = baseUrl;
  }

  void setUnauthorizedHandler(UnauthorizedHandler handler) {
    _onUnauthorized = handler;
  }

  void setRefreshHandler(RefreshAccessToken? handler) {
    _refreshAccessToken = handler;
  }

  bool _hasSameTokenSubject(
    String sentAuthorization,
    String currentAuthorization,
  ) {
    final sentSubject = _tokenSubject(sentAuthorization);
    return sentSubject != null &&
        sentSubject == _tokenSubject(currentAuthorization);
  }

  String? _tokenSubject(String authorization) {
    final separator = authorization.indexOf(' ');
    if (separator < 0 || separator == authorization.length - 1) return null;
    final parts = authorization.substring(separator + 1).split('.');
    if (parts.length != 3) return null;
    try {
      final payload = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );
      final claims = jsonDecode(payload);
      return claims is Map && claims['sub'] is String
          ? claims['sub'] as String
          : null;
    } on FormatException {
      return null;
    }
  }

  Future<T> get<T>(String path, {T Function(dynamic data)? parser}) async {
    try {
      final response = await dio.get<dynamic>(path);
      if (parser != null) {
        return parser(response.data);
      }
      return response.data as T;
    } on DioException catch (error) {
      throw ApiFailure.fromDio(error);
    }
  }

  Future<T> post<T>(
    String path,
    Object? data, {
    Options? options,
    T Function(dynamic data)? parser,
  }) async {
    try {
      final response = await dio.post<dynamic>(
        path,
        data: data,
        options: options,
      );
      if (parser != null) {
        return parser(response.data);
      }
      return response.data as T;
    } on DioException catch (error) {
      throw ApiFailure.fromDio(error);
    }
  }

  Future<T> put<T>(
    String path,
    Object data, {
    T Function(dynamic data)? parser,
  }) async {
    try {
      final response = await dio.put<dynamic>(path, data: data);
      if (parser != null) {
        return parser(response.data);
      }
      return response.data as T;
    } on DioException catch (error) {
      throw ApiFailure.fromDio(error);
    }
  }

  Future<void> postVoid(String path, Object? data) async {
    try {
      await dio.post<dynamic>(path, data: data);
    } on DioException catch (error) {
      throw ApiFailure.fromDio(error);
    }
  }

  Future<void> delete(String path) async {
    try {
      await dio.delete<dynamic>(path);
    } on DioException catch (error) {
      throw ApiFailure.fromDio(error);
    }
  }
}
