import 'package:flutter/foundation.dart';

import '../repositories/company_repository.dart';
import '../repositories/auth_repository.dart';

class SettingsController extends ChangeNotifier {
  SettingsController({
    this.apiMode = false,
    this.companyRepository,
    this.authRepository,
  }) : _companyName = apiMode ? '' : 'ABC Pharma',
       _isCompanyActive = apiMode ? null : true,
       _timeZoneId = apiMode ? '' : 'UTC';

  final bool apiMode;
  final CompanyRepository? companyRepository;
  final AuthRepository? authRepository;
  String _companyName;
  bool? _isCompanyActive;
  String _language = 'English';
  String _reportFormat = 'PDF';
  bool _emailNotifications = true;
  bool _taskReminders = true;
  bool _twoFactorEnabled = false;
  bool _isLoading = false;
  String? _error;
  String _timeZoneId;

  String get companyName => _companyName;
  String get companyStatus => switch (_isCompanyActive) {
    true => 'Active',
    false => 'Inactive',
    null => 'Unknown',
  };
  bool get hasCompanyProfile => _companyName.isNotEmpty && _timeZoneId.isNotEmpty;
  String get timeZoneId => _timeZoneId;
  String get language => _language;
  String get reportFormat => _reportFormat;
  bool get emailNotifications => _emailNotifications;
  bool get taskReminders => _taskReminders;
  bool get twoFactorEnabled => _twoFactorEnabled;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<bool> load() async {
    final repository = companyRepository;
    if (repository == null) {
      if (!apiMode) return true;
      _error = 'Company settings API is unavailable.';
      notifyListeners();
      return false;
    }
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final profile = await repository.getCompanyProfile();
      _companyName = profile.name;
      _timeZoneId = profile.timeZoneId;
      _isCompanyActive = profile.isActive;
      final preference = await repository.getPreferences();
      _language = preference.language;
      _reportFormat = preference.reportFormat;
      _emailNotifications = preference.emailNotifications;
      _taskReminders = preference.taskNotifications;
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

  Future<bool> updateCompanyProfile({
    required String name,
    required String timeZoneId,
  }) async {
    final repository = companyRepository;
    if (repository == null) {
      if (apiMode) {
        _error = 'Company profile API is unavailable.';
        notifyListeners();
        return false;
      }
      _companyName = name;
      _timeZoneId = timeZoneId;
      _error = null;
      notifyListeners();
      return true;
    }
    try {
      final profile = await repository.updateCompanyProfile(
        name: name,
        timeZoneId: timeZoneId,
      );
      _companyName = profile.name;
      _timeZoneId = profile.timeZoneId;
      _isCompanyActive = profile.isActive;
      _error = null;
      notifyListeners();
      return true;
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateLanguage(String value) async {
    if (companyRepository == null) {
      if (apiMode) {
        _error = 'Company preferences API is unavailable.';
        notifyListeners();
        return false;
      }
      setLanguage(value);
      return true;
    }
    try {
      final result = await companyRepository!.updatePreferences(
        language: value,
      );
      _language = result.language;
      _error = null;
      notifyListeners();
      return true;
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateReportFormat(String value) async {
    if (companyRepository == null) {
      if (apiMode) {
        _error = 'Company preferences API is unavailable.';
        notifyListeners();
        return false;
      }
      setReportFormat(value);
      return true;
    }
    try {
      final result = await companyRepository!.updatePreferences(
        reportFormat: value,
      );
      _reportFormat = result.reportFormat;
      _error = null;
      notifyListeners();
      return true;
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateEmailNotifications(bool value) async {
    if (companyRepository == null) {
      if (apiMode) {
        _error = 'Company preferences API is unavailable.';
        notifyListeners();
        return false;
      }
      setEmailNotifications(value);
      return true;
    }
    try {
      final result = await companyRepository!.updatePreferences(
        emailNotifications: value,
      );
      _emailNotifications = result.emailNotifications;
      _error = null;
      notifyListeners();
      return true;
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateTaskNotifications(bool value) async {
    if (companyRepository == null) {
      if (apiMode) {
        _error = 'Company preferences API is unavailable.';
        notifyListeners();
        return false;
      }
      setTaskReminders(value);
      return true;
    }
    try {
      final result = await companyRepository!.updatePreferences(
        taskNotifications: value,
      );
      _taskReminders = result.taskNotifications;
      _error = null;
      notifyListeners();
      return true;
    } catch (error) {
      _error = error.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (authRepository == null) return false;
    try {
      await authRepository!.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> enrollTwoFactor() async {
    if (authRepository == null) return null;
    return authRepository!.enrollTwoFactor();
  }

  Future<List<String>?> verifyTwoFactor(String code) async {
    if (authRepository == null) return null;
    try {
      final recoveryCodes = await authRepository!.verifyTwoFactor(code);
      setTwoFactorEnabled(true);
      return recoveryCodes;
    } catch (_) {
      return null;
    }
  }

  Future<List<String>?> regenerateTwoFactorRecoveryCodes(String code) async {
    if (authRepository == null) return null;
    try {
      return await authRepository!.regenerateTwoFactorRecoveryCodes(code);
    } catch (_) {
      return null;
    }
  }

  Future<bool> disableTwoFactor(String code) async {
    if (authRepository == null) return false;
    try {
      await authRepository!.disableTwoFactor(code);
      setTwoFactorEnabled(false);
      return true;
    } catch (_) {
      return false;
    }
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
