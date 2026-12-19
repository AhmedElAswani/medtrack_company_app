class RepresentativeDto {
  const RepresentativeDto({
    required this.userId,
    required this.fullName,
    required this.isActive,
    this.isInvitationPending = false,
    this.email,
    this.phoneNumber,
    this.employeeCode,
  });

  final String userId;
  final String? email;
  final String fullName;
  final String? phoneNumber;
  final String? employeeCode;
  final bool isActive;
  final bool isInvitationPending;

  factory RepresentativeDto.fromJson(Map<String, dynamic> json) {
    return RepresentativeDto(
      userId: json['userId'] as String,
      email: json['email'] as String?,
      fullName: json['fullName'] as String,
      phoneNumber: json['phoneNumber'] as String?,
      employeeCode: json['employeeCode'] as String?,
      isActive: json['isActive'] as bool,
      isInvitationPending: json['isInvitationPending'] as bool? ?? false,
    );
  }
}

class RepresentativeInvitationDto {
  const RepresentativeInvitationDto({
    required this.userId,
    required this.email,
    required this.fullName,
    required this.isActive,
    required this.isInvitationPending,
    required this.deliveryStatus,
    this.phoneNumber,
    this.employeeCode,
    this.manualInvitationUrl,
  });

  final String userId;
  final String? email;
  final String fullName;
  final String? phoneNumber;
  final String? employeeCode;
  final bool isActive;
  final bool isInvitationPending;
  final String deliveryStatus;
  final String? manualInvitationUrl;

  factory RepresentativeInvitationDto.fromJson(Map<String, dynamic> json) =>
      RepresentativeInvitationDto(
        userId: json['userId'] as String,
        email: json['email'] as String?,
        fullName: json['fullName'] as String,
        phoneNumber: json['phoneNumber'] as String?,
        employeeCode: json['employeeCode'] as String?,
        isActive: json['isActive'] as bool,
        isInvitationPending: json['isInvitationPending'] as bool,
        deliveryStatus: json['deliveryStatus'] as String,
        manualInvitationUrl: json['manualInvitationUrl'] as String?,
      );
}

class DashboardDto {
  const DashboardDto({
    required this.totalRepresentatives,
    required this.activeRepresentatives,
    required this.totalClients,
    required this.activeClients,
    required this.totalMedicines,
    required this.activeMedicines,
    required this.totalTasks,
    required this.scheduledTasks,
    required this.completedTasks,
    required this.cancelledTasks,
    required this.overdueTasks,
    required this.totalVisits,
    required this.inProgressVisits,
    required this.completedVisits,
    required this.abandonedVisits,
    required this.pendingReports,
    required this.approvedReports,
    required this.revisionReports,
  });

  final int totalRepresentatives;
  final int activeRepresentatives;
  final int totalClients;
  final int activeClients;
  final int totalMedicines;
  final int activeMedicines;
  final int totalTasks;
  final int scheduledTasks;
  final int completedTasks;
  final int cancelledTasks;
  final int overdueTasks;
  final int totalVisits;
  final int inProgressVisits;
  final int completedVisits;
  final int abandonedVisits;
  final int pendingReports;
  final int approvedReports;
  final int revisionReports;

  factory DashboardDto.fromJson(Map<String, dynamic> json) => DashboardDto(
    totalRepresentatives: json['totalRepresentatives'] as int,
    activeRepresentatives: json['activeRepresentatives'] as int,
    totalClients: json['totalClients'] as int,
    activeClients: json['activeClients'] as int,
    totalMedicines: json['totalMedicines'] as int,
    activeMedicines: json['activeMedicines'] as int,
    totalTasks: json['totalTasks'] as int,
    scheduledTasks: json['scheduledTasks'] as int,
    completedTasks: json['completedTasks'] as int,
    cancelledTasks: json['cancelledTasks'] as int,
    overdueTasks: json['overdueTasks'] as int,
    totalVisits: json['totalVisits'] as int,
    inProgressVisits: json['inProgressVisits'] as int,
    completedVisits: json['completedVisits'] as int,
    abandonedVisits: json['abandonedVisits'] as int,
    pendingReports: json['pendingReports'] as int,
    approvedReports: json['approvedReports'] as int,
    revisionReports: json['revisionReports'] as int,
  );
}

class VisitDto {
  const VisitDto({
    required this.id,
    required this.taskId,
    required this.representativeId,
    required this.representativeName,
    required this.clientId,
    required this.clientName,
    required this.startedAt,
    required this.status,
    this.completedAt,
    this.abandonedAt,
    this.durationMinutes,
    this.abandonReason,
  });

  final int id;
  final int taskId;
  final String representativeId;
  final String representativeName;
  final int clientId;
  final String clientName;
  final DateTime startedAt;
  final DateTime? completedAt;
  final DateTime? abandonedAt;
  final String status;
  final int? durationMinutes;
  final String? abandonReason;

  factory VisitDto.fromJson(Map<String, dynamic> json) => VisitDto(
    id: json['id'] as int,
    taskId: json['taskId'] as int,
    representativeId: json['representativeId'] as String,
    representativeName: json['representativeName'] as String? ?? '',
    clientId: json['clientId'] as int,
    clientName: json['clientName'] as String? ?? '',
    startedAt: DateTime.parse(json['startedAtUtc'] as String),
    completedAt: json['completedAtUtc'] == null
        ? null
        : DateTime.parse(json['completedAtUtc'] as String),
    abandonedAt: json['abandonedAtUtc'] == null
        ? null
        : DateTime.parse(json['abandonedAtUtc'] as String),
    status: json['status'] as String? ?? '',
    durationMinutes: json['durationMinutes'] as int?,
    abandonReason: json['abandonReason'] as String?,
  );
}

class VisitPageDto {
  const VisitPageDto({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalCount,
  });

  final List<VisitDto> items;
  final int page;
  final int pageSize;
  final int totalCount;

  factory VisitPageDto.fromJson(Map<String, dynamic> json) => VisitPageDto(
    items: (json['items'] as List)
        .whereType<Map>()
        .map((item) => VisitDto.fromJson(Map<String, dynamic>.from(item)))
        .toList(growable: false),
    page: json['page'] as int,
    pageSize: json['pageSize'] as int,
    totalCount: json['totalCount'] as int,
  );
}

class PerformanceDto {
  const PerformanceDto({
    required this.representativeId,
    required this.representativeName,
    required this.totalVisits,
    required this.completedVisits,
    required this.abandonedVisits,
    required this.onTimeRate,
    required this.averageRating,
    required this.pendingReports,
    required this.approvedReports,
  });

  final String representativeId;
  final String representativeName;
  final int totalVisits;
  final int completedVisits;
  final int abandonedVisits;
  final double onTimeRate;
  final double averageRating;
  final int pendingReports;
  final int approvedReports;

  factory PerformanceDto.fromJson(Map<String, dynamic> json) => PerformanceDto(
    representativeId: json['representativeId'] as String,
    representativeName: json['representativeName'] as String? ?? '',
    totalVisits: json['totalVisits'] as int,
    completedVisits: json['completedVisits'] as int,
    abandonedVisits: json['abandonedVisits'] as int,
    onTimeRate: (json['onTimeRate'] as num).toDouble(),
    averageRating: (json['averageRating'] as num).toDouble(),
    pendingReports: json['pendingReports'] as int,
    approvedReports: json['approvedReports'] as int,
  );
}

class PerformanceTrendDto {
  const PerformanceTrendDto({
    required this.date,
    required this.totalVisits,
    required this.completedVisits,
    required this.onTimeVisits,
    required this.averageRating,
  });

  final DateTime date;
  final int totalVisits;
  final int completedVisits;
  final int onTimeVisits;
  final double averageRating;

  factory PerformanceTrendDto.fromJson(Map<String, dynamic> json) =>
      PerformanceTrendDto(
        date: DateTime.parse(json['date'] as String),
        totalVisits: json['totalVisits'] as int,
        completedVisits: json['completedVisits'] as int,
        onTimeVisits: json['onTimeVisits'] as int,
        averageRating: (json['averageRating'] as num).toDouble(),
      );
}

class CompanyProfileDto {
  const CompanyProfileDto({
    required this.id,
    required this.name,
    required this.timeZoneId,
    required this.isActive,
  });

  final int id;
  final String name;
  final String timeZoneId;
  final bool isActive;

  factory CompanyProfileDto.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final timeZoneId = json['timeZoneId'];
    final isActive = json['isActive'];
    if (id is! int ||
        name is! String ||
        timeZoneId is! String ||
        isActive is! bool) {
      throw const FormatException('Invalid company profile response.');
    }
    return CompanyProfileDto(
      id: id,
      name: name,
      timeZoneId: timeZoneId,
      isActive: isActive,
    );
  }
}

class CompanyPreferenceDto {
  const CompanyPreferenceDto({
    required this.language,
    required this.reportFormat,
    required this.emailNotifications,
    required this.taskNotifications,
  });

  final String language;
  final String reportFormat;
  final bool emailNotifications;
  final bool taskNotifications;

  factory CompanyPreferenceDto.fromJson(Map<String, dynamic> json) {
    final language = json['language'];
    final reportFormat = json['reportFormat'];
    final emailNotifications = json['emailNotifications'];
    final taskNotifications = json['taskNotifications'];
    if (language is! String ||
        reportFormat is! String ||
        emailNotifications is! bool ||
        taskNotifications is! bool ||
        !const ['English', 'Arabic', 'French'].contains(language) ||
        !const ['PDF', 'CSV', 'Excel'].contains(reportFormat)) {
      throw const FormatException('Invalid company preferences response.');
    }
    return CompanyPreferenceDto(
      language: language,
      reportFormat: reportFormat,
      emailNotifications: emailNotifications,
      taskNotifications: taskNotifications,
    );
  }
}

class NotificationDto {
  const NotificationDto({
    required this.id,
    required this.title,
    required this.message,
    required this.category,
    required this.isRead,
    required this.createdAt,
  });

  final int id;
  final String title;
  final String message;
  final String category;
  final bool isRead;
  final DateTime createdAt;

  factory NotificationDto.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final title = json['title'];
    final message = json['message'];
    final category = json['category'];
    final isRead = json['isRead'];
    final createdAtUtc = json['createdAtUtc'];
    if (id is! int ||
        title is! String ||
        message is! String ||
        category is! String ||
        isRead is! bool ||
        createdAtUtc is! String) {
      throw const FormatException('Invalid notification response.');
    }
    if (!const ['system', 'tasks'].contains(category.toLowerCase())) {
      throw const FormatException('Invalid notification category.');
    }
    return NotificationDto(
      id: id,
      title: title,
      message: message,
      category: category,
      isRead: isRead,
      createdAt: DateTime.parse(createdAtUtc),
    );
  }
}

class NotificationPageDto {
  const NotificationPageDto({
    required this.items,
    required this.unreadCount,
    required this.page,
    required this.pageSize,
    required this.totalCount,
  });

  final List<NotificationDto> items;
  final int unreadCount;
  final int page;
  final int pageSize;
  final int totalCount;

  factory NotificationPageDto.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final unreadCount = json['unreadCount'];
    final page = json['page'];
    final pageSize = json['pageSize'];
    final totalCount = json['totalCount'];
    if (rawItems is! List ||
        unreadCount is! int ||
        page is! int ||
        pageSize is! int ||
        totalCount is! int) {
      throw const FormatException('Invalid notification page response.');
    }
    if (rawItems.any((item) => item is! Map)) {
      throw const FormatException('Invalid notification page items.');
    }
    return NotificationPageDto(
      items: rawItems
          .map(
            (item) => NotificationDto.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(growable: false),
      unreadCount: unreadCount,
      page: page,
      pageSize: pageSize,
      totalCount: totalCount,
    );
  }
}

class ClientDto {
  const ClientDto({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.isActive,
    this.address,
    this.phone,
  });

  final int id;
  final String name;
  final String? address;
  final String? phone;
  final double latitude;
  final double longitude;
  final bool isActive;

  factory ClientDto.fromJson(Map<String, dynamic> json) {
    return ClientDto(
      id: json['id'] as int,
      name: json['name'] as String,
      address: json['address'] as String?,
      phone: json['phone'] as String?,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      isActive: json['isActive'] as bool,
    );
  }
}

class MedicineDto {
  const MedicineDto({
    required this.id,
    required this.name,
    this.strength,
    this.dosageForm,
    this.description,
    required this.isActive,
  });

  final int id;
  final String name;
  final String? strength;
  final String? dosageForm;
  final String? description;
  final bool isActive;

  factory MedicineDto.fromJson(Map<String, dynamic> json) {
    return MedicineDto(
      id: json['id'] as int,
      name: json['name'] as String,
      strength: json['strength'] as String?,
      dosageForm: json['dosageForm'] as String?,
      description: json['description'] as String?,
      isActive: json['isActive'] as bool? ?? false,
    );
  }
}

class RepresentativeMedicineDto {
  const RepresentativeMedicineDto({
    required this.medicineId,
    required this.name,
    required this.isActive,
    this.strength,
    this.dosageForm,
    this.description,
  });

  final int medicineId;
  final String name;
  final String? strength;
  final String? dosageForm;
  final String? description;
  final bool isActive;

  factory RepresentativeMedicineDto.fromJson(Map<String, dynamic> json) {
    return RepresentativeMedicineDto(
      medicineId: json['medicineId'] as int,
      name: json['name'] as String,
      strength: json['strength'] as String?,
      dosageForm: json['dosageForm'] as String?,
      description: json['description'] as String?,
      isActive: json['isActive'] as bool,
    );
  }
}

class TaskDto {
  const TaskDto({
    required this.id,
    required this.representativeId,
    required this.representativeName,
    required this.representativeIsActive,
    required this.clientId,
    required this.clientName,
    this.clientAddress,
    this.clientPhone,
    required this.clientIsActive,
    required this.scheduledDate,
    required this.status,
    this.visitId,
    this.visitStatus,
    required this.medicines,
  });

  final int id;
  final String representativeId;
  final String representativeName;
  final bool representativeIsActive;
  final int clientId;
  final String clientName;
  final String? clientAddress;
  final String? clientPhone;
  final bool clientIsActive;
  final String scheduledDate;
  final String status;
  final int? visitId;
  final String? visitStatus;
  final List<MedicineDto> medicines;

  factory TaskDto.fromJson(Map<String, dynamic> json) {
    final medicines = (json['medicines'] as List? ?? const [])
        .whereType<Map>()
        .map(
          (item) => MedicineDto(
            id: item['medicineId'] as int,
            name: item['name'] as String,
            strength: item['strength'] as String?,
            dosageForm: item['dosageForm'] as String?,
            description: item['description'] as String?,
            isActive: item['isActive'] as bool? ?? false,
          ),
        )
        .toList(growable: false);
    return TaskDto(
      id: json['id'] as int,
      representativeId: json['representativeId'] as String,
      representativeName: json['representativeName'] as String? ?? '',
      representativeIsActive: json['representativeIsActive'] as bool? ?? false,
      clientId: json['clientId'] as int,
      clientName: json['clientName'] as String? ?? '',
      clientAddress: json['clientAddress'] as String?,
      clientPhone: json['clientPhone'] as String?,
      clientIsActive: json['clientIsActive'] as bool? ?? false,
      scheduledDate: json['scheduledDate'] as String? ?? '',
      status: json['status'] as String? ?? '',
      visitId: json['visitId'] as int?,
      visitStatus: json['visitStatus'] as String?,
      medicines: medicines,
    );
  }
}

class ReportMedicineDto {
  const ReportMedicineDto({
    required this.medicineId,
    required this.name,
    this.strength,
    this.dosageForm,
    this.description,
  });

  final int medicineId;
  final String name;
  final String? strength;
  final String? dosageForm;
  final String? description;

  factory ReportMedicineDto.fromJson(Map<String, dynamic> json) {
    return ReportMedicineDto(
      medicineId: json['medicineId'] as int,
      name: json['name'] as String,
      strength: json['strength'] as String?,
      dosageForm: json['dosageForm'] as String?,
      description: json['description'] as String?,
    );
  }
}

class ReportDto {
  const ReportDto({
    required this.reportId,
    required this.versionNumber,
    required this.status,
    required this.submittedAt,
    required this.visitId,
    required this.visitStartedAt,
    required this.summary,
    required this.customerName,
    required this.representativeName,
    required this.medicines,
    this.scheduledDate,
    this.notes,
    this.nextStep,
    this.reviewedAt,
    this.reviewComment,
    this.evaluationId,
    this.evaluationScore,
    this.evaluationComment,
    this.customerAddress,
  });

  final int reportId;
  final int versionNumber;
  final String status;
  final DateTime submittedAt;
  final int visitId;
  final DateTime visitStartedAt;
  final String? scheduledDate;
  final String summary;
  final String? notes;
  final String? nextStep;
  final DateTime? reviewedAt;
  final String? reviewComment;
  final int? evaluationId;
  final int? evaluationScore;
  final String? evaluationComment;
  final String customerName;
  final String? customerAddress;
  final String representativeName;
  final List<ReportMedicineDto> medicines;

  factory ReportDto.fromJson(Map<String, dynamic> json) {
    final customer = json['customer'] as Map? ?? const {};
    final representative = json['representative'] as Map? ?? const {};
    final medicines = (json['medicines'] as List? ?? const [])
        .whereType<Map>()
        .map(
          (item) => ReportMedicineDto.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList(growable: false);
    return ReportDto(
      reportId: json['reportId'] as int,
      versionNumber: json['versionNumber'] as int,
      status: json['status'] as String,
      submittedAt: DateTime.parse(json['submittedAtUtc'] as String),
      visitId: json['visitId'] as int,
      visitStartedAt: DateTime.parse(json['visitStartedAtUtc'] as String),
      scheduledDate: json['scheduledDate'] as String?,
      summary: json['summary'] as String,
      notes: json['notes'] as String?,
      nextStep: json['nextStep'] as String?,
      reviewedAt: _parseDate(json['reviewedAtUtc']),
      reviewComment: json['reviewComment'] as String?,
      evaluationId: json['evaluationId'] as int?,
      evaluationScore: json['evaluationScore'] as int?,
      evaluationComment: json['evaluationComment'] as String?,
      customerName: customer['name'] as String? ?? '',
      customerAddress: customer['address'] as String?,
      representativeName: representative['fullName'] as String? ?? '',
      medicines: medicines,
    );
  }

  static DateTime? _parseDate(Object? value) =>
      value == null ? null : DateTime.parse(value as String);
}

class PendingReportDto {
  const PendingReportDto({
    required this.reportId,
    required this.versionNumber,
    required this.status,
    required this.submittedAt,
    required this.visitId,
    required this.summary,
    this.notes,
    this.nextStep,
    required this.customerId,
    required this.customerName,
    this.customerAddress,
    required this.representativeName,
  });

  final int reportId;
  final int versionNumber;
  final String status;
  final DateTime submittedAt;
  final int visitId;
  final String summary;
  final String? notes;
  final String? nextStep;
  final int customerId;
  final String customerName;
  final String? customerAddress;
  final String representativeName;

  factory PendingReportDto.fromJson(Map<String, dynamic> json) {
    final customer = json['customer'] as Map?;
    final representative = json['representative'] as Map?;
    return PendingReportDto(
      reportId: json['reportId'] as int,
      versionNumber: json['versionNumber'] as int? ?? 1,
      status: json['status'] as String? ?? '',
      submittedAt: DateTime.parse(json['submittedAtUtc'] as String),
      visitId: json['visitId'] as int,
      summary: json['summary'] as String? ?? '',
      notes: json['notes'] as String?,
      nextStep: json['nextStep'] as String?,
      customerId: customer?['id'] as int? ?? 0,
      customerName: customer?['name'] as String? ?? '',
      customerAddress: customer?['address'] as String?,
      representativeName: representative?['fullName'] as String? ?? '',
    );
  }
}
