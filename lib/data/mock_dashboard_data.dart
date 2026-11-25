import '../models/dashboard_snapshot.dart';

abstract final class MockDashboardData {
  static const snapshot = DashboardSnapshot(
    representativeCount: 25,
    taskCount: 142,
    completedVisitCount: 118,
    pendingTaskCount: 24,
    successRate: 92,
    performanceChange: 12,
    completedTaskCount: 85,
    pendingStatusCount: 29,
    overdueTaskCount: 28,
    performanceTrend: [38, 42, 40, 48, 46, 55, 53, 62, 58, 68, 72, 81, 78],
  );
}
