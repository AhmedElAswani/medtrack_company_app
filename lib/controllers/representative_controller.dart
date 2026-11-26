import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../data/mock_representatives.dart';
import '../models/directory_filter.dart';
import '../models/representative_record.dart';

class RepresentativeController extends ChangeNotifier {
  RepresentativeController({this.pageSize = 5})
    : _records = List.of(MockRepresentatives.records),
      _nextId = MockRepresentatives.records.length + 1;

  final int pageSize;
  final List<RepresentativeRecord> _records;
  int _nextId;
  String _query = '';
  DirectoryFilter _filter = DirectoryFilter.all;
  int _currentPage = 0;

  String get query => _query;
  DirectoryFilter get filter => _filter;
  int get currentPage => _currentPage;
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
