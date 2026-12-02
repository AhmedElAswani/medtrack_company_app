import 'package:flutter/foundation.dart';

import 'performance_controller.dart';
import 'representative_controller.dart';
import 'task_controller.dart';
import '../models/dashboard_snapshot.dart';
import '../models/task_record.dart';
import '../repositories/company_repository.dart';
import '../models/company_repository_dtos.dart';

class DashboardController extends ChangeNotifier {
  DashboardController({
    required this.representativeController,
    required this.taskController,
    required this.performanceController,
    DateTime? initialDate,
    this.companyRepository,
  }) : _selectedDate = _dateOnly(initialDate ?? DateTime.now());
  DashboardDto? _dashboard;
  bool _isLoading = false;
  String? _error;
  final CompanyRepository? companyRepository;

  final RepresentativeController representativeController;
  final TaskController taskController;
  final PerformanceController performanceController;
  DateTime _selectedDate;

  DateTime get selectedDate => _selectedDate;
  bool get isLoading => _isLoading;
  String? get error => _error;

  DashboardSnapshot get snapshot {
    final dashboard = _dashboard;
    if (dashboard != null) {
      return DashboardSnapshot(
        representativeCount: dashboard.activeRepresentatives,
        taskCount: dashboard.totalTasks,
        completedVisitCount: dashboard.completedVisits,
        pendingTaskCount: dashboard.scheduledTasks,
        successRate: dashboard.totalVisits == 0
            ? 0
            : (dashboard.completedVisits * 100 / dashboard.totalVisits).round(),
        performanceChange: performanceController.visitChangePercent(
          _selectedDate,
        ),
        completedTaskCount: dashboard.completedTasks,
        pendingStatusCount: dashboard.scheduledTasks,
        overdueTaskCount: dashboard.overdueTasks,
        performanceTrend: performanceController.trendValues,
      );
    }
    final representatives = representativeController.assignableRecords;
    final tasks = taskController.records;
    final totalVisits = representatives.fold(
      0,
      (total, representative) => total + (representative.visits ?? 0),
    );
    final weightedSuccess = representatives.fold(
      0,
      (total, representative) =>
          total +
          (representative.successRate ?? 0) * (representative.visits ?? 0),
    );
    final completed = tasks
        .where((task) => task.status == TaskStatus.completed)
        .length;
    final pending = tasks
        .where((task) => task.status == TaskStatus.pending)
        .length;
    final overdue = tasks
        .where((task) => task.status == TaskStatus.overdue)
        .length;

    return DashboardSnapshot(
      representativeCount: representatives.length,
      taskCount: tasks.length,
      completedVisitCount: totalVisits,
      pendingTaskCount: pending,
      successRate: totalVisits == 0
          ? 0
          : (weightedSuccess / totalVisits).round(),
      performanceChange: performanceController.visitChangePercent(
        _selectedDate,
      ),
      completedTaskCount: completed,
      pendingStatusCount: pending,
      overdueTaskCount: overdue,
      performanceTrend: performanceController.trendValues,
    );
  }

  void selectDate(DateTime date) {
    if (_selectedDate.year == date.year &&
        _selectedDate.month == date.month &&
        _selectedDate.day == date.day) {
      return;
    }
    _selectedDate = DateTime(date.year, date.month, date.day);
    notifyListeners();
  }

  Future<bool> load() async {
    final repository = companyRepository;
    if (repository == null) return true;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _dashboard = await repository.getDashboard(
        startDate: _selectedDate,
        endDate: _selectedDate,
      );
      notifyListeners();
      return true;
    } catch (error) {
      _error = error.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  static DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);
}
