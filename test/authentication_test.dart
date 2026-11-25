import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medtrack_company_app/app/company_app.dart';
import 'package:medtrack_company_app/views/screens/login_screen.dart';

void main() {
  testWidgets('splash opens the company login screen', (tester) async {
    await tester.pumpWidget(const CompanyApp());
    expect(find.text('Company Administration'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();

    expect(find.text('Company Login'), findsOneWidget);
    expect(find.byKey(const ValueKey('login-email')), findsOneWidget);
    expect(find.byKey(const ValueKey('login-password')), findsOneWidget);
  });

  testWidgets('valid company credentials enter the local dashboard', (
    tester,
  ) async {
    await tester.pumpWidget(const CompanyApp());
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('login-email')),
      'admin@abcpharma.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('login-password')),
      'medtrack123',
    );
    await tester.tap(find.byKey(const ValueKey('sign-in')));
    await tester.pumpAndSettle();

    expect(find.text('ABC Pharma 👋'), findsOneWidget);
    expect(find.text('Performance Overview'), findsOneWidget);
  });

  testWidgets('login form validates email and password before sign-in', (
    tester,
  ) async {
    var signedIn = false;
    await tester.pumpWidget(
      MaterialApp(home: LoginScreen(onSignIn: () => signedIn = true)),
    );

    await tester.tap(find.byKey(const ValueKey('sign-in')));
    await tester.pumpAndSettle();
    expect(find.text('Enter your company email'), findsOneWidget);
    expect(signedIn, isFalse);

    await tester.enterText(
      find.byKey(const ValueKey('login-email')),
      'not-an-email',
    );
    await tester.enterText(find.byKey(const ValueKey('login-password')), '123');
    await tester.tap(find.byKey(const ValueKey('sign-in')));
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('Password must be at least 6 characters'), findsOneWidget);
    expect(signedIn, isFalse);
  });

  testWidgets('forgot password validates and confirms a local reset', (
    tester,
  ) async {
    await tester.pumpWidget(MaterialApp(home: LoginScreen(onSignIn: () {})));
    await tester.tap(find.byKey(const ValueKey('forgot-password')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('reset-email')),
      'admin@abcpharma.com',
    );
    await tester.tap(find.text('Send Reset Link'));
    await tester.pumpAndSettle();

    expect(
      find.text('Password reset simulated for admin@abcpharma.com.'),
      findsOneWidget,
    );
  });
}
