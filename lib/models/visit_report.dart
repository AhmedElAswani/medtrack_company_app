enum ReportStatus { pending, approved, needsRevision }

enum ReportFilter { all, pending, approved, needsRevision }

extension ReportFilterLabel on ReportFilter {
  String get label => switch (this) {
    ReportFilter.all => 'All',
    ReportFilter.pending => 'Pending',
    ReportFilter.approved => 'Approved',
    ReportFilter.needsRevision => 'Needs Revision',
  };
}

extension ReportStatusLabel on ReportStatus {
  String get label => switch (this) {
    ReportStatus.pending => 'Pending',
    ReportStatus.approved => 'Approved',
    ReportStatus.needsRevision => 'Needs Revision',
  };
}

class VisitReport {
  const VisitReport({
    required this.id,
    required this.representativeName,
    required this.customerName,
    required this.visitDate,
    required this.summary,
    required this.productsDiscussed,
    required this.feedback,
    this.status = ReportStatus.pending,
    this.revisionNote,
    this.notes,
    this.evaluationScore,
    this.evaluationComment,
    this.versionNumber = 1,
  });

  final String id;
  final String representativeName;
  final String customerName;
  final DateTime visitDate;
  final String summary;
  final String productsDiscussed;
  final String feedback;
  final ReportStatus status;
  final String? revisionNote;
  final String? notes;
  final int? evaluationScore;
  final String? evaluationComment;
  final int versionNumber;

  VisitReport copyWith({
    ReportStatus? status,
    String? revisionNote,
    bool clearRevisionNote = false,
    String? notes,
    int? evaluationScore,
    String? evaluationComment,
    int? versionNumber,
  }) {
    return VisitReport(
      id: id,
      representativeName: representativeName,
      customerName: customerName,
      visitDate: visitDate,
      summary: summary,
      productsDiscussed: productsDiscussed,
      feedback: feedback,
      status: status ?? this.status,
      revisionNote: clearRevisionNote
          ? null
          : revisionNote ?? this.revisionNote,
      notes: notes ?? this.notes,
      evaluationScore: evaluationScore ?? this.evaluationScore,
      evaluationComment: evaluationComment ?? this.evaluationComment,
      versionNumber: versionNumber ?? this.versionNumber,
    );
  }
}
