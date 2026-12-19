import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medtrack_company_app/controllers/performance_controller.dart';
import 'package:medtrack_company_app/controllers/report_controller.dart';
import 'package:medtrack_company_app/controllers/visit_controller.dart';
import 'package:medtrack_company_app/models/company_repository_dtos.dart';
import 'package:medtrack_company_app/models/visit_report.dart';
import 'package:medtrack_company_app/repositories/company_repository.dart';
import 'package:medtrack_company_app/services/api_client.dart';
import 'package:medtrack_company_app/services/token_storage.dart';

class _MemoryStore implements SecureKeyValueStore {
  @override
  Future<String?> read(String key) async => null;

  @override
  Future<void> write(String key, String value) async {}

  @override
  Future<void> delete(String key) async {}
}

class _QueueAdapter implements HttpClientAdapter {
  _QueueAdapter(this.bodies);

  final List<String> bodies;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (bodies.isEmpty) {
      return ResponseBody.fromString('{}', 500);
    }
    return ResponseBody.fromString(
      bodies.removeAt(0),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

String _visitPage(int id, {int totalCount = 1}) => jsonEncode({
  'items': [
    {
      'id': id,
      'taskId': 12,
      'representativeId': 'rep-$id',
      'representativeName': 'Representative $id',
      'clientId': 30 + id,
      'clientName': 'Client $id',
      'startedAtUtc': '2026-12-01T10:00:00Z',
      'completedAtUtc': null,
      'abandonedAtUtc': null,
      'status': 'Completed',
      'durationMinutes': 25,
      'abandonReason': null,
    },
  ],
  'page': 1,
  'pageSize': 1,
  'totalCount': totalCount,
});

void main() {
  late _QueueAdapter adapter;
  late CompanyRepository repository;

  setUp(() {
    adapter = _QueueAdapter([
      _visitPage(1, totalCount: 2),
      _visitPage(2, totalCount: 2),
      _visitPage(1),
      jsonEncode([
        {
          'reportId': 4,
          'versionNumber': 2,
          'status': 'PendingReview',
          'submittedAtUtc': '2026-12-02T10:00:00Z',
          'visitId': 8,
          'visitStartedAtUtc': '2026-12-01T10:00:00Z',
          'summary': 'Discussed treatment availability.',
          'notes': 'Customer asked for updated material.',
          'nextStep': 'Send follow-up information.',
          'reviewedAtUtc': null,
          'reviewComment': null,
          'evaluationId': null,
          'evaluationScore': null,
          'evaluationComment': null,
          'customer': {'name': 'Client One'},
          'representative': {'fullName': 'Rep One'},
          'medicines': [
            {'medicineId': 5, 'name': 'Med A'},
            {'medicineId': 6, 'name': 'Med B'},
          ],
        },
      ]),
    ]);
    final apiClient = ApiClient(
      tokenStorage: TokenStorage(storage: _MemoryStore()),
      baseUrl: 'http://localhost',
      dioOverride: Dio()..httpClientAdapter = adapter,
    );
    repository = CompanyRepository(apiClient: apiClient);
  });

  test(
    'visit history loads server pages and applies representative filters',
    () async {
      final controller = VisitController(
        companyRepository: repository,
        pageSize: 1,
      );
      await controller.load();
      expect(controller.records.single.clientName, 'Client 1');
      expect(controller.pageCount, 2);
      expect(adapter.requests.first.uri.path, '/api/company-admin/visits');
      expect(adapter.requests.first.uri.queryParameters['page'], '1');
      expect(adapter.requests.first.uri.queryParameters['pageSize'], '1');

      await controller.goToPage(1);
      expect(controller.records.single.clientName, 'Client 2');
      expect(adapter.requests[1].uri.queryParameters['page'], '2');

      await controller.setRepresentative('rep-1');
      expect(controller.records.single.representativeId, 'rep-1');
      expect(
        adapter.requests[2].uri.queryParameters['representativeId'],
        'rep-1',
      );
      controller.dispose();
    },
  );

  test(
    'company report parsing keeps medicines, notes, and visit date distinct',
    () async {
      adapter.bodies
        ..clear()
        ..add(
          jsonEncode([
            {
              'reportId': 4,
              'versionNumber': 2,
              'status': 'PendingReview',
              'submittedAtUtc': '2026-12-02T10:00:00Z',
              'visitId': 8,
              'visitStartedAtUtc': '2026-12-01T10:00:00Z',
              'summary': 'Discussed treatment availability.',
              'notes': 'Customer asked for updated material.',
              'nextStep': 'Send follow-up information.',
              'reviewedAtUtc': null,
              'reviewComment': null,
              'evaluationId': null,
              'evaluationScore': null,
              'evaluationComment': null,
              'customer': {'name': 'Client One'},
              'representative': {'fullName': 'Rep One'},
              'medicines': [
                {'medicineId': 5, 'name': 'Med A'},
                {'medicineId': 6, 'name': 'Med B'},
              ],
            },
          ]),
        );
      final controller = ReportController(companyRepository: repository);
      await controller.load();

      final report = controller.filteredRecords.single;
      expect(report.visitDate, DateTime.utc(2026, 12, 1, 10));
      expect(report.productsDiscussed, 'Med A, Med B');
      expect(report.notes, 'Customer asked for updated material.');
      expect(report.feedback, 'Send follow-up information.');
      expect(report.versionNumber, 2);
      expect(report.status, ReportStatus.pending);
      controller.dispose();
    },
  );

  test(
    'performance aggregates remain available for historical date ranges',
    () async {
      final performanceAdapter = _QueueAdapter([
        jsonEncode([
          {
            'representativeId': 'rep-1',
            'representativeName': 'Rep One',
            'totalVisits': 12,
            'completedVisits': 10,
            'abandonedVisits': 2,
            'onTimeRate': 75.0,
            'averageRating': 4.5,
            'pendingReports': 1,
            'approvedReports': 8,
          },
        ]),
        jsonEncode([
          {
            'date': '2024-03-01',
            'totalVisits': 3,
            'completedVisits': 2,
            'onTimeVisits': 2,
            'averageRating': 4.0,
          },
        ]),
      ]);
      final apiClient = ApiClient(
        tokenStorage: TokenStorage(storage: _MemoryStore()),
        baseUrl: 'http://localhost',
        dioOverride: Dio()..httpClientAdapter = performanceAdapter,
      );
      final controller = PerformanceController(
        entries: const [],
        today: DateTime(2024, 3, 5),
        apiMode: true,
        companyRepository: CompanyRepository(apiClient: apiClient),
      );
      controller.selectDateRange(DateTime(2024, 3, 1), DateTime(2024, 3, 5));

      expect(await controller.load(), isTrue);
      expect(controller.totalVisits, 12);
      expect(controller.topPerformers.single.representativeName, 'Rep One');
      expect(controller.trendValues, [3.0]);
      controller.dispose();
    },
  );

  test(
    'company settings and notifications use the Backend contracts',
    () async {
      adapter.bodies
        ..clear()
        ..add(
          '{"id":7,"name":"Northstar Health","timeZoneId":"Africa/Cairo","isActive":true}',
        )
        ..add(
          '{"id":7,"name":"Northstar Health","timeZoneId":"Africa/Cairo","isActive":true}',
        )
        ..add(
          '{"language":"English","reportFormat":"PDF","emailNotifications":true,"taskNotifications":true}',
        )
        ..add(
          '{"language":"Arabic","reportFormat":"PDF","emailNotifications":true,"taskNotifications":true}',
        )
        ..add(
          '{"items":[{"id":18,"title":"Task assigned","message":"Task 18 was created and assigned.","category":"tasks","isRead":false,"createdAtUtc":"2026-12-17T10:00:00Z"}],"unreadCount":1,"page":2,"pageSize":5,"totalCount":6}',
        )
        ..add('{}')
        ..add('{}');

      final profile = await repository.getCompanyProfile();
      expect(profile.name, 'Northstar Health');
      expect(profile.timeZoneId, 'Africa/Cairo');
      expect(profile.isActive, isTrue);

      await repository.updateCompanyProfile(
        name: profile.name,
        timeZoneId: profile.timeZoneId,
      );
      expect(adapter.requests[1].data, {
        'name': 'Northstar Health',
        'timeZoneId': 'Africa/Cairo',
      });

      final defaults = await repository.getPreferences();
      expect(defaults.language, 'English');
      expect(defaults.taskNotifications, isTrue);
      final updated = await repository.updatePreferences(language: 'Arabic');
      expect(updated.language, 'Arabic');
      expect(adapter.requests[3].data, {
        'language': 'Arabic',
        'reportFormat': null,
        'emailNotifications': null,
        'taskNotifications': null,
      });

      final notifications = await repository.listNotifications(
        unread: true,
        category: 'tasks',
        page: 2,
        pageSize: 5,
      );
      expect(notifications.items.single.id, 18);
      expect(notifications.unreadCount, 1);
      expect(adapter.requests[4].uri.queryParameters, {
        'unread': 'true',
        'category': 'tasks',
        'page': '2',
        'pageSize': '5',
      });

      await repository.markNotificationRead(18);
      await repository.markAllNotificationsRead();
      expect(
        adapter.requests[5].uri.path,
        '/api/company-admin/notifications/18/read',
      );
      expect(
        adapter.requests[6].uri.path,
        '/api/company-admin/notifications/read-all',
      );
    },
  );

  test('malformed settings and notifications fail instead of defaulting', () {
    expect(
      () => CompanyProfileDto.fromJson({'id': 7, 'name': 'Northstar'}),
      throwsFormatException,
    );
    expect(
      () => CompanyPreferenceDto.fromJson({
        'language': 'Klingon',
        'reportFormat': 'PDF',
        'emailNotifications': true,
        'taskNotifications': true,
      }),
      throwsFormatException,
    );
    expect(
      () => NotificationPageDto.fromJson({'items': [], 'unreadCount': 0}),
      throwsFormatException,
    );
  });
}
