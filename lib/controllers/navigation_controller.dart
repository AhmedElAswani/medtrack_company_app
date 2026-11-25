import 'package:flutter/foundation.dart';

import '../models/app_section.dart';

class NavigationController extends ChangeNotifier {
  AppSection _currentSection = AppSection.dashboard;

  AppSection get currentSection => _currentSection;

  int get selectedTabIndex {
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
    if (_currentSection == section) {
      return;
    }
    _currentSection = section;
    notifyListeners();
  }

  void returnToDashboard() {
    selectSection(AppSection.dashboard);
  }
}
