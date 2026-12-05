import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../data/mock_representatives.dart';
import '../models/directory_filter.dart';
import '../models/representative_record.dart';
import '../models/company_repository_dtos.dart';
import '../repositories/company_repository.dart';

class RepresentativeController extends ChangeNotifier {
  RepresentativeController({
    this.pageSize = 5,
    CompanyRepository? companyRepository,
  }) : _companyRepository = companyRepository,
       _records = companyRepository == null
           ? List.of(MockRepresentatives.records)
           : <RepresentativeRecord>[],
       _nextId = companyRepository == null
           ? MockRepresentatives.records.length + 1
           : 1;

  final int pageSize;
  final CompanyRepository? _companyRepository;
  final List<RepresentativeRecord> _records;
  int _nextId;
  String _query = '';
  DirectoryFilter _filter = DirectoryFilter.all;
  int _currentPage = 0;

  String get query => _query;
  DirectoryFilter get filter => _filter;
  int get currentPage => _currentPage;
  bool get usesApi => _companyRepository != null;
  bool _isLoading = false;
  String? _error;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? _invitationNotice;
  String? _manualInvitationUrl;
  String? get invitationNotice => _invitationNotice;
  String? get manualInvitationUrl => _manualInvitationUrl;
  List<RepresentativeRecord> get records => List.unmodifiable(_records);
  List<RepresentativeRecord> get assignableRecords =>
      _records.where((record) => !record.archived).toList(growable: false);

  RepresentativeRecord recordById(String id) {
    for (final record in _records) {
      if (record.id == id) {
        return record;
      }
    }
    throw StateError('Representative $id was not found.');
  }

  List<RepresentativeRecord> get filteredRecords {
    final normalizedQuery = _query.trim().toLowerCase();
    return _records
        .where((record) {
          if (record.archived) {
            return false;
          }
          if (_filter == DirectoryFilter.active && !record.isActive) {
            return false;
          }
          if (_filter == DirectoryFilter.inactive && record.isActive) {
            return false;
          }
          if (normalizedQuery.isEmpty) {
            return true;
          }
          return [
            record.name,
            record.email,
            record.phone,
            record.city,
          ].any((value) => value.toLowerCase().contains(normalizedQuery));
        })
        .toList(growable: false);
  }

  List<RepresentativeRecord> get pageRecords {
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
      final representatives = await repository.listRepresentatives();
      final performance = await repository.getPerformance();
      final performanceByRepresentative = {
        for (final item in performance) item.representativeId: item,
      };
      _records
        ..clear()
        ..addAll(
          representatives.map(
            (item) => _fromApi(
              item,
              performance: performanceByRepresentative[item.userId],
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

  Future<bool> createApi({
    required String email,
    required String fullName,
    String? phoneNumber,
  }) async {
    if (_companyRepository == null) {
      return false;
    }
    _error = null;
    _invitationNotice = null;
    _manualInvitationUrl = null;
    try {
      final data = await _companyRepository.createRepresentative(
        email: email,
        fullName: fullName,
        phoneNumber: phoneNumber,
      );
      _invitationNotice = _deliveryMessage(data.deliveryStatus);
      _manualInvitationUrl = data.manualInvitationUrl;
      _upsertApiRecord(
        RepresentativeRecord(
          id: data.userId,
          name: data.fullName,
          phone: data.phoneNumber ?? '',
          email: data.email ?? '',
          city: '',
          isActive: data.isActive,
          visits: 0,
          successRate: 0,
          rating: 0,
          invitationPending: data.isInvitationPending,
        ),
      );
      await load();
      return true;
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> resendInvitationApi(RepresentativeRecord record) async {
    final repository = _companyRepository;
    if (repository == null) return false;
    _error = null;
    _invitationNotice = null;
    _manualInvitationUrl = null;
    try {
      final result = await repository.resendRepresentativeInvitation(record.id);
      _invitationNotice = _deliveryMessage(result.deliveryStatus);
      _manualInvitationUrl = result.manualInvitationUrl;
      return true;
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateApi(RepresentativeRecord record) async {
    if (_companyRepository == null) {
      update(record);
      return true;
    }
    try {
      final updated = await _companyRepository.updateRepresentative(
        record.id,
        fullName: record.name,
        phoneNumber: record.phone,
      );
      _upsertApiRecord(_fromApi(updated, performance: _performanceOf(record)));
      return true;
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deactivateApi(RepresentativeRecord record) async {
    if (_companyRepository == null) {
      archive(record.id);
      return true;
    }
    try {
      await _companyRepository.deactivateRepresentative(record.id);
      _upsertApiRecord(record.copyWith(isActive: false, archived: false));
      return true;
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> activateApi(RepresentativeRecord record) async {
    final repository = _companyRepository;
    if (repository == null) {
      update(record.copyWith(isActive: true, archived: false));
      return true;
    }
    try {
      await repository.activateRepresentative(record.id);
      _upsertApiRecord(record.copyWith(isActive: true, archived: false));
      return true;
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return false;
    }
  }

  RepresentativeRecord _fromApi(
    RepresentativeDto data, {
    PerformanceDto? performance,
  }) {
    return RepresentativeRecord(
      id: data.userId,
      name: data.fullName,
      phone: data.phoneNumber ?? '',
      email: data.email ?? '',
      city: '',
      isActive: data.isActive,
      visits: performance?.totalVisits ?? 0,
      successRate: performance == null || performance.totalVisits == 0
          ? 0
          : (performance.completedVisits * 100 / performance.totalVisits)
                .round(),
      rating: performance?.averageRating ?? 0,
      invitationPending: data.isInvitationPending,
    );
  }

  String _deliveryMessage(String status) => switch (status) {
    'sent' => 'Invitation email sent to the representative.',
    'manualRequired' => 'Invitation created. Email delivery is not configured; use the manual link if shown.',
    _ => 'Invitation created, but the email could not be sent.',
  };

  PerformanceDto? _performanceOf(RepresentativeRecord record) {
    final visits = record.visits ?? 0;
    return visits == 0
        ? null
        : PerformanceDto(
            representativeId: record.id,
            representativeName: record.name,
            totalVisits: visits,
            completedVisits: ((record.successRate ?? 0) * visits / 100).round(),
            abandonedVisits: 0,
            onTimeRate: 0,
            averageRating: record.rating ?? 0,
            pendingReports: 0,
            approvedReports: 0,
          );
  }

  void _upsertApiRecord(RepresentativeRecord record) {
    final index = _records.indexWhere((candidate) => candidate.id == record.id);
    if (index < 0) {
      _records.insert(0, record);
    } else {
      _records[index] = record;
    }
    notifyListeners();
  }

  void setQuery(String query) {
    if (_query == query) {
      return;
    }
    _query = query;
    _currentPage = 0;
    notifyListeners();
  }

  void setFilter(DirectoryFilter filter) {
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

  RepresentativeRecord add(RepresentativeRecord record) {
    final created = record.copyWith(id: 'rep-${_nextId++}', archived: false);
    _records.add(created);
    notifyListeners();
    return created;
  }

  void update(RepresentativeRecord record) {
    final index = _records.indexWhere((candidate) => candidate.id == record.id);
    if (index < 0) {
      throw StateError('Representative ${record.id} was not found.');
    }
    _records[index] = record;
    _currentPage = math.min(_currentPage, pageCount - 1);
    notifyListeners();
  }

  void archive(String id) {
    final index = _records.indexWhere((record) => record.id == id);
    if (index < 0) {
      throw StateError('Representative $id was not found.');
    }
    _records[index] = _records[index].copyWith(archived: true);
    _currentPage = math.min(_currentPage, pageCount - 1);
    notifyListeners();
  }
}
