import 'package:flutter/foundation.dart';

import '../models/current_user.dart';
import '../repositories/auth_repository.dart';
import '../services/api_error.dart';

class AuthenticationController extends ChangeNotifier {
  AuthenticationController({required AuthRepository authRepository})
    : _authRepository = authRepository;

  final AuthRepository _authRepository;
  bool _isAuthenticated = false;
  bool _isRestoring = true;
  bool _isLoading = false;
  bool _requiresTwoFactor = false;
  String? _error;
  CurrentUser? _currentUser;

  bool get isAuthenticated => _isAuthenticated;
  bool get isRestoring => _isRestoring;
  bool get isLoading => _isLoading;
  bool get requiresTwoFactor => _requiresTwoFactor;
  String? get error => _error;
  CurrentUser? get currentUser => _currentUser;

  void setInitializationError() {
    _error = 'Saved API configuration could not be loaded.';
    notifyListeners();
  }

  Future<void> restoreSession() async {
    try {
      final token = await _authRepository.restoreToken();
      if (token == null || token.isEmpty) {
        return;
      }
      if (await _authRepository.isAccessTokenExpired()) {
        final refreshed = await _authRepository.refreshSession();
        if (refreshed == null) {
          await _authRepository.logout();
          return;
        }
      }
      final user = await _authRepository.getCurrentUser();
      if (user.role != 'CompanyAdmin' || !user.isActive) {
        await _authRepository.logoutApi();
        return;
      }
      _currentUser = user;
      _isAuthenticated = true;
    } on ApiFailure catch (failure) {
      if (failure.statusCode == 401) {
        await _authRepository.logout();
      }
      _error = failure.message;
    } catch (_) {
      _error = 'Could not restore the saved session.';
    } finally {
      _isRestoring = false;
      notifyListeners();
    }
  }

  Future<bool> signIn({
    required String email,
    required String password,
    required bool rememberMe,
    String? twoFactorCode,
    String? recoveryCode,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _authRepository.login(
        email,
        password,
        twoFactorCode: twoFactorCode,
        recoveryCode: recoveryCode,
      );
      _requiresTwoFactor = false;
      final user = await _authRepository.getCurrentUser();
      if (user.role != 'CompanyAdmin') {
        await signOut();
        _error = 'This account is not a CompanyAdmin account.';
        return false;
      }
      if (!user.isActive) {
        await signOut();
        _error = 'This CompanyAdmin account is inactive.';
        return false;
      }
      if (rememberMe) {
        await _authRepository.saveRememberedEmail(email);
      } else {
        await _authRepository.clearRememberedEmail();
      }
      _currentUser = user;
      _isAuthenticated = true;
      return true;
    } on ApiFailure catch (failure) {
      _error = failure.message;
      _requiresTwoFactor = failure.code == 'TWO_FACTOR_REQUIRED';
      return false;
    } catch (_) {
      _error = 'Sign-in could not be completed.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _authRepository.logoutApi();
    _isAuthenticated = false;
    _currentUser = null;
    _error = null;
    _requiresTwoFactor = false;
    _isRestoring = false;
    notifyListeners();
  }

  Future<String?> get rememberedEmail => _authRepository.readRememberedEmail();
}
