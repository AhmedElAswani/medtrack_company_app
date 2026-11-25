import '../models/company_notification.dart';

abstract final class MockNotifications {
  static final records = <CompanyNotification>[
    CompanyNotification(
      id: 'notice-1',
      title: 'New task assigned',
      message: 'A new visit task was assigned to Ahmed Mohamed.',
      createdAt: DateTime.now().subtract(const Duration(minutes: 18)),
      category: NotificationCategory.tasks,
    ),
    CompanyNotification(
      id: 'notice-2',
      title: 'Weekly report ready',
      message: 'Your team performance summary is ready to review.',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      category: NotificationCategory.system,
    ),
    CompanyNotification(
      id: 'notice-3',
      title: 'Visit report needs review',
      message: 'Sara Ali submitted a visit report for Delta Pharmacy.',
      createdAt: DateTime.now().subtract(const Duration(hours: 5)),
      category: NotificationCategory.tasks,
      isRead: true,
    ),
    CompanyNotification(
      id: 'notice-4',
      title: 'Company profile updated',
      message: 'The company contact information was updated successfully.',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      category: NotificationCategory.system,
      isRead: true,
    ),
    CompanyNotification(
      id: 'notice-5',
      title: 'Task due tomorrow',
      message: 'GlucoCare Tablets visit is due tomorrow.',
      createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
      category: NotificationCategory.tasks,
    ),
    CompanyNotification(
      id: 'notice-6',
      title: 'Security reminder',
      message: 'Review your company account security preferences.',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      category: NotificationCategory.system,
      isRead: true,
    ),
  ];
}
