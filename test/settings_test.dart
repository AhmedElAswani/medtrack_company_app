import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medtrack_company_app/controllers/settings_controller.dart';
import 'package:medtrack_company_app/views/widgets/company_app_shell.dart';

Future<void> openSettings(
  WidgetTester tester, {
  VoidCallback? onSignOut,
}) async {
  await tester.pumpWidget(
    MaterialApp(home: CompanyAppShell(onSignOut: onSignOut)),
  );
  await tester.tap(find.byKey(const ValueKey('tab-more')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('more-settings')));
  await tester.pumpAndSettle();
}

void main() {
  test('API-mode settings do not start with demo company details', () {
    final controller = SettingsController(apiMode: true);
    expect(controller.companyName, isEmpty);
    expect(controller.contactEmail, isEmpty);
    expect(controller.contactPhone, isEmpty);
    controller.dispose();
  });

  testWidgets('settings update company details and preferences', (
    tester,
  ) async {
    await openSettings(tester);
    await tester.tap(find.byKey(const ValueKey('edit-company-information')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('company-name-input')),
      'Northstar Health',
    );
    await tester.enterText(
      find.byKey(const ValueKey('company-email-input')),
      'admin@northstar.health',
    );
    await tester.enterText(
      find.byKey(const ValueKey('company-phone-input')),
      '+1 555 120 0099',
    );
    await tester.tap(find.byKey(const ValueKey('save-company-information')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('company-setting-name')), findsOneWidget);
    expect(find.text('Northstar Health'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('email-notifications-setting')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('email-notifications-setting')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<SwitchListTile>(
            find.byKey(const ValueKey('email-notifications-setting')),
          )
          .value,
      isFalse,
    );

    await tester.ensureVisible(find.byKey(const ValueKey('setting-language')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('setting-language')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('option-arabic')));
    await tester.pumpAndSettle();
    expect(find.text('Arabic'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('setting-report-format')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('setting-report-format')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('option-excel')));
    await tester.pumpAndSettle();
    expect(find.text('Excel'), findsOneWidget);

    await tester.drag(find.byType(ListView).first, const Offset(0, -900));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('two-factor-setting')));
    await tester.pumpAndSettle();
    expect(
      find.text('Add an extra layer of account security.'),
      findsOneWidget,
    );
  });

  testWidgets('password change validates and logout confirms', (tester) async {
    var signedOut = false;
    await openSettings(tester, onSignOut: () => signedOut = true);
    await tester.drag(find.byType(ListView).first, const Offset(0, -1000));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('change-password')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('save-password')));
    await tester.pumpAndSettle();
    expect(find.text('Enter your current password'), findsOneWidget);
    expect(find.text('Use at least 8 characters'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('current-password')),
      'old-password',
    );
    await tester.enterText(
      find.byKey(const ValueKey('new-password')),
      'StrongPass!23',
    );
    await tester.enterText(
      find.byKey(const ValueKey('confirm-password')),
      'StrongPass!23',
    );
    await tester.tap(find.byKey(const ValueKey('save-password')));
    await tester.pumpAndSettle();
    expect(find.text('Password could not be changed.'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('settings-logout')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings-logout')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('confirm-settings-logout')));
    await tester.pumpAndSettle();
    expect(signedOut, isTrue);
  });
}
