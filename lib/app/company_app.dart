import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../controllers/authentication_controller.dart';
import '../config/api_config.dart';
import '../repositories/auth_repository.dart';
import '../repositories/company_repository.dart';
import '../services/api_client.dart';
import '../services/token_storage.dart';
import '../views/screens/login_screen.dart';
import '../views/screens/splash_screen.dart';
import '../views/widgets/company_app_shell.dart';
import '../theme/app_theme.dart';

class CompanyApp extends StatefulWidget {
  const CompanyApp({super.key});

  @override
  State<CompanyApp> createState() => _CompanyAppState();
}

class _CompanyAppState extends State<CompanyApp> {
  late final AuthenticationController _authenticationController;
  late final TokenStorage _tokenStorage;
  late final ApiClient _apiClient;
  late final AuthRepository _authRepository;
  late final CompanyRepository _companyRepository;
  Timer? _splashTimer;
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    _tokenStorage = TokenStorage();
    _apiClient = ApiClient(
      tokenStorage: _tokenStorage,
      baseUrl: ApiConfig.defaultBaseUrl,
      onUnauthorized: () {},
    );
    _authRepository = AuthRepository(
      apiClient: _apiClient,
      tokenStorage: _tokenStorage,
    );
    _companyRepository = CompanyRepository(apiClient: _apiClient);
    _authenticationController = AuthenticationController(
      authRepository: _authRepository,
    );
    _apiClient.setRefreshHandler(
      () => _authRepository.refreshSession().then((session) => session != null),
    );
    _apiClient.setUnauthorizedHandler(
      () => _authenticationController.signOut(),
    );
    _splashTimer = Timer(const Duration(milliseconds: 850), () {
      if (mounted) {
        setState(() => _showSplash = false);
        _initialize();
      }
    });
  }

  Future<void> _initialize() async {
    try {
      final baseUrl = await ApiConfig.loadBaseUrl();
      _apiClient.setBaseUrl(baseUrl);
      await _authenticationController.restoreSession();
    } catch (_) {
      // The login screen remains usable if preferences or secure storage is unavailable.
    }
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    _authenticationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MedTrack Company',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: _showSplash
          ? const SplashScreen()
          : AnimatedBuilder(
              animation: _authenticationController,
              builder: (context, _) => _authenticationController.isAuthenticated
                  ? CompanyAppShell(
                      onSignOut: _authenticationController.signOut,
                      companyRepository: _companyRepository,
                      currentUser: _authenticationController.currentUser,
                      authRepository: _authRepository,
                    )
                  : LoginScreen(
                      onLogin: _authenticationController.signIn,
                      initialError: _authenticationController.error,
                      initialEmail: _authenticationController.rememberedEmail,
                      requiresTwoFactor:
                          _authenticationController.requiresTwoFactor,
                    ),
            ),
    );
  }
}
