import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medtrack_company_app/views/widgets/company_app_shell.dart';

Future<void> openTasks(WidgetTester tester) async {
  await tester.pumpWidget(const MaterialApp(home: CompanyAppShell()));
  await tester.tap(find.byKey(const ValueKey('tab-more')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('more-tasks')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('tasks can be searched, filtered, and paged', (tester) async {
    await openTasks(tester);

    expect(find.byKey(const ValueKey('task-card-task-1')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('task-filter-overdue')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('task-card-task-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('task-card-task-6')), findsOneWidget);
    expect(find.byKey(const ValueKey('task-card-task-1')), findsNothing);

    await tester.enterText(
      find.byKey(const ValueKey('task-search')),
      'GlucoCare',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('task-card-task-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('task-card-task-6')), findsNothing);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('task-filter-all')));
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
    expect(find.byKey(const ValueKey('task-card-task-6')), findsOneWidget);
  });

  testWidgets('tasks can be assigned and validated on creation', (
    tester,
  ) async {
    await openTasks(tester);
    final createButton = find.byKey(const ValueKey('create-task'));
    await tester.scrollUntilVisible(
      createButton,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(createButton);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('save-task')));
    await tester.pumpAndSettle();
    expect(find.text('Select an option'), findsNWidgets(2));
    expect(find.text('This field is required'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('task-customer')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cairo Medical Center').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('task-representative')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ahmed Mohamed').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('task-medicine')),
      'NewCare 20mg',
    );
    await tester.tap(find.byKey(const ValueKey('save-task')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('save-task')), findsNothing);
    expect(find.text('Task assigned to Ahmed Mohamed.'), findsOneWidget);
    expect(find.text('Showing 1-5 of 9'), findsOneWidget);
    final createdTask = find.byKey(const ValueKey('task-card-task-9'));
    await tester.drag(find.byType(ListView).first, const Offset(0, 1000));
    await tester.pumpAndSettle();
    expect(find.text('NewCare 20mg'), findsOneWidget);
    expect(createdTask, findsOneWidget);
    expect(
      find.descendant(of: createdTask, matching: find.text('NewCare 20mg')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: createdTask, matching: find.text('Ahmed Mohamed')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('task-actions-task-9')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('task-medicine')),
      'NewCare Plus 20mg',
    );
    await tester.tap(find.byKey(const ValueKey('save-task')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: createdTask,
        matching: find.text('NewCare Plus 20mg'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('task status can be completed and archived', (tester) async {
    await openTasks(tester);
    await tester.tap(find.byKey(const ValueKey('task-actions-task-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark completed'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('task-filter-completed')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('task-card-task-1')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('task-actions-task-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Archive').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Archive').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('task-card-task-1')), findsNothing);
  });
}
