import 'package:flutter/foundation.dart';

import '../models/performance_entry.dart';
import '../repositories/company_repository.dart';

class PerformanceController extends ChangeNotifier {
  PerformanceController({
    required List<PerformanceEntry> entries,
    DateTime? today,
    this.apiMode = false,
    this.companyRepository,
  }) : _entries = List.of(entries),
       _startDate = DateTime(0),
       _endDate = DateTime(0) {
    final endDate = _dateOnly(today ?? DateTime.now());
    _endDate = endDate;
    _startDate = endDate.subtract(const Duration(days: 29));
  }

  List<PerformanceEntry> _entries;
  List<double> _serverTrendValues = const [];
  bool _isLoading = false;
  String? _error;
  final bool apiMode;
  final CompanyRepository? companyRepository;
  DateTime _startDate;
  DateTime _endDate;

  DateTime get startDate => _startDate;
  DateTime get endDate => _endDate;
  List<PerformanceEntry> get entries => List.unmodifiable(_entries);
  bool get isLoading => _isLoading;
  String? get error => _error;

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

  void replaceEntries(List<PerformanceEntry> entries) {
    _entries = List.of(entries);
    notifyListeners();
  }

  Future<bool> load() async {
    final repository = companyRepository;
    if (repository == null) return true;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final rows = await repository.getPerformance(
        startDate: _startDate,
        endDate: _endDate,
      );
      final trend = await repository.getPerformanceTrend(
        startDate: _startDate,
        endDate: _endDate,
      );
      final date = _dateOnly(DateTime.now());
      _entries = rows
          .map(
            (row) => PerformanceEntry(
              representativeName: row.representativeName,
              date: date,
              visits: row.totalVisits,
              onTimeVisits: (row.onTimeRate * row.totalVisits / 100).round(),
              averageRating: row.averageRating,
            ),
          )
          .toList(growable: false);
      _serverTrendValues = trend
          .map((item) => item.totalVisits.toDouble())
          .toList(growable: false);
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

  int visitChangePercent(DateTime date) {
    final end = _dateOnly(date);
    final recentStart = end.subtract(const Duration(days: 6));
    final previousEnd = recentStart.subtract(const Duration(days: 1));
    final previousStart = previousEnd.subtract(const Duration(days: 6));
    final recentVisits = _visitsBetween(recentStart, end);
    final previousVisits = _visitsBetween(previousStart, previousEnd);
    if (previousVisits == 0) {
      return recentVisits == 0 ? 0 : 100;
    }
    return ((recentVisits - previousVisits) * 100 / previousVisits).round();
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
    if (apiMode) {
      return _serverTrendValues.isEmpty ? const [0, 0] : _serverTrendValues;
    }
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

  int _visitsBetween(DateTime startDate, DateTime endDate) {
    return _entries
        .where((entry) {
          final date = _dateOnly(entry.date);
          return !date.isBefore(startDate) && !date.isAfter(endDate);
        })
        .fold(0, (total, entry) => total + entry.visits);
  }

  static DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);
}
