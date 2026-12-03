import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'customer_controller.dart';
import '../data/mock_tasks.dart';
import '../models/task_record.dart';
import 'representative_controller.dart';
import '../repositories/company_repository.dart';

class TaskController extends ChangeNotifier {
  TaskController({
    required this.customerController,
    required this.representativeController,
    CompanyRepository? companyRepository,
    this.pageSize = 5,
  }) : _companyRepository = companyRepository,
       _records = companyRepository == null
           ? List.of(MockTasks.records)
           : <TaskRecord>[],
       _nextId = companyRepository == null ? MockTasks.records.length + 1 : 1;

  final int pageSize;
  final CompanyRepository? _companyRepository;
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
  bool _isLoading = false;
  String? _error;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get usesApi => _companyRepository != null;
  List<TaskRecord> get records =>
      _records.where((record) => !record.archived).toList(growable: false);

  String customerName(TaskRecord record) {
    if (record.customerName != null && record.customerName!.isNotEmpty) {
      return record.customerName!;
    }
    return customerController.recordById(record.customerId).name;
  }

  String representativeName(TaskRecord record) {
    if (record.representativeName != null &&
        record.representativeName!.isNotEmpty) {
      return record.representativeName!;
    }
    return representativeController.recordById(record.representativeId).name;
  }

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

  Future<void> load() async {
    final repository = _companyRepository;
    if (repository == null) {
      return;
    }
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final tasks = await repository.listTasks();
      _records
        ..clear()
        ..addAll(
          tasks.map((task) {
            final scheduledDate = task.scheduledDate.isEmpty
                ? DateTime.now()
                : DateTime.parse(task.scheduledDate);
            final completed =
                task.status.toLowerCase() == 'completed' ||
                task.visitStatus?.toLowerCase() == 'completed';
            final cancelled = task.status.toLowerCase() == 'cancelled';
            final medicineName = task.medicines.isEmpty
                ? 'Task'
                : task.medicines.map((medicine) => medicine.name).join(', ');
            return TaskRecord(
              id: task.id.toString(),
              customerId: task.clientId.toString(),
              representativeId: task.representativeId,
              medicine: medicineName,
              dueDate: scheduledDate,
              isCompleted: completed,
              isCancelled: cancelled,
              customerName: task.clientName,
              representativeName: task.representativeName,
              medicineIds: task.medicines
                  .map((medicine) => medicine.id)
                  .toList(),
            );
          }),
        );
      _currentPage = 0;
    } catch (error) {
      _error = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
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

  Future<bool> create(TaskRecord record) async {
    final repository = _companyRepository;
    if (repository == null) {
      add(record);
      return true;
    }
    try {
      final representativeId = record.representativeId;
      final clientId = int.tryParse(record.customerId);
      if (clientId == null || representativeId.isEmpty) {
        throw const FormatException(
          'Task assignment requires valid representative and client IDs.',
        );
      }
      await repository.createTask(
        representativeId: representativeId,
        clientId: clientId,
        scheduledDate: record.dueDate,
        medicineIds: record.medicineIds,
      );
      await load();
      return _error == null;
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateTask(TaskRecord record) async {
    final repository = _companyRepository;
    if (repository == null) {
      update(record);
      return true;
    }
    try {
      final taskId = int.tryParse(record.id);
      final clientId = int.tryParse(record.customerId);
      if (taskId == null || clientId == null) {
        throw const FormatException('Task update requires valid IDs.');
      }
      await repository.updateTask(
        taskId,
        representativeId: record.representativeId,
        clientId: clientId,
        scheduledDate: record.dueDate,
        medicineIds: record.medicineIds,
      );
      await load();
      return _error == null;
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> cancelTask(TaskRecord record, {String? reason}) async {
    final repository = _companyRepository;
    if (repository == null) {
      archive(record.id);
      return true;
    }
    try {
      final taskId = int.tryParse(record.id);
      if (taskId == null) {
        throw const FormatException('Task cancellation requires a valid ID.');
      }
      await repository.cancelTask(taskId, reason: reason);
      await load();
      return _error == null;
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return false;
    }
  }
}
