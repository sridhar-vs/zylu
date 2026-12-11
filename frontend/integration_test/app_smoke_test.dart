import 'package:employee_app/main.dart' as app;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

/// End-to-end smoke test against the local PHP API.
///
/// Start the backend first (`php -S 0.0.0.0:8000 -t public`), then run:
///
/// flutter test integration_test -d "iPhone 17"
/// flutter test integration_test -d emulator-5554
Future<void> _pumpUntil(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 20),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(deadline)) {
    await tester.pump(const Duration(milliseconds: 250));
    if (finder.evaluate().isNotEmpty) return;
  }
  fail('Timed out waiting for $finder');
}

Future<void> _settle(WidgetTester tester, [int millis = 800]) async {
  await tester.pump();
  await tester.pump(Duration(milliseconds: millis));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('types credentials, signs in, searches and opens insights', (
    tester,
  ) async {
    await app.main();

    final signIn = find.widgetWithText(FilledButton, 'Sign in');
    await _pumpUntil(tester, find.byType(TextField));

    // Type into both fields to exercise real iOS/Android keyboard input.
    if (signIn.evaluate().isNotEmpty) {
      final fields = find.byType(TextFormField);
      expect(fields, findsNWidgets(2));

      await tester.enterText(fields.at(0), 'admin@zylu.local');
      await tester.enterText(fields.at(1), 'Admin@123');
      await _settle(tester);
      expect(find.text('admin@zylu.local'), findsOneWidget);

      await tester.tap(signIn);
      await tester.pump();
    }

    await _pumpUntil(tester, find.text('Arjun Mehta'));
    expect(find.textContaining('5+ yrs'), findsWidgets);

    // Typing in the directory search field filters through the API.
    final search = find.byType(TextField).first;
    await tester.enterText(search, 'priya');
    await _pumpUntil(tester, find.text('Priya Nair'));

    // Clearing the query brings the full first page back.
    await tester.enterText(search, '');
    await _pumpUntil(tester, find.text('Aakash Reddy'));

    FocusManager.instance.primaryFocus?.unfocus();
    await _settle(tester);

    // Bottom navigation → dashboard.
    await tester.tap(find.text('Dashboard').last);
    await _pumpUntil(tester, find.text('Total employees'));

    // Theme toggle round-trip.
    final darkIcon = find.byIcon(Icons.dark_mode_outlined);
    if (darkIcon.evaluate().isNotEmpty) {
      await tester.tap(darkIcon.first);
      await _settle(tester);
      expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);

      await tester.tap(find.byIcon(Icons.light_mode_outlined).first);
      await _settle(tester);
      expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
    }
  });
}
