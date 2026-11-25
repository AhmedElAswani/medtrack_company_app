import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medtrack_company_app/controllers/performance_controller.dart';
import 'package:medtrack_company_app/models/performance_entry.dart';
import 'package:medtrack_company_app/views/widgets/company_app_shell.dart';

void main() {
  testWidgets('performance dashboard shows team metrics and rankings', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: CompanyAppShell()));
    await tester.tap(find.byKey(const ValueKey('tab-more')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('more-performance')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('section-performance')), findsOneWidget);
    expect(find.text('Average Rating'), findsOneWidget);
    expect(find.text('Total Visits'), findsOneWidget);
    expect(find.text('On-Time Rate'), findsOneWidget);
    expect(find.text('Performance Trend'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('performance-date-range')));
    await tester.pumpAndSettle();
    expect(find.text('Select analytics date range'), findsOneWidget);
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    final firstPerformer = find.byKey(
      const ValueKey('top-performer-Ahmed Mohamed'),
    );
    await tester.drag(find.byType(ListView).first, const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(firstPerformer, findsOneWidget);
  });

  test('performance metrics recalculate for the selected date range', () {
    final today = DateTime(2025, 5, 20);
    final controller = PerformanceController(
      today: today,
      entries: [
        PerformanceEntry(
          representativeName: 'Nadia',
          date: today.subtract(const Duration(days: 1)),
          visits: 10,
          onTimeVisits: 8,
          averageRating: 4.5,
        ),
        PerformanceEntry(
          representativeName: 'Nadia',
          date: today,
          visits: 15,
          onTimeVisits: 15,
          averageRating: 4.7,
        ),
        PerformanceEntry(
          representativeName: 'Omar',
          date: today,
          visits: 4,
          onTimeVisits: 3,
          averageRating: 4.0,
        ),
      ],
    );

    expect(controller.totalVisits, 29);
    expect(controller.onTimeRate, 90);
    expect(controller.topPerformers.first.representativeName, 'Nadia');

    controller.selectDateRange(today, today);
    expect(controller.totalVisits, 19);
    expect(controller.onTimeRate, 95);
    expect(controller.trendValues, [19]);

    controller.selectDateRange(
      today.subtract(const Duration(days: 10)),
      today.subtract(const Duration(days: 8)),
    );
    expect(controller.totalVisits, 0);
    expect(controller.onTimeRate, 0);
    expect(controller.topPerformers, isEmpty);
    controller.dispose();
  });
}
