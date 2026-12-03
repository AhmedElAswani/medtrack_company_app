import 'package:material_ui/material_ui.dart';

enum AppSection {
  dashboard('Dashboard', 'Dashboard', Icons.dashboard_outlined),
  representatives('Representatives', 'Reps', Icons.people_outline_rounded),
  representativeDetails(
    'Representatives',
    'Reps',
    Icons.person_outline_rounded,
  ),
  customers('Customers', 'Customers', Icons.business_outlined),
  customerDetails('Customers', 'Customers', Icons.business_outlined),
  reports('Reports', 'Reports', Icons.description_outlined),
  more('More', 'More', Icons.grid_view_rounded),
  tasks('Tasks Management', 'Tasks', Icons.assignment_outlined),
  visits('Visits', 'Visits', Icons.location_on_outlined),
  medicines('Medicines', 'Medicines', Icons.medication_outlined),
  performance('Performance Dashboard', 'Performance', Icons.insights_rounded),
  notifications(
    'Notifications',
    'Notifications',
    Icons.notifications_none_rounded,
  ),
  settings('Company Settings', 'Settings', Icons.settings_outlined),
  companyProfile('Company Profile', 'Company Profile', Icons.apartment_rounded);

  const AppSection(this.label, this.tabLabel, this.icon);

  final String label;
  final String tabLabel;
  final IconData icon;

  static const primaryTabs = <AppSection>[
    dashboard,
    representatives,
    customers,
    reports,
    more,
  ];

  static const moreOptions = <AppSection>[
    tasks,
    visits,
    medicines,
    performance,
    notifications,
    settings,
    companyProfile,
  ];
}
