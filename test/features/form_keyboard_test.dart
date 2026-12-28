import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';

Finder key(String k) => find.byKey(ValueKey(k));

void main() {
  setUpAll(loadAppFonts);

  Future<void> openEntryForm(WidgetTester tester, TestApp app) async {
    await app.pump(tester);
    await tester.tap(find.text('Add person'));
    await tester.pumpAndSettle();
    await tester.enterText(key('person-name'), 'Ahmed');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('I gave'));
    await tester.pumpAndSettle();
  }

  void openKeyboard(WidgetTester tester, double height) {
    tester.view.viewInsets = FakeViewPadding(
      bottom: height * tester.view.devicePixelRatio,
    );
    addTearDown(tester.view.resetViewInsets);
  }

  testWidgets('Save can be tapped while the keyboard is open', (tester) async {
    final app = TestApp();
    await openEntryForm(tester, app);
    openKeyboard(tester, 300);
    await tester.pumpAndSettle();
    await tester.enterText(key('entry-amount'), '500');
    await tester.pumpAndSettle();
    expect(find.text('Save').hitTestable(), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('History'), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('an amount scrolled out of view is still checked and shown', (
    tester,
  ) async {
    final app = TestApp();
    await openEntryForm(tester, app);
    openKeyboard(tester, 420);
    await tester.pumpAndSettle();
    // Move the focus to the note, so nothing keeps the amount field alive.
    await tester.ensureVisible(key('entry-note'));
    await tester.pumpAndSettle();
    await tester.tap(key('entry-note'));
    await tester.enterText(key('entry-note'), 'Lunch');
    await tester.pumpAndSettle();
    await tester.dragFrom(const Offset(180, 200), const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save').hitTestable());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Please enter an amount').hitTestable(), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('the saved message does not cover the next Save', (tester) async {
    final app = TestApp();
    await openEntryForm(tester, app);
    for (final amount in ['500', '700']) {
      await tester.enterText(key('entry-amount'), amount);
      await tester.pumpAndSettle();
      expect(find.text('Save').hitTestable(), findsOneWidget);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Entry saved'), findsOneWidget);
      await tester.tap(find.text('I gave').last);
      await tester.pumpAndSettle();
    }
    expect((await app.ledger.getPeople()).single.balance, 120000);
    await app.close(tester);
  });

  testWidgets('typed text survives rotating to landscape and back', (
    tester,
  ) async {
    final app = TestApp();
    await openEntryForm(tester, app);
    await tester.enterText(key('entry-amount'), '500');
    tester.view.physicalSize = const Size(844, 390) * 2;
    openKeyboard(tester, 200);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('500'), findsOneWidget);
    await tester.ensureVisible(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Save').hitTestable(), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect((await app.ledger.getPeople()).single.balance, 50000);
    await app.close(tester);
  });
}
