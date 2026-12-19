import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../data/mock_notifications.dart';
import '../models/company_notification.dart';
import '../repositories/company_repository.dart';

class NotificationController extends ChangeNotifier {
  NotificationController({
    this.pageSize = 10,
    bool apiMode = false,
    this.companyRepository,
  }) : apiMode = apiMode,
       _records = apiMode
           ? <CompanyNotification>[]
           : List.of(MockNotifications.records);

  final int pageSize;
  final bool apiMode;
  final CompanyRepository? companyRepository;
  bool _isLoading = false;
  String? _error;
  bool get isLoading => _isLoading;
  String? get error => _error;
  final List<CompanyNotification> _records;
  NotificationFilter _filter = NotificationFilter.all;
  int _currentPage = 0;
  int _totalCount = 0;
  int _serverUnreadCount = 0;
  int _serverPage = 1;
  int _serverPageSize = 10;

  NotificationFilter get filter => _filter;
  int get currentPage => _currentPage;
  List<CompanyNotification> get records => List.unmodifiable(_records);
  int get unreadCount => apiMode
      ? _serverUnreadCount
      : _records.where((record) => !record.isRead).length;
  int get totalCount => apiMode ? _totalCount : filteredRecords.length;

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
    if (apiMode) {
      return records;
    }
    final start = _currentPage * pageSize;
    final end = math.min(start + pageSize, records.length);
    if (start >= records.length) {
      return const [];
    }
    return records.sublist(start, end);
  }

  int get pageCount => apiMode
      ? math.max(1, (_totalCount / _serverPageSize).ceil())
      : math.max(1, (filteredRecords.length / pageSize).ceil());
  int get rangeStart => totalCount == 0
      ? 0
      : apiMode
      ? (_serverPage - 1) * _serverPageSize + 1
      : _currentPage * pageSize + 1;

  int get rangeEnd => apiMode
      ? math.min(_serverPage * _serverPageSize, _totalCount)
      : math.min((_currentPage + 1) * pageSize, filteredRecords.length);

  Future<void> load() async {
    final repository = companyRepository;
    if (repository == null) {
      if (apiMode) {
        _error = 'Company notifications API is unavailable.';
        notifyListeners();
      }
      return;
    }
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final page = await repository.listNotifications(
        unread: _filter == NotificationFilter.unread ? true : null,
        category: switch (_filter) {
          NotificationFilter.system => 'system',
          NotificationFilter.tasks => 'tasks',
          _ => null,
        },
        page: _currentPage + 1,
        pageSize: pageSize,
      );
      _totalCount = page.totalCount;
      _serverUnreadCount = page.unreadCount;
      _serverPage = page.page;
      _serverPageSize = page.pageSize;
      _records
        ..clear()
        ..addAll(
          page.items.map(
            (item) => CompanyNotification(
              id: item.id.toString(),
              title: item.title,
              message: item.message,
              category: item.category.toLowerCase() == 'tasks'
                  ? NotificationCategory.tasks
                  : NotificationCategory.system,
              isRead: item.isRead,
              createdAt: item.createdAt,
            ),
          ),
        );
    } catch (error) {
      _error = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setFilter(NotificationFilter filter) {
    if (_filter == filter) {
      return;
    }
    _filter = filter;
    _currentPage = 0;
    notifyListeners();
    if (companyRepository != null) {
      load();
    }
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
    if (companyRepository != null) {
      load();
    }
  }

  Future<bool> markRead(String id) async {
    final index = _records.indexWhere((record) => record.id == id);
    if (index < 0) {
      throw StateError('Notification $id was not found.');
    }
    if (_records[index].isRead) {
      return true;
    }
    if (apiMode && companyRepository == null) {
      _error = 'Company notifications API is unavailable.';
      notifyListeners();
      return false;
    }
    if (companyRepository != null) {
      try {
        final notificationId = int.tryParse(id);
        if (notificationId == null) {
          throw const FormatException('Notification ID must be an integer.');
        }
        await companyRepository!.markNotificationRead(notificationId);
      } catch (error) {
        _error = error.toString();
        notifyListeners();
        return false;
      }
    }
    _records[index] = _records[index].copyWith(isRead: true);
    if (apiMode) {
      _serverUnreadCount = math.max(0, _serverUnreadCount - 1);
    }
    notifyListeners();
    return true;
  }

  Future<bool> markAllRead() async {
    if (unreadCount == 0) {
      return true;
    }
    if (apiMode && companyRepository == null) {
      _error = 'Company notifications API is unavailable.';
      notifyListeners();
      return false;
    }
    if (companyRepository != null) {
      try {
        await companyRepository!.markAllNotificationsRead();
      } catch (error) {
        _error = error.toString();
        notifyListeners();
        return false;
      }
    }
    for (var index = 0; index < _records.length; index++) {
      if (!_records[index].isRead) {
        _records[index] = _records[index].copyWith(isRead: true);
      }
      if (apiMode) {
        _serverUnreadCount = 0;
      }
    }
    notifyListeners();
    return true;
  }
}
