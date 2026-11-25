import 'package:flutter/foundation.dart';

import '../models/performance_entry.dart';

class PerformanceController extends ChangeNotifier {
  PerformanceController({
    required List<PerformanceEntry> entries,
    DateTime? today,
  }) : _entries = List.of(entries),
       _startDate = DateTime(0),
       _endDate = DateTime(0) {
    final endDate = _dateOnly(today ?? DateTime.now());
    _endDate = endDate;
    _startDate = endDate.subtract(const Duration(days: 29));
  }

  final List<PerformanceEntry> _entries;
  DateTime _startDate;
  DateTime _endDate;

  DateTime get startDate => _startDate;
  DateTime get endDate => _endDate;

  List<PerformanceEntry> get filteredEntries {
    return _entries
        .where((entry) {
          final date = _dateOnly(entry.date);
          return !date.isBefore(_startDate) && !date.isAfter(_endDate);
        })
        .toList(growable: false);
  }

  int get totalVisits =>
      filteredEntries.fold(0, (total, entry) => total + entry.visits);

  int get onTimeRate {
    final visits = totalVisits;
    if (visits == 0) {
      return 0;
    }
    final onTime = filteredEntries.fold(
      0,
      (total, entry) => total + entry.onTimeVisits,
    );
    return (onTime * 100 / visits).round();
  }

  double get averageRating {
    final visits = totalVisits;
    if (visits == 0) {
      return 0;
    }
    final weightedRating = filteredEntries.fold<double>(
      0,
      (total, entry) => total + entry.averageRating * entry.visits,
    );
    return weightedRating / visits;
  }

  List<double> get trendValues {
    final byDay = <DateTime, int>{};
    for (final entry in filteredEntries) {
      final date = _dateOnly(entry.date);
      byDay.update(
        date,
        (visits) => visits + entry.visits,
        ifAbsent: () => entry.visits,
      );
    }
    final dates = byDay.keys.toList()..sort();
    if (dates.isEmpty) {
      return const [0, 0];
    }
    return dates.map((date) => byDay[date]!.toDouble()).toList(growable: false);
  }

  List<RepresentativePerformance> get topPerformers {
    final grouped = <String, List<PerformanceEntry>>{};
    for (final entry in filteredEntries) {
      grouped.putIfAbsent(entry.representativeName, () => []).add(entry);
    }
    final performers = grouped.entries.map((entry) {
      final visits = entry.value.fold(0, (total, item) => total + item.visits);
      final onTime = entry.value.fold(
        0,
        (total, item) => total + item.onTimeVisits,
      );
      final weightedRating = entry.value.fold<double>(
        0,
        (total, item) => total + item.averageRating * item.visits,
      );
      return RepresentativePerformance(
        representativeName: entry.key,
        totalVisits: visits,
        onTimeRate: visits == 0 ? 0 : (onTime * 100 / visits).round(),
        averageRating: visits == 0 ? 0 : weightedRating / visits,
      );
    }).toList();
    performers.sort((first, second) {
      final ratingOrder = second.averageRating.compareTo(first.averageRating);
      return ratingOrder != 0
          ? ratingOrder
          : second.totalVisits.compareTo(first.totalVisits);
    });
    return performers.take(5).toList(growable: false);
  }

  void selectDateRange(DateTime startDate, DateTime endDate) {
    final start = _dateOnly(startDate);
    final end = _dateOnly(endDate);
    if (end.isBefore(start)) {
      throw ArgumentError('The end date must not be before the start date.');
    }
    if (_startDate == start && _endDate == end) {
      return;
    }
    _startDate = start;
    _endDate = end;
    notifyListeners();
  }

  static DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);
}
