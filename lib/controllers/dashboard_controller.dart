import 'package:flutter/foundation.dart';

import '../data/mock_dashboard_data.dart';
import '../models/dashboard_snapshot.dart';

class DashboardController extends ChangeNotifier {
  DashboardController({DateTime? initialDate})
    : _selectedDate = initialDate ?? DateTime(2025, 1, 15);

  final DashboardSnapshot snapshot = MockDashboardData.snapshot;
  DateTime _selectedDate;

  DateTime get selectedDate => _selectedDate;

  void selectDate(DateTime date) {
    if (_selectedDate.year == date.year &&
        _selectedDate.month == date.month &&
        _selectedDate.day == date.day) {
      return;
    }
    _selectedDate = DateTime(date.year, date.month, date.day);
    notifyListeners();
  }
}
