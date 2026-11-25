enum NotificationCategory { system, tasks }

enum NotificationFilter { all, unread, system, tasks }

extension NotificationFilterLabel on NotificationFilter {
  String get label => switch (this) {
    NotificationFilter.all => 'All',
    NotificationFilter.unread => 'Unread',
    NotificationFilter.system => 'System',
    NotificationFilter.tasks => 'Tasks',
  };
}

class CompanyNotification {
  const CompanyNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.createdAt,
    required this.category,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String message;
  final DateTime createdAt;
  final NotificationCategory category;
  final bool isRead;

  CompanyNotification copyWith({bool? isRead}) {
    return CompanyNotification(
      id: id,
      title: title,
      message: message,
      createdAt: createdAt,
      category: category,
      isRead: isRead ?? this.isRead,
    );
  }
}
