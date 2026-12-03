import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medtrack_company_app/views/widgets/company_app_shell.dart';

void main() {
  testWidgets('shows the MedTrack dashboard and primary navigation', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: CompanyAppShell()));

    expect(find.text('MedTrack'), findsOneWidget);
    expect(find.text('Good morning,'), findsOneWidget);
    expect(find.text('ABC Pharma 👋'), findsOneWidget);
    expect(find.byKey(const ValueKey('tab-dashboard')), findsOneWidget);
    expect(find.byKey(const ValueKey('tab-representatives')), findsOneWidget);
    expect(find.byKey(const ValueKey('tab-customers')), findsOneWidget);
    expect(find.byKey(const ValueKey('tab-reports')), findsOneWidget);
    expect(find.byKey(const ValueKey('tab-more')), findsOneWidget);
  });

  testWidgets('navigates to more tools and opens a secondary section', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: CompanyAppShell()));

    await tester.tap(find.byKey(const ValueKey('tab-more')));
    await tester.pumpAndSettle();
    expect(find.text('More tools'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('more-tasks')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('section-tasks')), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      4,
    );
  });

  testWidgets('fits narrow and wide layouts without overflow', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    await tester.pumpWidget(const MaterialApp(home: CompanyAppShell()));
    final narrowException = tester.takeException();
    expect(narrowException, isNull, reason: '$narrowException');

    await tester.binding.setSurfaceSize(const Size(1280, 900));
    await tester.pump();
    expect(tester.takeException(), isNull);

    addTearDown(() => tester.binding.setSurfaceSize(null));
  });

  testWidgets('all app sections fit narrow and wide desktop-sized windows', (
    tester,
  ) async {
    for (final size in const [Size(360, 640), Size(1280, 720)]) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(
        MaterialApp(
          home: CompanyAppShell(key: ValueKey('shell-${size.width}')),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      for (final tab in ['representatives', 'customers', 'reports', 'more']) {
        await tester.tap(find.byKey(ValueKey('tab-$tab')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'Tab: $tab at $size');
      }

      for (final section in [
        'tasks',
        'visits',
        'medicines',
        'performance',
        'notifications',
        'settings',
        'companyProfile',
      ]) {
        final option = find.byKey(ValueKey('more-$section'));
        await tester.ensureVisible(option);
        await tester.pumpAndSettle();
        await tester.tap(option);
        await tester.pumpAndSettle();
        final exception = tester.takeException();
        expect(exception, isNull, reason: 'Section: $section at $size');
        if (section == 'companyProfile') {
          expect(
            find.byKey(const ValueKey('section-companyProfile')),
            findsOneWidget,
          );
        }
        await tester.tap(find.byKey(const ValueKey('tab-more')));
        await tester.pumpAndSettle();
      }
    }

    addTearDown(() => tester.binding.setSurfaceSize(null));
  });
}
