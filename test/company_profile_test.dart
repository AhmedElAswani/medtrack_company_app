import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medtrack_company_app/views/widgets/company_app_shell.dart';

void main() {
  testWidgets('app-bar profile action opens the company profile', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: CompanyAppShell()));

    await tester.tap(find.byTooltip('Company profile'));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('section-companyProfile')),
      findsOneWidget,
    );
    expect(find.text('ABC Pharma'), findsOneWidget);
    expect(find.text('Distribution Company'), findsOneWidget);
    expect(find.text('12345'), findsOneWidget);
    expect(find.text('Cairo, Egypt'), findsOneWidget);
  });
}
