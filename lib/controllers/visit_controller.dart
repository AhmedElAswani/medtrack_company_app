import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../models/company_repository_dtos.dart';
import '../repositories/company_repository.dart';

class VisitController extends ChangeNotifier {
  VisitController({required this.companyRepository, this.pageSize = 20});

  final CompanyRepository companyRepository;
  final int pageSize;
  List<VisitDto> _records = const [];
  int _totalCount = 0;
  String? _representativeId;
  int? _clientId;
  DateTime? _startDate;
  DateTime? _endDate;
  int _currentPage = 0;
  bool _isLoading = false;
  String? _error;

  List<VisitDto> get records => List.unmodifiable(_records);
  int get totalCount => _totalCount;
  String? get representativeId => _representativeId;
  int? get clientId => _clientId;
  DateTime? get startDate => _startDate;
  DateTime? get endDate => _endDate;
  int get currentPage => _currentPage;
  int get pageCount => math.max(1, (_totalCount / pageSize).ceil());
  int get rangeStart => _totalCount == 0 ? 0 : _currentPage * pageSize + 1;
  int get rangeEnd => math.min((_currentPage + 1) * pageSize, _totalCount);
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final page = await companyRepository.listVisits(
        representativeId: _representativeId,
        clientId: _clientId,
        startDate: _startDate,
        endDate: _endDate,
        page: _currentPage + 1,
        pageSize: pageSize,
      );
      _records = page.items;
      _totalCount = page.totalCount;
    } catch (error) {
      _error = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<VisitDto?> getDetails(int visitId) async {
    _error = null;
    try {
      return await companyRepository.getVisit(visitId);
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return null;
    }
  }

  Future<void> setRepresentative(String? value) async {
    if (_representativeId == value) return;
    _representativeId = value;
    await _reloadFromFirstPage();
  }

  Future<void> setClient(int? value) async {
    if (_clientId == value) return;
    _clientId = value;
    await _reloadFromFirstPage();
  }

  Future<void> setDateRange({DateTime? start, DateTime? end}) async {
    start = start == null ? null : _dateOnly(start);
    end = end == null ? null : _dateOnly(end);
    if (_startDate == start && _endDate == end) return;
    _startDate = start;
    _endDate = end;
    await _reloadFromFirstPage();
  }

  Future<void> goToPage(int page) async {
    if (page < 0 || page >= pageCount) {
      throw RangeError.range(page, 0, pageCount - 1, 'page');
    }
    if (_currentPage == page) return;
    _currentPage = page;
    await load();
  }

  Future<void> _reloadFromFirstPage() async {
    _currentPage = 0;
    await load();
  }

  static DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);
}
