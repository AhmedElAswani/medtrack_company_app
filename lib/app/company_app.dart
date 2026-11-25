import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../controllers/authentication_controller.dart';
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
  Timer? _splashTimer;
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    _authenticationController = AuthenticationController();
    _splashTimer = Timer(const Duration(milliseconds: 850), () {
      if (mounted) {
        setState(() => _showSplash = false);
      }
    });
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
                    )
                  : LoginScreen(onSignIn: _authenticationController.signIn),
            ),
    );
  }
}
