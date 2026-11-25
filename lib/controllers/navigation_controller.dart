import 'package:flutter/foundation.dart';

import '../models/app_section.dart';
import '../models/customer_record.dart';
import '../models/representative_record.dart';

class NavigationController extends ChangeNotifier {
  AppSection _currentSection = AppSection.dashboard;
  RepresentativeRecord? _selectedRepresentative;
  CustomerRecord? _selectedCustomer;

  AppSection get currentSection => _currentSection;
  RepresentativeRecord? get selectedRepresentative => _selectedRepresentative;
  CustomerRecord? get selectedCustomer => _selectedCustomer;

  int get selectedTabIndex {
    if (_currentSection == AppSection.representativeDetails) {
      return AppSection.primaryTabs.indexOf(AppSection.representatives);
    }
    if (_currentSection == AppSection.customerDetails) {
      return AppSection.primaryTabs.indexOf(AppSection.customers);
    }
    final tabIndex = AppSection.primaryTabs.indexOf(_currentSection);
    return tabIndex < 0 ? AppSection.primaryTabs.length - 1 : tabIndex;
  }

  void selectTab(int index) {
    if (index < 0 || index >= AppSection.primaryTabs.length) {
      return;
    }
    selectSection(AppSection.primaryTabs[index]);
  }

  void selectSection(AppSection section) {
    final changed = _currentSection != section;
    if (section != AppSection.representativeDetails) {
      _selectedRepresentative = null;
    }
    if (section != AppSection.customerDetails) {
      _selectedCustomer = null;
    }
    if (!changed) {
      return;
    }
    _currentSection = section;
    notifyListeners();
  }

  void openRepresentative(RepresentativeRecord record) {
    _selectedRepresentative = record;
    _selectedCustomer = null;
    _currentSection = AppSection.representativeDetails;
    notifyListeners();
  }

  void returnToRepresentatives() {
    selectSection(AppSection.representatives);
  }

  void openCustomer(CustomerRecord record) {
    _selectedCustomer = record;
    _selectedRepresentative = null;
    _currentSection = AppSection.customerDetails;
    notifyListeners();
  }

  void returnToCustomers() {
    selectSection(AppSection.customers);
  }

  void returnToDashboard() {
    selectSection(AppSection.dashboard);
  }
}
