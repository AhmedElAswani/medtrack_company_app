import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medtrack_company_app/controllers/customer_controller.dart';
import 'package:medtrack_company_app/controllers/dashboard_controller.dart';
import 'package:medtrack_company_app/controllers/performance_controller.dart';
import 'package:medtrack_company_app/controllers/representative_controller.dart';
import 'package:medtrack_company_app/controllers/task_controller.dart';
import 'package:medtrack_company_app/data/mock_performance_data.dart';
import 'package:medtrack_company_app/models/task_record.dart';
import 'package:medtrack_company_app/theme/app_theme.dart';
import 'package:medtrack_company_app/views/widgets/dashboard_charts.dart';
import 'package:medtrack_company_app/views/widgets/company_app_shell.dart';

void main() {
  test('dashboard date defaults to today', () {
    final representatives = RepresentativeController();
    final customers = CustomerController();
    final tasks = TaskController(
      customerController: customers,
      representativeController: representatives,
    );
    final performance = PerformanceController(
      entries: MockPerformanceData.generate(representatives.assignableRecords),
    );
    final controller = DashboardController(
      representativeController: representatives,
      taskController: tasks,
      performanceController: performance,
    );
    final today = DateTime.now();

    expect(controller.selectedDate.year, today.year);
    expect(controller.selectedDate.month, today.month);
    expect(controller.selectedDate.day, today.day);
    controller.dispose();
    performance.dispose();
    tasks.dispose();
    customers.dispose();
    representatives.dispose();
  });

  test('dashboard metrics derive from and update with management records', () {
    final representatives = RepresentativeController();
    final customers = CustomerController();
    final tasks = TaskController(
      customerController: customers,
      representativeController: representatives,
    );
    final performance = PerformanceController(
      entries: MockPerformanceData.generate(representatives.assignableRecords),
    );
    final controller = DashboardController(
      representativeController: representatives,
      taskController: tasks,
      performanceController: performance,
    );

    expect(controller.snapshot.representativeCount, 8);
    expect(controller.snapshot.taskCount, 8);
    expect(controller.snapshot.completedVisitCount, 781);
    expect(controller.snapshot.pendingTaskCount, 4);
    expect(controller.snapshot.completedTaskCount, 2);

    tasks.add(
      TaskRecord(
        id: '',
        customerId: 'customer-1',
        representativeId: 'rep-1',
        medicine: 'Dashboard test medicine',
        dueDate: DateTime.now().add(const Duration(days: 1)),
      ),
    );
    expect(controller.snapshot.taskCount, 9);
    expect(controller.snapshot.pendingTaskCount, 5);
    expect(controller.snapshot.pendingStatusCount, 5);

    controller.dispose();
    performance.dispose();
    tasks.dispose();
    customers.dispose();
    representatives.dispose();
  });

  testWidgets('dashboard displays live KPIs, charts, and recent activities', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const CompanyAppShell()),
    );

    expect(
      find.descendant(
        of: find.byKey(const ValueKey('dashboard-kpi-representatives')),
        matching: find.text('8'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('dashboard-kpi-tasks')),
        matching: find.text('8'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('dashboard-kpi-completed-visits')),
        matching: find.text('781'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('dashboard-kpi-pending-tasks')),
        matching: find.text('4'),
      ),
      findsOneWidget,
    );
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

    await tester.scrollUntilVisible(
      find.text('Recent Activities'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('dashboard-recent-activities')),
      findsOneWidget,
    );
  });

  testWidgets('dashboard uses four columns and paired cards when wide', (
    tester,
  ) async {
    for (final size in const [Size(360, 640), Size(1280, 900)]) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(
        MaterialApp(
          home: CompanyAppShell(key: ValueKey('dashboard-${size.width}')),
        ),
      );
      final grid = tester.widget<GridView>(find.byType(GridView));
      expect(
        (grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount)
            .crossAxisCount,
        4,
      );
      expect(tester.takeException(), isNull);
    }

    await tester.scrollUntilVisible(
      find.text('Task Status'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    final taskStatusTop = tester.getTopLeft(find.text('Task Status')).dy;
    final quickActionsTop = tester.getTopLeft(find.text('Quick Actions')).dy;
    expect((taskStatusTop - quickActionsTop).abs(), lessThan(2));

    addTearDown(() => tester.binding.setSurfaceSize(null));
  });

  testWidgets('dashboard pairs status and actions at mobile width', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const CompanyAppShell()),
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('dashboard-kpi-representatives')),
        matching: find.text('Reps'),
      ),
      findsOneWidget,
    );

    await tester.scrollUntilVisible(
      find.text('Quick Actions'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    final taskStatusTop = tester.getTopLeft(find.text('Task Status')).dy;
    final quickActionsTop = tester.getTopLeft(find.text('Quick Actions')).dy;
    expect((taskStatusTop - quickActionsTop).abs(), lessThan(2));
    expect(tester.takeException(), isNull);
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
    await tester.ensureVisible(addTask);
    await tester.pumpAndSettle();
    await tester.tap(addTask);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('section-tasks')), findsOneWidget);
  });
}
