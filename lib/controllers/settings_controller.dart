import 'package:flutter/foundation.dart';

class SettingsController extends ChangeNotifier {
  String _companyName = 'ABC Pharma';
  String _contactEmail = 'admin@abcpharma.com';
  String _contactPhone = '+20 2 2345 6789';
  String _language = 'English';
  String _reportFormat = 'PDF';
  bool _emailNotifications = true;
  bool _taskReminders = true;
  bool _twoFactorEnabled = false;

  String get companyName => _companyName;
  String get contactEmail => _contactEmail;
  String get contactPhone => _contactPhone;
  String get language => _language;
  String get reportFormat => _reportFormat;
  bool get emailNotifications => _emailNotifications;
  bool get taskReminders => _taskReminders;
  bool get twoFactorEnabled => _twoFactorEnabled;

  void updateCompanyInformation({
    required String companyName,
    required String contactEmail,
    required String contactPhone,
  }) {
    _companyName = companyName;
    _contactEmail = contactEmail;
    _contactPhone = contactPhone;
    notifyListeners();
  }

  void setLanguage(String value) {
    if (_language == value) {
      return;
    }
    _language = value;
    notifyListeners();
  }

  void setReportFormat(String value) {
    if (_reportFormat == value) {
      return;
    }
    _reportFormat = value;
    notifyListeners();
  }

  void setEmailNotifications(bool value) {
    if (_emailNotifications == value) {
      return;
    }
    _emailNotifications = value;
    notifyListeners();
  }

  void setTaskReminders(bool value) {
    if (_taskReminders == value) {
      return;
    }
    _taskReminders = value;
    notifyListeners();
  }

  void setTwoFactorEnabled(bool value) {
    if (_twoFactorEnabled == value) {
      return;
    }
    _twoFactorEnabled = value;
    notifyListeners();
  }
}
