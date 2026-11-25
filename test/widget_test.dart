import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medtrack_company_app/app/company_app.dart';

void main() {
  testWidgets('shows the MedTrack dashboard and primary navigation', (
    tester,
  ) async {
    await tester.pumpWidget(const CompanyApp());

    expect(find.text('MedTrack'), findsOneWidget);
    expect(find.text('Good morning, Ahmed'), findsOneWidget);
    expect(find.byKey(const ValueKey('tab-dashboard')), findsOneWidget);
    expect(find.byKey(const ValueKey('tab-representatives')), findsOneWidget);
    expect(find.byKey(const ValueKey('tab-customers')), findsOneWidget);
    expect(find.byKey(const ValueKey('tab-reports')), findsOneWidget);
    expect(find.byKey(const ValueKey('tab-more')), findsOneWidget);
  });

  testWidgets('navigates to more tools and opens a secondary section', (
    tester,
  ) async {
    await tester.pumpWidget(const CompanyApp());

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
    await tester.pumpWidget(const CompanyApp());
    final narrowException = tester.takeException();
    expect(narrowException, isNull, reason: '$narrowException');

    await tester.binding.setSurfaceSize(const Size(1280, 900));
    await tester.pump();
    expect(tester.takeException(), isNull);

    addTearDown(() => tester.binding.setSurfaceSize(null));
  });
}
