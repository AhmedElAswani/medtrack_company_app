import 'dart:math' as math;

import '../models/performance_entry.dart';
import '../models/representative_record.dart';

abstract final class MockPerformanceData {
  static List<PerformanceEntry> generate(
    List<RepresentativeRecord> representatives,
  ) {
    final today = DateTime.now();
    final currentDay = DateTime(today.year, today.month, today.day);
    return [
      for (var week = 0; week < 8; week++)
        for (var index = 0; index < representatives.length; index++)
          _entry(representatives[index], index, week, currentDay),
    ];
  }

  static PerformanceEntry _entry(
    RepresentativeRecord representative,
    int index,
    int week,
    DateTime currentDay,
  ) {
    final representativeVisits = representative.visits ?? 0;
    final weeklyVisits = representativeVisits ~/ 8;
    final remainingVisits = representativeVisits % 8;
    final visits = weeklyVisits + (week < remainingVisits ? 1 : 0);
    final lateVisits = math.min(visits, (index + week) % 3);
    final ratingAdjustment = ((index + week) % 4) * 0.1;
    return PerformanceEntry(
      representativeName: representative.name,
      date: currentDay.subtract(Duration(days: week * 7 + index % 4)),
      visits: visits,
      onTimeVisits: visits - lateVisits,
      averageRating: ((representative.rating ?? 0) - ratingAdjustment).clamp(
        0,
        5,
      ),
    );
  }
}
