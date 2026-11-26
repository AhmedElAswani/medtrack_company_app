import 'package:material_ui/material_ui.dart';

import '../../controllers/customer_controller.dart';
import '../../controllers/navigation_controller.dart';
import '../../controllers/notification_controller.dart';
import '../../controllers/performance_controller.dart';
import '../../controllers/representative_controller.dart';
import '../../controllers/report_controller.dart';
import '../../controllers/settings_controller.dart';
import '../../controllers/task_controller.dart';
import '../../models/app_section.dart';
import '../../models/customer_record.dart';
import '../../models/representative_record.dart';
import '../../data/mock_performance_data.dart';
import '../../theme/app_colors.dart';
import '../screens/customer_details_screen.dart';
import '../screens/customer_form_dialog.dart';
import '../screens/customers_screen.dart';
import '../screens/company_profile_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/more_screen.dart';
import '../screens/notifications_screen.dart';
import '../screens/performance_screen.dart';
import '../screens/representative_details_screen.dart';
import '../screens/representative_form_dialog.dart';
import '../screens/representatives_screen.dart';
import '../screens/reports_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/tasks_screen.dart';
import 'medtrack_brand.dart';

class CompanyAppShell extends StatefulWidget {
  const CompanyAppShell({super.key, this.onSignOut});

  final VoidCallback? onSignOut;

  @override
  State<CompanyAppShell> createState() => _CompanyAppShellState();
}

class _CompanyAppShellState extends State<CompanyAppShell> {
  late final NavigationController _navigationController;
  late final RepresentativeController _representativeController;
  late final CustomerController _customerController;
  late final TaskController _taskController;
  late final ReportController _reportController;
  late final PerformanceController _performanceController;
  late final NotificationController _notificationController;
  late final SettingsController _settingsController;

  @override
  void initState() {
    super.initState();
    _navigationController = NavigationController();
    _representativeController = RepresentativeController();
    _customerController = CustomerController();
    _taskController = TaskController(
      customerController: _customerController,
      representativeController: _representativeController,
    );
    _reportController = ReportController();
    _performanceController = PerformanceController(
      entries: MockPerformanceData.generate(
        _representativeController.assignableRecords,
      ),
    );
    _representativeController.addListener(_refreshPerformanceEntries);
    _notificationController = NotificationController();
    _settingsController = SettingsController();
  }

  @override
  void dispose() {
    _representativeController.removeListener(_refreshPerformanceEntries);
    _navigationController.dispose();
    _representativeController.dispose();
    _customerController.dispose();
    _taskController.dispose();
    _reportController.dispose();
    _performanceController.dispose();
    _notificationController.dispose();
    _settingsController.dispose();
    super.dispose();
  }

  void _refreshPerformanceEntries() {
    _performanceController.replaceEntries(
      MockPerformanceData.generate(_representativeController.assignableRecords),
    );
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
              child: _buildSectionContent(section),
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
        tooltip: _backTooltip(section),
        onPressed: _backAction(section),
        icon: const Icon(Icons.arrow_back_rounded),
      ),
      title: Text(section.label),
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, thickness: 1),
      ),
    );
  }

  Widget _buildSectionContent(AppSection section) {
    return switch (section) {
      AppSection.dashboard => DashboardScreen(
        onNavigate: _navigationController.selectSection,
        representativeController: _representativeController,
        taskController: _taskController,
        performanceController: _performanceController,
        notificationController: _notificationController,
      ),
      AppSection.more => MoreScreen(
        onSelectSection: _navigationController.selectSection,
      ),
      AppSection.representatives => RepresentativesScreen(
        controller: _representativeController,
        onOpenDetails: _navigationController.openRepresentative,
      ),
      AppSection.customers => CustomersScreen(
        controller: _customerController,
        onOpenDetails: _navigationController.openCustomer,
      ),
      AppSection.representativeDetails => _buildRepresentativeDetails(),
      AppSection.customerDetails => _buildCustomerDetails(),
      AppSection.tasks => TasksScreen(
        controller: _taskController,
        customerController: _customerController,
        representativeController: _representativeController,
      ),
      AppSection.reports => ReportsScreen(controller: _reportController),
      AppSection.performance => PerformanceScreen(
        controller: _performanceController,
      ),
      AppSection.notifications => NotificationsScreen(
        controller: _notificationController,
      ),
      AppSection.settings => SettingsScreen(
        controller: _settingsController,
        onSignOut: widget.onSignOut,
      ),
      AppSection.companyProfile => CompanyProfileScreen(
        controller: _settingsController,
      ),
    };
  }

  Widget _buildRepresentativeDetails() {
    final record = _navigationController.selectedRepresentative;
    if (record == null) {
      throw StateError('Representative details opened without a selection.');
    }
    return RepresentativeDetailsScreen(
      record: record,
      onEdit: () => _editRepresentative(record),
      onArchive: () => _archiveRepresentative(record),
    );
  }

  Widget _buildCustomerDetails() {
    final record = _navigationController.selectedCustomer;
    if (record == null) {
      throw StateError('Customer details opened without a selection.');
    }
    return CustomerDetailsScreen(
      record: record,
      onEdit: () => _editCustomer(record),
      onArchive: () => _archiveCustomer(record),
    );
  }

  VoidCallback _backAction(AppSection section) {
    return switch (section) {
      AppSection.representativeDetails =>
        _navigationController.returnToRepresentatives,
      AppSection.customerDetails => _navigationController.returnToCustomers,
      _ => _navigationController.returnToDashboard,
    };
  }

  String _backTooltip(AppSection section) {
    return switch (section) {
      AppSection.representativeDetails => 'Back to representatives',
      AppSection.customerDetails => 'Back to customers',
      _ => 'Back to dashboard',
    };
  }

  Future<void> _editRepresentative(RepresentativeRecord record) async {
    final updated = await showDialog<RepresentativeRecord>(
      context: context,
      builder: (_) => RepresentativeFormDialog(initialRecord: record),
    );
    if (updated == null || !mounted) {
      return;
    }
    _representativeController.update(updated);
    _navigationController.openRepresentative(updated);
    _showMessage('Representative details updated.');
  }

  Future<void> _archiveRepresentative(RepresentativeRecord record) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Archive representative?'),
        content: Text('${record.name} will be removed from the active list.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Archive'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    _representativeController.archive(record.id);
    _navigationController.returnToRepresentatives();
    _showMessage('${record.name} archived.');
  }

  Future<void> _editCustomer(CustomerRecord record) async {
    final updated = await showDialog<CustomerRecord>(
      context: context,
      builder: (_) => CustomerFormDialog(initialRecord: record),
    );
    if (updated == null || !mounted) {
      return;
    }
    _customerController.update(updated);
    _navigationController.openCustomer(updated);
    _showMessage('Customer details updated.');
  }

  Future<void> _archiveCustomer(CustomerRecord record) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Archive customer?'),
        content: Text('${record.name} will be removed from the customer list.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Archive'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    _customerController.archive(record.id);
    _navigationController.returnToCustomers();
    _showMessage('${record.name} archived.');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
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
