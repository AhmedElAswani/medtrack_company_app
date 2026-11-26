import 'package:flutter/foundation.dart';

import 'performance_controller.dart';
import 'representative_controller.dart';
import 'task_controller.dart';
import '../models/dashboard_snapshot.dart';
import '../models/task_record.dart';

class DashboardController extends ChangeNotifier {
  DashboardController({
    required this.representativeController,
    required this.taskController,
    required this.performanceController,
    DateTime? initialDate,
  }) : _selectedDate = _dateOnly(initialDate ?? DateTime.now());

  final RepresentativeController representativeController;
  final TaskController taskController;
  final PerformanceController performanceController;
  DateTime _selectedDate;

  DateTime get selectedDate => _selectedDate;

  DashboardSnapshot get snapshot {
    final representatives = representativeController.assignableRecords;
    final tasks = taskController.records;
    final totalVisits = representatives.fold(
      0,
      (total, representative) => total + representative.visits,
    );
    final weightedSuccess = representatives.fold(
      0,
      (total, representative) =>
          total + representative.successRate * representative.visits,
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

  static DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);
}
