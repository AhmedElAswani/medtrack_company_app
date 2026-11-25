import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medtrack_company_app/controllers/dashboard_controller.dart';
import 'package:medtrack_company_app/theme/app_theme.dart';
import 'package:medtrack_company_app/views/widgets/dashboard_charts.dart';
import 'package:medtrack_company_app/views/widgets/company_app_shell.dart';

void main() {
  test('dashboard date defaults to today', () {
    final controller = DashboardController();
    final today = DateTime.now();

    expect(controller.selectedDate.year, today.year);
    expect(controller.selectedDate.month, today.month);
    expect(controller.selectedDate.day, today.day);
    controller.dispose();
  });

  testWidgets('dashboard displays mock KPIs, charts, and quick actions', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const CompanyAppShell()),
    );

    expect(find.text('25'), findsOneWidget);
    expect(find.text('142'), findsOneWidget);
    expect(find.text('118'), findsOneWidget);
    expect(find.text('24'), findsOneWidget);
    expect(find.text('Performance Overview'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Task Status'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Task Status'), findsOneWidget);
    expect(find.byType(TaskStatusDonut), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Quick Actions'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Quick Actions'), findsOneWidget);
  });

  testWidgets('dashboard date filter opens a date picker', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const CompanyAppShell()),
    );

    await tester.tap(find.byKey(const ValueKey('dashboard-date-filter')));
    await tester.pumpAndSettle();
    expect(find.text('Select dashboard date'), findsOneWidget);
  });

  testWidgets('quick action navigates to task management', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const CompanyAppShell()),
    );

    final addTask = find.byKey(const ValueKey('quick-action-add-task'));
    await tester.scrollUntilVisible(
      addTask,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(addTask);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('section-tasks')), findsOneWidget);
  });
}
