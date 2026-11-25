import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../data/mock_visit_reports.dart';
import '../models/visit_report.dart';

class ReportController extends ChangeNotifier {
  ReportController({this.pageSize = 5})
    : _records = List.of(MockVisitReports.records);

  final int pageSize;
  final List<VisitReport> _records;
  String _query = '';
  ReportFilter _filter = ReportFilter.all;
  int _currentPage = 0;

  String get query => _query;
  ReportFilter get filter => _filter;
  int get currentPage => _currentPage;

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
