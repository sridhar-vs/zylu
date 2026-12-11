import 'package:employee_app/main.dart' as app;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Drives the real app and captures simulator screenshots.
///
/// Start the API, then run:
///
/// flutter drive \
///   --driver=test_driver/integration_test.dart \
///   --target=integration_test/ios_flows_test.dart \
///   -d "iPhone 17"
Future<void> _pumpUntil(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 25),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(deadline)) {
    await tester.pump(const Duration(milliseconds: 250));
    if (finder.evaluate().isNotEmpty) return;
  }
  fail('Timed out waiting for $finder');
}

Future<void> _settle(WidgetTester tester, [int millis = 900]) async {
  await tester.pump();
  await tester.pump(Duration(milliseconds: millis));
}

Future<void> _capture(
  IntegrationTestWidgetsFlutterBinding binding,
  WidgetTester tester,
  String name,
) async {
  // Let the route/theme transition finish so the native capture is clean.
  await Future<void>.delayed(const Duration(milliseconds: 700));
  await tester.pump();
  await binding.takeScreenshot(name);
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('walks the core screens and captures them', (tester) async {
    // Start signed out so the first screenshot is always the login form.
    final preferences = await SharedPreferences.getInstance();
    await preferences.clear();

    await app.main();
    await _pumpUntil(tester, find.byType(TextFormField));

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'admin@zylu.local');
    await tester.enterText(fields.at(1), 'Admin@123');
    FocusManager.instance.primaryFocus?.unfocus();
    await _settle(tester, 1200);
    await _capture(binding, tester, 'ios-01-login');

    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await _pumpUntil(tester, find.text('Arjun Mehta'));
    await _settle(tester, 2000);
    await _capture(binding, tester, 'ios-02-directory-light');

    // Employee profile.
    await tester.tap(find.text('Ananya Rao'));
    await _pumpUntil(tester, find.text('Employee profile'));
    await _settle(tester, 1500);
    await _capture(binding, tester, 'ios-03-profile');

    await tester.pageBack();
    await _pumpUntil(tester, find.text('Aakash Reddy'));
    await _settle(tester);

    // Dashboard.
    await tester.tap(find.text('Dashboard').last);
    await _pumpUntil(tester, find.text('Total employees'));
    await _settle(tester, 1500);
    await _capture(binding, tester, 'ios-04-dashboard');

    // Dark theme on the dashboard.
    final darkIcon = find.byIcon(Icons.dark_mode_outlined);
    if (darkIcon.evaluate().isNotEmpty) {
      await tester.tap(darkIcon.first);
      await _settle(tester, 1500);
    }

    // Back to the directory in dark mode, then open the create form.
    await tester.tap(find.text('Employees').last);
    await _pumpUntil(tester, find.text('Aakash Reddy'));
    await _settle(tester, 1200);
    await _capture(binding, tester, 'ios-06-directory-dark');

    final addButton = find.text('Add employee');
    if (addButton.evaluate().isNotEmpty) {
      await tester.tap(addButton.first);
      await _pumpUntil(tester, find.text('Personal details'));
      await _settle(tester, 1200);
      await _capture(binding, tester, 'ios-07-create-form');

      await tester.pageBack();
      await _pumpUntil(tester, find.text('Aakash Reddy'));
    }

    // End on the dark dashboard (also checked with a live simulator capture).
    await tester.tap(find.text('Dashboard').last);
    await _pumpUntil(tester, find.text('Total employees'));
    await _settle(tester, 3000);
    await _capture(binding, tester, 'ios-05-dashboard-dark');
  });
}
