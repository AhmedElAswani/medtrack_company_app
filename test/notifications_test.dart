import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medtrack_company_app/controllers/notification_controller.dart';
import 'package:medtrack_company_app/views/widgets/company_app_shell.dart';

Future<void> openNotifications(WidgetTester tester) async {
  await tester.pumpWidget(const MaterialApp(home: CompanyAppShell()));
  await tester.tap(find.byKey(const ValueKey('tab-more')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('more-notifications')));
  await tester.pumpAndSettle();
}

void main() {
  test('API mode does not fall back to demo notifications', () async {
    final controller = NotificationController(apiMode: true);

    await controller.load();

    expect(controller.records, isEmpty);
    expect(controller.error, contains('API is unavailable'));
    controller.dispose();
  });

  testWidgets('notifications filter by type and unread state', (tester) async {
    await openNotifications(tester);

    expect(find.byKey(const ValueKey('notification-notice-1')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('notification-filter-unread')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('notification-notice-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('notification-notice-3')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('notification-filter-system')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('notification-notice-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('notification-notice-1')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('notification-filter-tasks')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('notification-notice-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('notification-notice-3')), findsOneWidget);
  });

  testWidgets('notifications can be marked individually and all at once', (
    tester,
  ) async {
    await openNotifications(tester);
    await tester.tap(
      find.byKey(const ValueKey('mark-notification-read-notice-1')),
    );
    await tester.pumpAndSettle();
    expect(find.text('2 unread notifications'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('mark-all-notifications-read')));
    await tester.pumpAndSettle();
    expect(find.text('0 unread notifications'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('notification-filter-unread')));
    await tester.pumpAndSettle();
    expect(find.text('No notifications in this filter.'), findsOneWidget);
  });
}
