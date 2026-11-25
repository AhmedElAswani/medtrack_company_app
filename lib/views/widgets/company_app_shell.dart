import 'package:material_ui/material_ui.dart';

import '../../controllers/navigation_controller.dart';
import '../../models/app_section.dart';
import '../../theme/app_colors.dart';
import '../screens/dashboard_screen.dart';
import '../screens/more_screen.dart';
import '../screens/section_placeholder_screen.dart';
import 'medtrack_brand.dart';

class CompanyAppShell extends StatefulWidget {
  const CompanyAppShell({super.key, this.onSignOut});

  final VoidCallback? onSignOut;

  @override
  State<CompanyAppShell> createState() => _CompanyAppShellState();
}

class _CompanyAppShellState extends State<CompanyAppShell> {
  late final NavigationController _navigationController;

  @override
  void initState() {
    super.initState();
    _navigationController = NavigationController();
  }

  @override
  void dispose() {
    _navigationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _navigationController,
      builder: (context, _) {
        final section = _navigationController.currentSection;
        final isDashboard = section == AppSection.dashboard;

        return Scaffold(
          appBar: _buildAppBar(section, isDashboard),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: section == AppSection.dashboard
                  ? DashboardScreen(
                      onNavigate: _navigationController.selectSection,
                    )
                  : section == AppSection.more
                  ? MoreScreen(
                      onSelectSection: _navigationController.selectSection,
                    )
                  : SectionPlaceholderScreen(section: section),
            ),
          ),
          bottomNavigationBar: DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.white,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: NavigationBar(
              selectedIndex: _navigationController.selectedTabIndex,
              onDestinationSelected: _navigationController.selectTab,
              destinations: [
                for (final section in AppSection.primaryTabs)
                  NavigationDestination(
                    key: ValueKey('tab-${section.name}'),
                    icon: Icon(section.icon),
                    selectedIcon: Icon(_selectedIconFor(section)),
                    label: section.tabLabel,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(AppSection section, bool isDashboard) {
    if (isDashboard) {
      return AppBar(
        backgroundColor: AppColors.green,
        foregroundColor: AppColors.white,
        titleSpacing: 0,
        leading: IconButton(
          tooltip: 'More sections',
          onPressed: () => _navigationController.selectSection(AppSection.more),
          icon: const Icon(Icons.menu_rounded),
        ),
        title: const MedTrackBrand(inverse: true, compact: true),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () =>
                _navigationController.selectSection(AppSection.notifications),
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              tooltip: 'Company profile',
              onPressed: () => _navigationController.selectSection(
                AppSection.companyProfile,
              ),
              icon: const CircleAvatar(
                radius: 15,
                backgroundColor: AppColors.mint,
                child: Text(
                  'A',
                  style: TextStyle(
                    color: AppColors.deepGreen,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    return AppBar(
      leading: IconButton(
        tooltip: 'Back to dashboard',
        onPressed: _navigationController.returnToDashboard,
        icon: const Icon(Icons.arrow_back_rounded),
      ),
      title: Text(section.label),
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, thickness: 1),
      ),
    );
  }

  IconData _selectedIconFor(AppSection section) {
    return switch (section) {
      AppSection.dashboard => Icons.dashboard_rounded,
      AppSection.representatives => Icons.people_rounded,
      AppSection.customers => Icons.business_rounded,
      AppSection.reports => Icons.description_rounded,
      AppSection.more => Icons.grid_view_rounded,
      _ => section.icon,
    };
  }
}
