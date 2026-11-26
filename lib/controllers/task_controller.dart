import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'customer_controller.dart';
import '../data/mock_tasks.dart';
import '../models/task_record.dart';
import 'representative_controller.dart';

class TaskController extends ChangeNotifier {
  TaskController({
    required this.customerController,
    required this.representativeController,
    this.pageSize = 5,
  }) : _records = List.of(MockTasks.records),
       _nextId = MockTasks.records.length + 1;

  final int pageSize;
  final CustomerController customerController;
  final RepresentativeController representativeController;
  final List<TaskRecord> _records;
  int _nextId;
  String _query = '';
  TaskFilter _filter = TaskFilter.all;
  int _currentPage = 0;

  String get query => _query;
  TaskFilter get filter => _filter;
  int get currentPage => _currentPage;
  List<TaskRecord> get records =>
      _records.where((record) => !record.archived).toList(growable: false);

  String customerName(TaskRecord record) =>
      customerController.recordById(record.customerId).name;

  String representativeName(TaskRecord record) =>
      representativeController.recordById(record.representativeId).name;

  List<TaskRecord> get filteredRecords {
    final normalizedQuery = _query.trim().toLowerCase();
    return _records
        .where((record) {
          if (record.archived) {
            return false;
          }
          if (_filter != TaskFilter.all && record.status.name != _filter.name) {
            return false;
          }
          if (normalizedQuery.isEmpty) {
            return true;
          }
          return [
            customerName(record),
            representativeName(record),
            record.medicine,
          ].any((value) => value.toLowerCase().contains(normalizedQuery));
        })
        .toList(growable: false);
  }

  List<TaskRecord> get pageRecords {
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

  void setFilter(TaskFilter filter) {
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

  TaskRecord add(TaskRecord record) {
    final created = record.copyWith(id: 'task-${_nextId++}', archived: false);
    _records.insert(0, created);
    notifyListeners();
    return created;
  }

  void update(TaskRecord record) {
    final index = _records.indexWhere((candidate) => candidate.id == record.id);
    if (index < 0) {
      throw StateError('Task ${record.id} was not found.');
    }
    _records[index] = record;
    _currentPage = math.min(_currentPage, pageCount - 1);
    notifyListeners();
  }

  void setCompleted(String id, {required bool isCompleted}) {
    final index = _records.indexWhere((record) => record.id == id);
    if (index < 0) {
      throw StateError('Task $id was not found.');
    }
    _records[index] = _records[index].copyWith(isCompleted: isCompleted);
    _currentPage = math.min(_currentPage, pageCount - 1);
    notifyListeners();
  }

  void archive(String id) {
    final index = _records.indexWhere((record) => record.id == id);
    if (index < 0) {
      throw StateError('Task $id was not found.');
    }
    _records[index] = _records[index].copyWith(archived: true);
    _currentPage = math.min(_currentPage, pageCount - 1);
    notifyListeners();
  }
}
