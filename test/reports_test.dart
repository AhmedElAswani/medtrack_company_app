import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medtrack_company_app/views/widgets/company_app_shell.dart';

Future<void> openReports(WidgetTester tester) async {
  await tester.pumpWidget(const MaterialApp(home: CompanyAppShell()));
  await tester.tap(find.byKey(const ValueKey('tab-reports')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('reports can be searched and filtered by review status', (
    tester,
  ) async {
    await openReports(tester);

    expect(find.byKey(const ValueKey('report-card-report-1')), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('report-search')),
      'Modern Pharma',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('report-card-report-3')), findsOneWidget);
    expect(find.byKey(const ValueKey('report-card-report-1')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('report-filter-approved')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('report-card-report-3')), findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('report-filter-needsRevision')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('report-card-report-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('report-card-report-7')), findsOneWidget);
  });

  testWidgets('reports can be approved or returned with revision notes', (
    tester,
  ) async {
    await openReports(tester);

    await tester.tap(find.byKey(const ValueKey('view-report-report-1')));
    await tester.pumpAndSettle();
    expect(find.text('Visit Summary'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('approve-report-report-1')));
    await tester.pumpAndSettle();
    final approvedReport = find.byKey(const ValueKey('report-card-report-1'));
    expect(
      find.descendant(of: approvedReport, matching: find.text('Approved')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('report-filter-pending')));
    await tester.pumpAndSettle();
    final revisionReport = find.byKey(const ValueKey('view-report-report-4'));
    await tester.ensureVisible(revisionReport);
    await tester.pumpAndSettle();
    await tester.tap(revisionReport);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('request-revision-report-4')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('revision-note')),
      'Add the customer follow-up date.',
    );
    await tester.tap(find.byKey(const ValueKey('submit-revision')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('report-filter-needsRevision')));
    await tester.pumpAndSettle();
    final returnedReport = find.byKey(const ValueKey('report-card-report-4'));
    expect(
      find.descendant(
        of: returnedReport,
        matching: find.text('Needs Revision'),
      ),
      findsOneWidget,
    );
  });
}
