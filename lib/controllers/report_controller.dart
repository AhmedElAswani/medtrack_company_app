import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../data/mock_visit_reports.dart';
import '../models/visit_report.dart';
import '../repositories/company_repository.dart';

class ReportController extends ChangeNotifier {
  ReportController({this.pageSize = 5, CompanyRepository? companyRepository})
    : _companyRepository = companyRepository,
      _records = companyRepository == null
          ? List.of(MockVisitReports.records)
          : <VisitReport>[];

  final int pageSize;
  final CompanyRepository? _companyRepository;
  final List<VisitReport> _records;
  String _query = '';
  ReportFilter _filter = ReportFilter.all;
  int _currentPage = 0;

  String get query => _query;
  ReportFilter get filter => _filter;
  int get currentPage => _currentPage;
  bool _isLoading = false;
  String? _error;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get usesApi => _companyRepository != null;

  List<VisitReport> get filteredRecords {
    final normalizedQuery = _query.trim().toLowerCase();
    return _records
        .where((report) {
          if (_filter != ReportFilter.all &&
              report.status.name != _filter.name) {
            return false;
          }
          if (normalizedQuery.isEmpty) {
            return true;
          }
          return [
            report.representativeName,
            report.customerName,
            report.summary,
            report.productsDiscussed,
          ].any((value) => value.toLowerCase().contains(normalizedQuery));
        })
        .toList(growable: false);
  }

  List<VisitReport> get pageRecords {
    final records = filteredRecords;
    final start = _currentPage * pageSize;
    final end = math.min(start + pageSize, records.length);
    if (start >= records.length) {
      return const [];
    }
    return records.sublist(start, end);
  }

  int get pageCount => math.max(1, (filteredRecords.length / pageSize).ceil());

  int get rangeStart =>
      filteredRecords.isEmpty ? 0 : _currentPage * pageSize + 1;

  int get rangeEnd =>
      math.min((_currentPage + 1) * pageSize, filteredRecords.length);

  Future<void> load() async {
    final repository = _companyRepository;
    if (repository == null) {
      return;
    }
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final reports = await repository.listReports();
      _records
        ..clear()
        ..addAll(
          reports.map(
            (report) => VisitReport(
              id: report.reportId.toString(),
              representativeName: report.representativeName,
              customerName: report.customerName,
              visitDate: report.visitStartedAt,
              summary: report.summary,
              productsDiscussed: report.medicines.isEmpty
                  ? 'None listed'
                  : report.medicines
                        .map((medicine) => medicine.name)
                        .join(', '),
              feedback: report.nextStep ?? '',
              status: switch (report.status.toLowerCase()) {
                'approved' => ReportStatus.approved,
                'revisionrequested' ||
                'needsrevision' => ReportStatus.needsRevision,
                _ => ReportStatus.pending,
              },
              revisionNote: report.reviewComment,
              notes: report.notes,
              evaluationScore: report.evaluationScore,
              evaluationComment: report.evaluationComment,
              versionNumber: report.versionNumber,
            ),
          ),
        );
      _currentPage = 0;
    } catch (error) {
      _error = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> approve(String id, {required int score, String? comment}) async {
    final repository = _companyRepository;
    if (repository == null) {
      review(id, ReportStatus.approved);
      return true;
    }
    try {
      final reportId = int.tryParse(id);
      if (reportId == null) {
        throw const FormatException('Report ID is invalid.');
      }
      await repository.approveReport(reportId, score: score, comment: comment);
      await load();
      return _error == null;
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> requestRevision(String id, {required String reason}) async {
    final repository = _companyRepository;
    if (repository == null) {
      review(id, ReportStatus.needsRevision, revisionNote: reason);
      return true;
    }
    try {
      final reportId = int.tryParse(id);
      if (reportId == null) {
        throw const FormatException('Report ID is invalid.');
      }
      await repository.requestReportRevision(reportId, reason: reason);
      await load();
      return _error == null;
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return false;
    }
  }

  void setQuery(String query) {
    if (_query == query) {
      return;
    }
    _query = query;
    _currentPage = 0;
    notifyListeners();
  }

  void setFilter(ReportFilter filter) {
    if (_filter == filter) {
      return;
    }
    _filter = filter;
    _currentPage = 0;
    notifyListeners();
  }

  void goToPage(int page) {
    if (page < 0 || page >= pageCount) {
      throw RangeError.range(page, 0, pageCount - 1, 'page');
    }
    if (_currentPage == page) {
      return;
    }
    _currentPage = page;
    notifyListeners();
  }

  void review(String id, ReportStatus status, {String? revisionNote}) {
    final index = _records.indexWhere((report) => report.id == id);
    if (index < 0) {
      throw StateError('Report $id was not found.');
    }
    _records[index] = _records[index].copyWith(
      status: status,
      revisionNote: revisionNote,
      clearRevisionNote: status != ReportStatus.needsRevision,
    );
    _currentPage = math.min(_currentPage, pageCount - 1);
    notifyListeners();
  }
}
