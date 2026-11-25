class DashboardSnapshot {
  const DashboardSnapshot({
    required this.representativeCount,
    required this.taskCount,
    required this.completedVisitCount,
    required this.pendingTaskCount,
    required this.successRate,
    required this.performanceChange,
    required this.completedTaskCount,
    required this.pendingStatusCount,
    required this.overdueTaskCount,
    required this.performanceTrend,
  });

  final int representativeCount;
  final int taskCount;
  final int completedVisitCount;
  final int pendingTaskCount;
  final int successRate;
  final int performanceChange;
  final int completedTaskCount;
  final int pendingStatusCount;
  final int overdueTaskCount;
  final List<double> performanceTrend;
}
