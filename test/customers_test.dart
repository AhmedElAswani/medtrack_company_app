import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medtrack_company_app/views/widgets/company_app_shell.dart';

void main() {
  testWidgets('customers can search and filter by active state', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: CompanyAppShell()));
    await tester.tap(find.byKey(const ValueKey('tab-customers')));
    await tester.pumpAndSettle();

    expect(find.text('Cairo Medical Center'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('customer-search')),
      'Alexandria',
    );
    await tester.pumpAndSettle();
    expect(find.text('Modern Pharma'), findsOneWidget);
    expect(find.byKey(const ValueKey('customer-customer-1')), findsNothing);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('filter-inactive')));
    await tester.pumpAndSettle();
    expect(find.text('Pharma Care'), findsOneWidget);
    expect(find.text('Cairo Medical Center'), findsNothing);
  });

  testWidgets('customer details show a local map preview', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CompanyAppShell()));
    await tester.tap(find.byKey(const ValueKey('tab-customers')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cairo Medical Center'));
    await tester.pumpAndSettle();

    expect(find.text('+20 2 2345 6789'), findsOneWidget);
    await tester.tap(find.text('Location'));
    await tester.pumpAndSettle();
    final mapButton = find.byKey(const ValueKey('view-customer-map'));
    await tester.ensureVisible(mapButton);
    await tester.pumpAndSettle();
    await tester.tap(mapButton);
    await tester.pumpAndSettle();

    expect(find.text('Customer Location'), findsOneWidget);
    expect(
      find.text('Map preview is simulated for this prototype.'),
      findsOneWidget,
    );
  });

  testWidgets('adding a customer validates and updates the directory', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: CompanyAppShell()));
    await tester.tap(find.byKey(const ValueKey('tab-customers')));
    await tester.pumpAndSettle();
    final addButton = find.byKey(const ValueKey('add-customer'));
    await tester.scrollUntilVisible(
      addButton,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(addButton);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('customer-name')),
      'Sunrise Clinic',
    );
    await tester.enterText(
      find.byKey(const ValueKey('customer-address')),
      'Garden Street 12',
    );
    await tester.enterText(
      find.byKey(const ValueKey('customer-city')),
      'Cairo, Egypt',
    );
    await tester.enterText(
      find.byKey(const ValueKey('customer-phone')),
      '+20 2 3333 4444',
    );
    await tester.enterText(
      find.byKey(const ValueKey('customer-email')),
      'hello@sunriseclinic.com',
    );
    await tester.tap(find.byKey(const ValueKey('save-customer')));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView).first, const Offset(0, 600));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('customer-search')),
      'Sunrise Clinic',
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('customer-customer-8')),
        matching: find.text('Sunrise Clinic'),
      ),
      findsOneWidget,
    );
  });
}
