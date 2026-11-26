import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../data/mock_notifications.dart';
import '../models/company_notification.dart';

class NotificationController extends ChangeNotifier {
  NotificationController({this.pageSize = 10})
    : _records = List.of(MockNotifications.records);

  final int pageSize;
  final List<CompanyNotification> _records;
  NotificationFilter _filter = NotificationFilter.all;
  int _currentPage = 0;

  NotificationFilter get filter => _filter;
  int get currentPage => _currentPage;
  List<CompanyNotification> get records => List.unmodifiable(_records);
  int get unreadCount => _records.where((record) => !record.isRead).length;

  List<CompanyNotification> get filteredRecords {
    return _records
        .where((record) {
          return switch (_filter) {
            NotificationFilter.all => true,
            NotificationFilter.unread => !record.isRead,
            NotificationFilter.system =>
              record.category == NotificationCategory.system,
            NotificationFilter.tasks =>
              record.category == NotificationCategory.tasks,
          };
        })
        .toList(growable: false);
  }

  List<CompanyNotification> get pageRecords {
    final records = filteredRecords;
    final start = _currentPage * pageSize;
    final end = math.min(start + pageSize, records.length);
    if (start >= records.length) {
      return const [];
    }
    return records.sublist(start, end);
  }

  int get pageCount => math.max(1, (filteredRecords.length / pageSize).ceil());
  int get rangeStart =>
      filteredRecords.isEmpty ? 0 : _currentPage * pageSize + 1;
  int get rangeEnd =>
      math.min((_currentPage + 1) * pageSize, filteredRecords.length);

  void setFilter(NotificationFilter filter) {
    if (_filter == filter) {
      return;
    }
    _filter = filter;
    _currentPage = 0;
    notifyListeners();
  }

  void goToPage(int page) {
    if (page < 0 || page >= pageCount) {
      throw RangeError.range(page, 0, pageCount - 1, 'page');
    }
    if (_currentPage == page) {
      return;
    }
    _currentPage = page;
    notifyListeners();
  }

  void markRead(String id) {
    final index = _records.indexWhere((record) => record.id == id);
    if (index < 0) {
      throw StateError('Notification $id was not found.');
    }
    if (_records[index].isRead) {
      return;
    }
    _records[index] = _records[index].copyWith(isRead: true);
    notifyListeners();
  }

  void markAllRead() {
    if (unreadCount == 0) {
      return;
    }
    for (var index = 0; index < _records.length; index++) {
      if (!_records[index].isRead) {
        _records[index] = _records[index].copyWith(isRead: true);
      }
    }
    notifyListeners();
  }
}
