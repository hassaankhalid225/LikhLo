import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:likhlo/main.dart' as app;
import 'package:material_ui/material_ui.dart';

/// Runs the real app on a device with its real database and secure storage.
/// It expects a fresh install: `adb uninstall com.hassaankhalid.likhlo`.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  Future<void> waitFor(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 300 && finder.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(finder, findsWidgets);
    await tester.pumpAndSettle();
  }

  testWidgets('add person, add entries, settle up', (tester) async {
    await app.main();
    await waitFor(tester, find.text('Next'));
    await tapText(tester, 'Next');
    await tapText(tester, 'Next');
    await tapText(tester, 'Get started');
    await waitFor(tester, find.text('No one here yet'));

    await tapText(tester, 'Add person');
    await tester.enterText(find.byKey(const ValueKey('person-name')), 'Ahmed');
    await tapText(tester, 'Save');
    await waitFor(tester, find.text('No entries yet'));

    await tapText(tester, 'I gave');
    await tester.enterText(find.byKey(const ValueKey('entry-amount')), '1500');
    await tapText(tester, 'Save');
    await waitFor(tester, find.text('History'));
    await tapText(tester, 'I received');
    await tester.enterText(
      find.byKey(const ValueKey('entry-amount')),
      '400.50',
    );
    await tapText(tester, 'Save');
    await waitFor(tester, find.text('\u2066Rs\u00A01,099.50\u2069'));

    await tapText(tester, 'Settle up');
    await tapText(tester, 'Settle up');
    await waitFor(tester, find.text('Settled'));
    expect(find.text('Balance: settled'), findsOneWidget);
  });
}
