import '../models/company_repository_dtos.dart';
import '../services/api_client.dart';

class CompanyRepository {
  CompanyRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  Future<List<RepresentativeDto>> listRepresentatives() async {
    return _apiClient.get<List<RepresentativeDto>>(
      '/api/company-admin/representatives',
      parser: (data) => (data as List)
          .whereType<Map>()
          .map(
            (item) =>
                RepresentativeDto.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(growable: false),
    );
  }

  Future<RepresentativeInvitationDto> createRepresentative({
    required String email,
    required String fullName,
    String? phoneNumber,
    String? employeeCode,
  }) async {
    return _apiClient.post<RepresentativeInvitationDto>(
      '/api/company-admin/representatives',
      {
        'email': email,
        'fullName': fullName,
        'phoneNumber': phoneNumber,
        'employeeCode': employeeCode,
      },
      parser: (value) => RepresentativeInvitationDto.fromJson(
        Map<String, dynamic>.from(value as Map),
      ),
    );
  }

  Future<RepresentativeInvitationDto> resendRepresentativeInvitation(
    String userId,
  ) async {
    return _apiClient.post<RepresentativeInvitationDto>(
      '/api/company-admin/representatives/$userId/invitation',
      const {},
      parser: (value) => RepresentativeInvitationDto.fromJson(
        Map<String, dynamic>.from(value as Map),
      ),
    );
  }

  Future<RepresentativeDto> updateRepresentative(
    String userId, {
    required String fullName,
    String? phoneNumber,
    String? employeeCode,
  }) async {
    return _apiClient.put<RepresentativeDto>(
      '/api/company-admin/representatives/$userId',
      {
        'fullName': fullName,
        'phoneNumber': phoneNumber,
        'employeeCode': employeeCode,
      },
      parser: (value) =>
          RepresentativeDto.fromJson(Map<String, dynamic>.from(value as Map)),
    );
  }

  Future<void> deactivateRepresentative(String userId) {
    return _apiClient.postVoid(
      '/api/company-admin/representatives/$userId/deactivate',
      const {},
    );
  }

  Future<void> activateRepresentative(String userId) {
    return _apiClient.postVoid(
      '/api/company-admin/representatives/$userId/activate',
      const {},
    );
  }

  Future<List<RepresentativeMedicineDto>> listRepresentativeMedicines(
    String representativeId,
  ) async {
    return _apiClient.get<List<RepresentativeMedicineDto>>(
      '/api/company-admin/representatives/$representativeId/medicines',
      parser: (data) => (data as List)
          .whereType<Map>()
          .map(
            (item) => RepresentativeMedicineDto.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(growable: false),
    );
  }

  Future<void> assignMedicine(String representativeId, int medicineId) {
    return _apiClient.postVoid(
      '/api/company-admin/representatives/$representativeId/medicines/$medicineId',
      const {},
    );
  }

  Future<void> removeMedicineAssignment(
    String representativeId,
    int medicineId,
  ) {
    return _apiClient.delete(
      '/api/company-admin/representatives/$representativeId/medicines/$medicineId',
    );
  }

  Future<List<ClientDto>> listClients() async {
    return _apiClient.get<List<ClientDto>>(
      '/api/company-admin/clients',
      parser: (data) => (data as List)
          .whereType<Map>()
          .map((item) => ClientDto.fromJson(Map<String, dynamic>.from(item)))
          .toList(growable: false),
    );
  }

  Future<ClientDto> createClient({
    required String name,
    String? address,
    String? phone,
    required double latitude,
    required double longitude,
  }) => _apiClient.post<ClientDto>(
    '/api/company-admin/clients',
    {
      'name': name,
      'address': address,
      'phone': phone,
      'latitude': latitude,
      'longitude': longitude,
    },
    parser: (value) =>
        ClientDto.fromJson(Map<String, dynamic>.from(value as Map)),
  );

  Future<ClientDto> updateClient(
    int clientId, {
    required String name,
    String? address,
    String? phone,
  }) async {
    return _apiClient.put<ClientDto>(
      '/api/company-admin/clients/$clientId',
      {'name': name, 'address': address, 'phone': phone},
      parser: (value) =>
          ClientDto.fromJson(Map<String, dynamic>.from(value as Map)),
    );
  }

  Future<ClientDto> updateClientLocation(
    int clientId, {
    required double latitude,
    required double longitude,
  }) async {
    return _apiClient.put<ClientDto>(
      '/api/company-admin/clients/$clientId/location',
      {'latitude': latitude, 'longitude': longitude},
      parser: (value) =>
          ClientDto.fromJson(Map<String, dynamic>.from(value as Map)),
    );
  }

  Future<void> deactivateClient(int clientId) {
    return _apiClient.postVoid(
      '/api/company-admin/clients/$clientId/deactivate',
      const {},
    );
  }

  Future<void> activateClient(int clientId) {
    return _apiClient.postVoid(
      '/api/company-admin/clients/$clientId/activate',
      const {},
    );
  }

  Future<List<MedicineDto>> listMedicines() async {
    return _apiClient.get<List<MedicineDto>>(
      '/api/company-admin/medicines',
      parser: (data) => (data as List)
          .whereType<Map>()
          .map((item) => MedicineDto.fromJson(Map<String, dynamic>.from(item)))
          .toList(growable: false),
    );
  }

  Future<MedicineDto> createMedicine({
    required String name,
    String? strength,
    String? dosageForm,
    String? description,
  }) async {
    return _apiClient.post<MedicineDto>(
      '/api/company-admin/medicines',
      {
        'name': name,
        'strength': strength,
        'dosageForm': dosageForm,
        'description': description,
      },
      parser: (data) =>
          MedicineDto.fromJson(Map<String, dynamic>.from(data as Map)),
    );
  }

  Future<MedicineDto> updateMedicine(
    int medicineId, {
    required String name,
    String? strength,
    String? dosageForm,
    String? description,
  }) async {
    return _apiClient.put<MedicineDto>(
      '/api/company-admin/medicines/$medicineId',
      {
        'name': name,
        'strength': strength,
        'dosageForm': dosageForm,
        'description': description,
      },
      parser: (data) =>
          MedicineDto.fromJson(Map<String, dynamic>.from(data as Map)),
    );
  }

  Future<void> deactivateMedicine(int medicineId) {
    return _apiClient.postVoid(
      '/api/company-admin/medicines/$medicineId/deactivate',
      const {},
    );
  }

  Future<List<TaskDto>> listTasks() async {
    return _apiClient.get<List<TaskDto>>(
      '/api/company-admin/tasks',
      parser: (data) => (data as List)
          .whereType<Map>()
          .map((item) => TaskDto.fromJson(Map<String, dynamic>.from(item)))
          .toList(growable: false),
    );
  }

  Future<TaskDto> getTask(int taskId) async {
    return _apiClient.get<TaskDto>(
      '/api/company-admin/tasks/$taskId',
      parser: (data) =>
          TaskDto.fromJson(Map<String, dynamic>.from(data as Map)),
    );
  }

  Future<TaskDto> createTask({
    required String representativeId,
    required int clientId,
    required DateTime scheduledDate,
    required List<int> medicineIds,
  }) async {
    final date = scheduledDate.toIso8601String().substring(0, 10);
    return _apiClient.post<TaskDto>(
      '/api/company-admin/tasks',
      {
        'representativeId': representativeId,
        'clientId': clientId,
        'scheduledDate': date,
        'medicineIds': medicineIds,
      },
      parser: (data) =>
          TaskDto.fromJson(Map<String, dynamic>.from(data as Map)),
    );
  }

  Future<TaskDto> updateTask(
    int taskId, {
    required String representativeId,
    required int clientId,
    required DateTime scheduledDate,
    required List<int> medicineIds,
  }) async {
    final date = scheduledDate.toIso8601String().substring(0, 10);
    return _apiClient.put<TaskDto>(
      '/api/company-admin/tasks/$taskId',
      {
        'representativeId': representativeId,
        'clientId': clientId,
        'scheduledDate': date,
        'medicineIds': medicineIds,
      },
      parser: (data) =>
          TaskDto.fromJson(Map<String, dynamic>.from(data as Map)),
    );
  }

  Future<List<PendingReportDto>> listPendingReports() async {
    return _apiClient.get<List<PendingReportDto>>(
      '/api/company-admin/reports/pending',
      parser: (data) => (data as List)
          .whereType<Map>()
          .map(
            (item) =>
                PendingReportDto.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(growable: false),
    );
  }

  Future<List<ReportDto>> listReports() async {
    return _apiClient.get<List<ReportDto>>(
      '/api/company-admin/reports',
      parser: (data) => (data as List)
          .whereType<Map>()
          .map((item) => ReportDto.fromJson(Map<String, dynamic>.from(item)))
          .toList(growable: false),
    );
  }

  Future<void> approveReport(
    int reportId, {
    required int score,
    String? comment,
  }) {
    return _apiClient.postVoid('/api/company-admin/reports/$reportId/approve', {
      'score': score,
      'comment': comment,
    });
  }

  Future<void> requestReportRevision(int reportId, {required String reason}) {
    return _apiClient.postVoid(
      '/api/company-admin/reports/$reportId/request-revision',
      {'reason': reason},
    );
  }

  Future<void> cancelTask(int taskId, {String? reason}) {
    return _apiClient.postVoid('/api/company-admin/tasks/$taskId/cancel', {
      'reason': reason,
    });
  }

  Future<DashboardDto> getDashboard({DateTime? startDate, DateTime? endDate}) {
    final query = <String>[
      if (startDate != null)
        'startDate=${Uri.encodeQueryComponent(startDate.toIso8601String())}',
      if (endDate != null)
        'endDate=${Uri.encodeQueryComponent(endDate.toIso8601String())}',
    ].join('&');
    return _apiClient.get<DashboardDto>(
      '/api/company-admin/dashboard${query.isEmpty ? '' : '?$query'}',
      parser: (data) =>
          DashboardDto.fromJson(Map<String, dynamic>.from(data as Map)),
    );
  }

  Future<VisitPageDto> listVisits({
    String? representativeId,
    int? clientId,
    DateTime? startDate,
    DateTime? endDate,
    int page = 1,
    int pageSize = 20,
  }) {
    final query = <String>[
      if (representativeId != null)
        'representativeId=${Uri.encodeQueryComponent(representativeId)}',
      if (clientId != null) 'clientId=$clientId',
      if (startDate != null)
        'startDate=${Uri.encodeQueryComponent(startDate.toIso8601String())}',
      if (endDate != null)
        'endDate=${Uri.encodeQueryComponent(endDate.toIso8601String())}',
      'page=$page',
      'pageSize=$pageSize',
    ].join('&');
    return _apiClient.get<VisitPageDto>(
      '/api/company-admin/visits?$query',
      parser: (data) =>
          VisitPageDto.fromJson(Map<String, dynamic>.from(data as Map)),
    );
  }

  Future<VisitDto> getVisit(int visitId) {
    return _apiClient.get<VisitDto>(
      '/api/company-admin/visits/$visitId',
      parser: (data) =>
          VisitDto.fromJson(Map<String, dynamic>.from(data as Map)),
    );
  }

  Future<List<PerformanceDto>> getPerformance({
    DateTime? startDate,
    DateTime? endDate,
  }) {
    final query = <String>[
      if (startDate != null)
        'startDate=${Uri.encodeQueryComponent(startDate.toIso8601String())}',
      if (endDate != null)
        'endDate=${Uri.encodeQueryComponent(endDate.toIso8601String())}',
    ].join('&');
    return _apiClient.get<List<PerformanceDto>>(
      '/api/company-admin/performance${query.isEmpty ? '' : '?$query'}',
      parser: (data) => (data as List)
          .whereType<Map>()
          .map(
            (item) => PerformanceDto.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(growable: false),
    );
  }

  Future<List<PerformanceTrendDto>> getPerformanceTrend({
    DateTime? startDate,
    DateTime? endDate,
  }) {
    final query = <String>[
      if (startDate != null)
        'startDate=${Uri.encodeQueryComponent(startDate.toIso8601String())}',
      if (endDate != null)
        'endDate=${Uri.encodeQueryComponent(endDate.toIso8601String())}',
    ].join('&');
    return _apiClient.get<List<PerformanceTrendDto>>(
      '/api/company-admin/performance/trend${query.isEmpty ? '' : '?$query'}',
      parser: (data) => (data as List)
          .whereType<Map>()
          .map(
            (item) =>
                PerformanceTrendDto.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(growable: false),
    );
  }

  Future<NotificationPageDto> listNotifications({
    bool? unread,
    String? category,
    int page = 1,
    int pageSize = 20,
  }) {
    final query = <String>[
      if (unread != null) 'unread=$unread',
      if (category != null) 'category=${Uri.encodeQueryComponent(category)}',
      'page=$page',
      'pageSize=$pageSize',
    ].join('&');
    return _apiClient.get<NotificationPageDto>(
      '/api/company-admin/notifications?$query',
      parser: (data) =>
          NotificationPageDto.fromJson(Map<String, dynamic>.from(data as Map)),
    );
  }

  Future<void> markNotificationRead(int notificationId) => _apiClient.postVoid(
    '/api/company-admin/notifications/$notificationId/read',
    const {},
  );

  Future<void> markAllNotificationsRead() => _apiClient.postVoid(
    '/api/company-admin/notifications/read-all',
    const {},
  );

  Future<CompanyProfileDto> getCompanyProfile() =>
      _apiClient.get<CompanyProfileDto>(
        '/api/company-admin/company/profile',
        parser: (data) =>
            CompanyProfileDto.fromJson(Map<String, dynamic>.from(data as Map)),
      );

  Future<CompanyProfileDto> updateCompanyProfile({
    required String name,
    required String timeZoneId,
    String? contactEmail,
    String? contactPhone,
    String? address,
    String? licenseNumber,
  }) => _apiClient.put<CompanyProfileDto>(
    '/api/company-admin/company/profile',
    {
      'name': name,
      'timeZoneId': timeZoneId,
      'contactEmail': contactEmail,
      'contactPhone': contactPhone,
      'address': address,
      'licenseNumber': licenseNumber,
    },
    parser: (data) =>
        CompanyProfileDto.fromJson(Map<String, dynamic>.from(data as Map)),
  );

  Future<CompanyPreferenceDto> getPreferences() =>
      _apiClient.get<CompanyPreferenceDto>(
        '/api/company-admin/preferences',
        parser: (data) => CompanyPreferenceDto.fromJson(
          Map<String, dynamic>.from(data as Map),
        ),
      );

  Future<CompanyPreferenceDto> updatePreferences({
    String? language,
    String? reportFormat,
    bool? emailNotifications,
    bool? taskNotifications,
  }) => _apiClient.put<CompanyPreferenceDto>(
    '/api/company-admin/preferences',
    {
      'language': language,
      'reportFormat': reportFormat,
      'emailNotifications': emailNotifications,
      'taskNotifications': taskNotifications,
    },
    parser: (data) =>
        CompanyPreferenceDto.fromJson(Map<String, dynamic>.from(data as Map)),
  );
}
