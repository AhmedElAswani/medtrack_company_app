import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../views/widgets/company_app_shell.dart';

class CompanyApp extends StatelessWidget {
  const CompanyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MedTrack Company',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const CompanyAppShell(),
    );
  }
}
