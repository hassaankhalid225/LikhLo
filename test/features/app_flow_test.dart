import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:likhlo/data/settings_repository.dart';
import 'package:likhlo/domain/backup.dart';
import 'package:likhlo/domain/ledger.dart';
import 'package:likhlo/features/security/pin_screens.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';

Finder key(String k) => find.byKey(ValueKey(k));

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.pumpAndSettle();
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

/// Lets real isolates (compute) finish while the app keeps pumping.
Future<void> waitFor(WidgetTester tester, bool Function() done) async {
  for (var i = 0; i < 100 && !done(); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(done(), isTrue, reason: 'timed out');
  await tester.pumpAndSettle();
}

Future<void> enterPin(WidgetTester tester, String pin) async {
  for (final d in pin.split('')) {
    await tester.tap(key('pin-$d'));
    await tester.pump();
  }
  await tester.ensureVisible(key('pin-submit'));
  await tester.tap(key('pin-submit'));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('onboarding leads to the empty home screen', (tester) async {
    final app = TestApp(settings: const AppSettings());
    await app.pump(tester);
    expect(find.text('Welcome'), findsOneWidget);
    await tapText(tester, 'Next');
    await tapText(tester, 'Next');
    await tapText(tester, 'Get started');
    expect(find.text('No one here yet'), findsOneWidget);
    expect((await SettingsRepository(app.db).load()).onboarded, isTrue);
    await app.close(tester);
  });

  testWidgets('add person, add entries, settle up, undo', (tester) async {
    final app = TestApp();
    await app.pump(tester);
    await tapText(tester, 'Add person');
    await tapText(tester, 'Save');
    expect(find.text('Please enter a name'), findsOneWidget);
    await tester.enterText(key('person-name'), 'Ahmed');
    await tapText(tester, 'Save');
    expect(find.text('No entries yet'), findsOneWidget);

    await tapText(tester, 'I gave');
    await tester.enterText(key('entry-amount'), '12,50');
    await tapText(tester, 'Save');
    expect(find.textContaining('Enter a number'), findsOneWidget);
    await tester.enterText(key('entry-amount'), '1,500.50');
    await tapText(tester, 'Save');
    expect(find.textContaining('1,500.50'), findsWidgets);

    await tapText(tester, 'I received');
    await tester.enterText(key('entry-amount'), '500');
    await tester.enterText(key('entry-note'), 'cash');
    await tapText(tester, 'Save');
    expect(find.text('\u2066Rs\u00A01,000.50\u2069'), findsOneWidget);
    expect(find.text('cash'), findsOneWidget);

    await tapText(tester, 'Settle up');
    expect(find.text('Settle up with Ahmed?'), findsOneWidget);
    await tapText(tester, 'Settle up');
    expect(find.text('Settled'), findsOneWidget);
    expect(find.text('Balance is now settled'), findsOneWidget);
    await tapText(tester, 'Undo');
    expect((await app.ledger.getPeople()).single.balance, 100050);
    await app.close(tester);
  });

  testWidgets('delete entry with undo; delete person after confirming', (
    tester,
  ) async {
    final app = TestApp();
    final id = await app.ledger.addPerson(name: 'Zara');
    await app.ledger.addEntry(
      personId: id,
      kind: EntryKind.received,
      amountPaisa: 70000,
      day: today,
      note: 'rent',
    );
    await app.pump(tester);
    await tapText(tester, 'Zara');
    await tapText(tester, 'rent');
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('No entries yet'), findsOneWidget);
    await tapText(tester, 'Undo');
    expect(find.text('rent'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete person'));
    await tester.pumpAndSettle();
    expect(find.textContaining('1 entry will be deleted'), findsOneWidget);
    await tapText(tester, 'Cancel');
    expect(await app.ledger.getPeople(), hasLength(1));
    await tester.tap(find.byTooltip('Delete person'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Delete');
    expect(await app.ledger.getPeople(), isEmpty);
    expect(find.text('No one here yet'), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('edit entry and person; leaving a changed form asks first', (
    tester,
  ) async {
    final app = TestApp();
    final id = await app.ledger.addPerson(name: 'Zara');
    await app.ledger.addEntry(
      personId: id,
      kind: EntryKind.gave,
      amountPaisa: 70000,
      day: today,
      note: 'rent',
    );
    await app.pump(tester);
    await tapText(tester, 'Zara');
    await tapText(tester, 'rent');
    expect(find.text('700'), findsOneWidget);
    await tester.enterText(key('entry-amount'), '900');
    await tester.pump();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    await tapText(tester, 'Keep editing');
    await tapText(tester, 'Save');
    expect((await app.ledger.getPeople()).single.balance, 90000);

    await tester.tap(find.byTooltip('Edit person'));
    await tester.pumpAndSettle();
    await tester.enterText(key('person-name'), 'Zara Khan');
    await tapText(tester, 'Save');
    expect(find.text('Zara Khan'), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('home: totals, search, filter and due banner', (tester) async {
    final app = TestApp();
    final a = await app.ledger.addPerson(name: 'Ali');
    final b = await app.ledger.addPerson(name: 'Bano');
    await app.ledger.addPerson(name: 'Chand');
    await app.ledger.addEntry(
      personId: a,
      kind: EntryKind.gave,
      amountPaisa: 200000,
      day: today - 10,
      dueDay: today - 3,
    );
    await app.ledger.addEntry(
      personId: b,
      kind: EntryKind.received,
      amountPaisa: 50000,
      day: today,
      dueDay: today + 2,
    );
    await app.pump(tester);
    expect(find.text('\u2066Rs\u00A01,500\u2069'), findsOneWidget); // net
    expect(find.text('Overdue'), findsOneWidget);
    expect(find.text('Upcoming'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'ban');
    await tester.pumpAndSettle();
    expect(find.text('Bano'), findsOneWidget);
    expect(find.text('Ali'), findsNothing);
    await tapText(tester, 'Will get');
    expect(find.text('No one matches your search or filter.'), findsOneWidget);
    await tapText(tester, 'Show all');
    expect(find.text('Chand'), findsOneWidget);

    await tester.ensureVisible(find.text('Overdue'));
    await tapText(tester, 'Overdue');
    expect(find.text('3 days overdue'), findsOneWidget);
    expect(find.text('Next 7 days'), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('reminder is only shared after pressing Share', (tester) async {
    final app = TestApp();
    final id = await app.ledger.addPerson(name: 'Ali');
    await app.ledger.addEntry(
      personId: id,
      kind: EntryKind.gave,
      amountPaisa: 200000,
      day: today,
    );
    await app.pump(tester);
    await tapText(tester, 'Ali');
    await tapText(tester, 'Reminder');
    expect(app.files.sharedTexts, isEmpty);
    await tapText(tester, 'Share');
    expect(app.files.sharedTexts.single, contains('Ali'));
    expect(app.files.sharedTexts.single, contains('2,000'));
    expect(app.files.sharedTexts.single, contains('friendly reminder'));
    await app.close(tester);
  });

  testWidgets('statement screen creates and shares a PDF', (tester) async {
    final app = TestApp();
    final id = await app.ledger.addPerson(name: 'Ali');
    await app.ledger.addEntry(
      personId: id,
      kind: EntryKind.gave,
      amountPaisa: 200000,
      day: today - 40,
    );
    await app.pump(tester);
    await tapText(tester, 'Ali');
    await tapText(tester, 'PDF statement');
    expect(find.text('1 entry in this period'), findsOneWidget);
    await tapText(tester, 'This month');
    expect(find.text('No entries in this period'), findsOneWidget);
    await tapText(tester, 'All time');
    await tester.ensureVisible(find.text('Create and share PDF'));
    await tester.tap(find.text('Create and share PDF'));
    await waitFor(tester, () => app.files.sharedPdfs.isNotEmpty);
    expect(latin1.decode(app.files.sharedPdfs.single), startsWith('%PDF'));
    await app.close(tester);
  });

  testWidgets('backup and restore through the screens', (tester) async {
    final app = TestApp();
    final id = await app.ledger.addPerson(name: 'Ali');
    await app.ledger.addEntry(
      personId: id,
      kind: EntryKind.gave,
      amountPaisa: 200000,
      day: today,
    );
    await app.pump(tester);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Backup and restore');
    expect(find.textContaining('not encrypted'), findsOneWidget);
    await tester.tap(find.text('Save backup file'));
    await waitFor(tester, () => app.files.saved != null);
    expect(app.files.savedName, 'LikhLo_backup_2026-06-15.json');
    expect(decodeBackup(app.files.saved!).entryCount, 1);

    // A file that is not a backup changes nothing.
    app.files.toPick = utf8.encode('{"app":"x"}');
    await tester.ensureVisible(find.text('Choose backup file'));
    await tester.tap(find.text('Choose backup file'));
    await waitFor(
      tester,
      () =>
          find.text('This is not a LikhLo backup file.').evaluate().isNotEmpty,
    );

    await app.ledger.addPerson(name: 'Extra');
    app.files.toPick = app.files.saved;
    await tester.tap(find.text('Choose backup file'));
    await waitFor(
      tester,
      () => find.text('Restore this backup?').evaluate().isNotEmpty,
    );
    expect(find.textContaining('2 people, 1 entries'), findsOneWidget);
    await tapText(tester, 'Cancel');
    expect(await app.ledger.getPeople(), hasLength(2));

    await tester.tap(find.text('Choose backup file'));
    await waitFor(
      tester,
      () => find.text('Replace my data').evaluate().isNotEmpty,
    );
    await tapText(tester, 'Replace my data');
    expect(find.text('Backup restored'), findsOneWidget);
    expect((await app.ledger.getPeople()).single.person.name, 'Ali');
    await app.close(tester);
  });

  testWidgets('PIN: turn on, lock in background, unlock, turn off', (
    tester,
  ) async {
    final app = TestApp();
    await app.pump(tester);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tapText(tester, 'PIN lock');
    expect(find.text('A forgotten PIN cannot be recovered'), findsOneWidget);
    await tapText(tester, 'I understand, continue');
    await enterPin(tester, '2468');
    await enterPin(tester, '1357');
    expect(find.textContaining('did not match'), findsOneWidget);
    await enterPin(tester, '2468');
    await enterPin(tester, '2468');
    expect(find.text('Change PIN'), findsOneWidget);

    void background() {
      for (final s in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(s);
      }
    }

    background();
    await tester.pumpAndSettle();
    expect(find.byType(LockScreen), findsOneWidget);
    // Back must not change the hidden screens; it leaves the app.
    final calls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (c) async {
        calls.add(c.method);
        return null;
      },
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(calls, contains('SystemNavigator.pop'));
    await enterPin(tester, '9999');
    expect(find.text('Wrong PIN. Try again.'), findsOneWidget);
    await enterPin(tester, '2468');
    expect(find.byType(LockScreen), findsNothing);
    expect(find.text('Change PIN'), findsOneWidget);

    await tapText(tester, 'Turn off PIN');
    await enterPin(tester, '2468');
    expect(find.text('I understand, continue'), findsOneWidget);
    expect(await app.pins.isEnabled(), isFalse);
    expect(app.secureWindow, [true, false]);
    background();
    await tester.pumpAndSettle();
    expect(find.byType(LockScreen), findsNothing);
    await app.close(tester);
  });

  testWidgets('starts locked; waits after five wrong PINs', (tester) async {
    final app = TestApp(pinEnabled: true);
    await app.pins.setPin('2468');
    await app.pump(tester);
    expect(find.byType(LockScreen), findsOneWidget);
    for (var i = 0; i < 5; i++) {
      await enterPin(tester, '0000');
    }
    expect(find.textContaining('Try again in 30 seconds'), findsOneWidget);
    expect(tester.widget<FilledButton>(key('pin-1')).onPressed, isNull);
    app.now = app.now.add(const Duration(seconds: 31));
    await tester.pump(const Duration(seconds: 1));
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await enterPin(tester, '2468');
    expect(find.byType(LockScreen), findsNothing);
    await app.close(tester);
  });

  testWidgets('stays locked when secure storage cannot be read', (
    tester,
  ) async {
    final app = TestApp(pinEnabled: true);
    app.secrets.broken = true;
    await app.pump(tester);
    await enterPin(tester, '2468');
    expect(find.byType(LockScreen), findsOneWidget);
    expect(find.textContaining('could not be checked'), findsOneWidget);
    await app.close(tester);
  });

  testWidgets('settings: theme, currency, delete all', (tester) async {
    final app = TestApp();
    await app.ledger.addPerson(name: 'Ali');
    await app.pump(tester);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Currency symbol');
    await tester.enterText(find.byType(TextFormField), 'PKR');
    await tapText(tester, 'Save');
    expect(find.text('PKR'), findsOneWidget);
    await tapText(tester, 'Theme');
    await tapText(tester, 'Dark');
    expect(
      Theme.of(tester.element(find.text('Theme'))).brightness,
      Brightness.dark,
    );
    await tapText(tester, 'Delete all data');
    FilledButton confirm() =>
        tester.widget(find.widgetWithText(FilledButton, 'Delete everything'));
    expect(confirm().onPressed, isNull);
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await tapText(tester, 'Delete everything');
    expect(await app.ledger.getPeople(), isEmpty);
    expect((await SettingsRepository(app.db).load()).onboarded, isFalse);
    expect(find.text('Welcome'), findsOneWidget);
    await app.close(tester);
  });
}
