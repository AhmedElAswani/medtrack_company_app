class PerformanceEntry {
  const PerformanceEntry({
    required this.representativeName,
    required this.date,
    required this.visits,
    required this.onTimeVisits,
    required this.averageRating,
  });

  final String representativeName;
  final DateTime date;
  final int visits;
  final int onTimeVisits;
  final double averageRating;
}

class RepresentativePerformance {
  const RepresentativePerformance({
    required this.representativeName,
    required this.totalVisits,
    required this.onTimeRate,
    required this.averageRating,
  });

  final String representativeName;
  final int totalVisits;
  final int onTimeRate;
  final double averageRating;
}
