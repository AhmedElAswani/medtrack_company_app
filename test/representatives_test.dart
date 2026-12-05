import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medtrack_company_app/views/widgets/company_app_shell.dart';
import 'package:medtrack_company_app/views/screens/representative_form_dialog.dart';

void main() {
  testWidgets('API representative invitation never asks for a password', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: RepresentativeFormDialog(apiMode: true)),
      ),
    );

    expect(find.byKey(const ValueKey('rep-password')), findsNothing);
    expect(find.text('Initial Password'), findsNothing);
    expect(find.byKey(const ValueKey('rep-active')), findsNothing);
    expect(
      find.textContaining('activate their account after setting a password'),
      findsOneWidget,
    );
  });

  testWidgets('representatives can be searched, filtered, and paged', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: CompanyAppShell()));
    await tester.tap(find.byKey(const ValueKey('tab-representatives')));
    await tester.pumpAndSettle();

    expect(find.text('Ahmed Mohamed'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('representative-search')),
      'Sara Ali',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('representative-rep-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('representative-rep-1')), findsNothing);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('filter-inactive')));
    await tester.pumpAndSettle();
    expect(find.text('Ali Mahmoud'), findsOneWidget);
    expect(find.text('Sara Ali'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('filter-all')));
    await tester.pumpAndSettle();
    final nextPage = find.byKey(const ValueKey('next-page'));
    await tester.scrollUntilVisible(
      nextPage,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(nextPage);
    await tester.pumpAndSettle();
    expect(find.text('2 / 2'), findsOneWidget);

    await tester.drag(find.byType(ListView).first, const Offset(0, 600));
    await tester.pumpAndSettle();
    expect(find.text('Mariam Nabil'), findsOneWidget);
  });

  testWidgets('representative profile supports edit and confirmed archive', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: CompanyAppShell()));
    await tester.tap(find.byKey(const ValueKey('tab-representatives')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ahmed Mohamed'));
    await tester.pumpAndSettle();

    expect(find.text('ahmed.mohamed@abcpharma.com'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('edit-representative-details')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('rep-name')),
      'Ahmed El Sayed',
    );
    await tester.tap(find.byKey(const ValueKey('save-representative')));
    await tester.pumpAndSettle();
    expect(find.text('Ahmed El Sayed'), findsOneWidget);

    await tester.tap(find.byTooltip('Representative options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Archive representative'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Archive'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('section-representatives')), findsNothing);
    expect(find.byKey(const ValueKey('representative-rep-1')), findsNothing);
  });

  testWidgets('adding a representative validates and updates the list', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: CompanyAppShell()));
    await tester.tap(find.byKey(const ValueKey('tab-representatives')));
    await tester.pumpAndSettle();
    final addButton = find.byKey(const ValueKey('add-representative'));
    await tester.scrollUntilVisible(
      addButton,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(addButton);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('save-representative')));
    await tester.pumpAndSettle();
    expect(find.text('This field is required'), findsNWidgets(3));

    await tester.enterText(
      find.byKey(const ValueKey('rep-name')),
      'Laila Saeed',
    );
    await tester.enterText(
      find.byKey(const ValueKey('rep-phone')),
      '+20 010 2222 3333',
    );
    await tester.enterText(
      find.byKey(const ValueKey('rep-email')),
      'laila.saeed@abcpharma.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('rep-city')),
      'Cairo, Egypt',
    );
    await tester.tap(find.byKey(const ValueKey('save-representative')));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView).first, const Offset(0, 600));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('representative-search')),
      'Laila Saeed',
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('representative-rep-9')),
        matching: find.text('Laila Saeed'),
      ),
      findsOneWidget,
    );
  });
}
