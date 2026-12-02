import 'dart:typed_data';
import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medtrack_company_app/services/api_client.dart';
import 'package:medtrack_company_app/services/token_storage.dart';
import 'package:medtrack_company_app/models/auth_session.dart';
import 'package:medtrack_company_app/models/current_user.dart';
import 'package:medtrack_company_app/models/company_repository_dtos.dart';
import 'package:medtrack_company_app/services/api_error.dart';
import 'package:medtrack_company_app/controllers/notification_controller.dart';
import 'package:medtrack_company_app/models/company_notification.dart';
import 'package:medtrack_company_app/repositories/company_repository.dart';
import 'package:medtrack_company_app/repositories/auth_repository.dart';

class MemorySecureStore implements SecureKeyValueStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    values.remove(key);
  }
}

class QueueAdapter implements HttpClientAdapter {
  QueueAdapter(this.responses);

  final List<ResponseBody> responses;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (responses.isEmpty) {
      return ResponseBody.fromString(
        '{"message":"Unexpected request"}',
        500,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    return responses.removeAt(0);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody jsonResponse(int status, String body) {
  return ResponseBody.fromString(
    body,
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

void main() {
  test('login sends the selected second-factor credential securely', () async {
    final adapter = QueueAdapter([
      jsonResponse(
        200,
        '{"accessToken":"access","tokenType":"Bearer","expiresIn":900,"refreshToken":"refresh","refreshExpiresIn":2592000}',
      ),
    ]);
    final storage = TokenStorage(storage: MemorySecureStore());
    final client = ApiClient(
      tokenStorage: storage,
      baseUrl: 'http://localhost',
      dioOverride: Dio()..httpClientAdapter = adapter,
    );
    final repository = AuthRepository(apiClient: client, tokenStorage: storage);

    await repository.login(
      'admin@example.test',
      'password',
      recoveryCode: '0123456789ABCDEF0123',
    );

    expect(adapter.requests.single.data, {
      'email': 'admin@example.test',
      'password': 'password',
      'recoveryCode': '0123456789ABCDEF0123',
    });
    expect(adapter.requests.single.extra['skipAuth'], isTrue);
    expect(await storage.readRefreshToken(), 'refresh');
  });

  test('company DTOs parse 2FA status and performance trend responses', () {
    final user = CurrentUser.fromJson({
      'id': 'admin-1',
      'email': 'admin@example.test',
      'fullName': 'Company Admin',
      'role': 'CompanyAdmin',
      'companyId': 4,
      'isActive': true,
      'twoFactorEnabled': true,
    });
    expect(user.twoFactorEnabled, isTrue);

    final trend = PerformanceTrendDto.fromJson({
      'date': '2026-12-01',
      'totalVisits': 8,
      'completedVisits': 7,
      'onTimeVisits': 6,
      'averageRating': 4.5,
    });
    expect(trend.date, DateTime(2026, 12, 1));
    expect(trend.totalVisits, 8);
    expect(trend.onTimeVisits, 6);
    expect(trend.averageRating, 4.5);
  });

  test('API notifications use server paging and category filters', () async {
    final firstPage = jsonResponse(
      200,
      '{"items":[{"id":1,"title":"One","message":"First","category":"tasks","isRead":false,"createdAtUtc":"2026-12-01T10:00:00Z"}],"unreadCount":3,"page":1,"pageSize":1,"totalCount":3}',
    );
    final secondPage = jsonResponse(
      200,
      '{"items":[{"id":2,"title":"Two","message":"Second","category":"tasks","isRead":false,"createdAtUtc":"2026-12-01T09:00:00Z"}],"unreadCount":3,"page":2,"pageSize":1,"totalCount":3}',
    );
    final filteredFirstPage = jsonResponse(
      200,
      '{"items":[{"id":1,"title":"One","message":"First","category":"tasks","isRead":false,"createdAtUtc":"2026-12-01T10:00:00Z"}],"unreadCount":3,"page":1,"pageSize":1,"totalCount":3}',
    );
    final adapter = QueueAdapter([firstPage, filteredFirstPage, secondPage]);
    final dio = Dio()..httpClientAdapter = adapter;
    final client = ApiClient(
      tokenStorage: TokenStorage(storage: MemorySecureStore()),
      baseUrl: 'http://localhost',
      dioOverride: dio,
    );
    final controller = NotificationController(
      apiMode: true,
      pageSize: 1,
      companyRepository: CompanyRepository(apiClient: client),
    );

    await controller.load();
    expect(controller.totalCount, 3);
    expect(controller.pageCount, 3);
    expect(controller.unreadCount, 3);
    expect(controller.rangeStart, 1);
    expect(controller.rangeEnd, 1);

    controller.setFilter(NotificationFilter.tasks);
    while (controller.isLoading) {
      await Future<void>.delayed(Duration.zero);
    }
    expect(adapter.requests.last.uri.queryParameters['category'], 'tasks');

    controller.goToPage(1);
    while (controller.isLoading) {
      await Future<void>.delayed(Duration.zero);
    }
    expect(adapter.requests.last.uri.queryParameters['page'], '2');
    expect(controller.rangeStart, 2);
    expect(controller.rangeEnd, 2);
    expect(controller.pageRecords.single.id, '2');
    controller.dispose();
  });

  test('auth session accepts optional backend refresh fields', () {
    final session = AuthSession.fromJson({
      'accessToken': 'access',
      'tokenType': 'Bearer',
      'expiresIn': 900,
    });
    expect(session.refreshToken, isNull);
    expect(session.refreshExpiresIn, isNull);

    final withRefresh = AuthSession.fromJson({
      'accessToken': 'access',
      'tokenType': 'Bearer',
      'expiresIn': 900,
      'refreshToken': 'refresh',
      'refreshExpiresIn': 3600,
    });
    expect(withRefresh.refreshToken, 'refresh');
    expect(withRefresh.refreshExpiresIn, 3600);
  });

  test('token storage saves and clears access and refresh tokens', () async {
    final store = MemorySecureStore();
    final storage = TokenStorage(storage: store);

    await storage.saveSession(
      accessToken: 'access-token',
      tokenType: 'Bearer',
      expiresIn: 900,
      refreshToken: 'refresh-token',
      refreshExpiresIn: 3600,
    );

    expect(await storage.readAccessToken(), 'access-token');
    expect(await storage.readRefreshToken(), 'refresh-token');
    expect(await storage.isAccessTokenExpired(), isFalse);
    expect(await storage.isRefreshTokenExpired(), isFalse);

    await storage.clearAccessToken();
    expect(await storage.readAccessToken(), isNull);
    expect(await storage.readRefreshToken(), isNull);
  });

  test(
    '401 clears session and invokes unauthorized when refresh is absent',
    () async {
      final storage = TokenStorage(storage: MemorySecureStore());
      await storage.saveSession(
        accessToken: 'expired',
        tokenType: 'Bearer',
        expiresIn: 900,
      );
      var unauthorizedCount = 0;
      final dio = Dio();
      dio.httpClientAdapter = QueueAdapter([
        jsonResponse(401, '{"message":"Unauthorized"}'),
      ]);
      final client = ApiClient(
        tokenStorage: storage,
        baseUrl: 'http://localhost',
        dioOverride: dio,
        onUnauthorized: () => unauthorizedCount++,
      );

      await expectLater(
        client.get<Map<String, dynamic>>('/api/me'),
        throwsA(
          isA<ApiFailure>().having(
            (failure) => failure.statusCode,
            'statusCode',
            401,
          ),
        ),
      );
      expect(await storage.readAccessToken(), isNull);
      expect(unauthorizedCount, 1);
    },
  );

  test(
    'refresh handler is shared and original request is retried once',
    () async {
      final storage = TokenStorage(storage: MemorySecureStore());
      await storage.saveSession(
        accessToken: 'expired',
        tokenType: 'Bearer',
        expiresIn: 900,
      );
      var refreshCount = 0;
      final dio = Dio();
      dio.httpClientAdapter = QueueAdapter([
        jsonResponse(401, '{"message":"Unauthorized"}'),
        jsonResponse(200, '{"ok":true}'),
      ]);
      final client = ApiClient(
        tokenStorage: storage,
        baseUrl: 'http://localhost',
        dioOverride: dio,
        refreshAccessToken: () async {
          refreshCount++;
          await storage.saveSession(
            accessToken: 'fresh',
            tokenType: 'Bearer',
            expiresIn: 900,
          );
          return true;
        },
      );

      final result = await client.get<Map<String, dynamic>>('/api/me');
      expect(result['ok'], isTrue);
      expect(refreshCount, 1);
      expect(await storage.readAccessToken(), 'fresh');
    },
  );

  test(
    'simultaneous unauthorized requests share one refresh operation',
    () async {
      final storage = TokenStorage(storage: MemorySecureStore());
      await storage.saveSession(
        accessToken: 'expired',
        tokenType: 'Bearer',
        expiresIn: 900,
      );
      final refreshGate = Completer<void>();
      var refreshCount = 0;
      final dio = Dio();
      dio.httpClientAdapter = QueueAdapter([
        jsonResponse(401, '{"message":"Unauthorized"}'),
        jsonResponse(401, '{"message":"Unauthorized"}'),
        jsonResponse(200, '{"ok":true}'),
        jsonResponse(200, '{"ok":true}'),
      ]);
      final client = ApiClient(
        tokenStorage: storage,
        baseUrl: 'http://localhost',
        dioOverride: dio,
        refreshAccessToken: () async {
          refreshCount++;
          await refreshGate.future;
          await storage.saveSession(
            accessToken: 'fresh',
            tokenType: 'Bearer',
            expiresIn: 900,
          );
          return true;
        },
      );

      final first = client.get<Map<String, dynamic>>('/api/one');
      final second = client.get<Map<String, dynamic>>('/api/two');
      await Future<void>.delayed(Duration.zero);
      refreshGate.complete();
      final responses = await Future.wait([first, second]);

      expect(responses, hasLength(2));
      expect(refreshCount, 1);
      expect(await storage.readAccessToken(), 'fresh');
    },
  );

  test('failed refresh clears session and reports unauthorized once', () async {
    final storage = TokenStorage(storage: MemorySecureStore());
    await storage.saveSession(
      accessToken: 'expired',
      tokenType: 'Bearer',
      expiresIn: 900,
      refreshToken: 'invalid-refresh',
      refreshExpiresIn: 3600,
    );
    var unauthorizedCount = 0;
    final client = ApiClient(
      tokenStorage: storage,
      baseUrl: 'http://localhost',
      dioOverride: Dio()
        ..httpClientAdapter = QueueAdapter([
          jsonResponse(401, '{"message":"Unauthorized"}'),
        ]),
      onUnauthorized: () => unauthorizedCount++,
      refreshAccessToken: () async {
        throw const ApiFailure(
          'The refresh token is invalid.',
          statusCode: 401,
        );
      },
    );

    await expectLater(
      client.get<Map<String, dynamic>>('/api/me'),
      throwsA(
        isA<ApiFailure>().having(
          (failure) => failure.statusCode,
          'statusCode',
          401,
        ),
      ),
    );
    expect(await storage.readAccessToken(), isNull);
    expect(await storage.readRefreshToken(), isNull);
    expect(unauthorizedCount, 1);
  });
}
