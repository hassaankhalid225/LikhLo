import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:likhlo/data/database.dart';
import 'package:likhlo/data/ledger_repository.dart';
import 'package:likhlo/data/settings_repository.dart';
import 'package:likhlo/domain/backup.dart';
import 'package:likhlo/domain/ledger.dart';

import '../support/harness.dart';

void main() {
  late AppDatabase db;
  late LedgerRepository repo;

  setUp(() {
    db = memoryDatabase();
    repo = LedgerRepository(db, now: () => testNow);
  });
  tearDown(() => db.close());

  Future<int> add(
    int person,
    EntryKind kind,
    int amount, {
    int daysAgo = 0,
    int? dueIn,
  }) => repo.addEntry(
    personId: person,
    kind: kind,
    amountPaisa: amount,
    day: today - daysAgo,
    dueDay: dueIn == null ? null : today + dueIn,
  );

  Future<PersonSummary> summary(int id) async =>
      (await repo.getPeople()).singleWhere((p) => p.person.id == id);

  test('SQL balance agrees with the domain sign convention', () async {
    final a = await repo.addPerson(name: 'A');
    final b = await repo.addPerson(name: 'B');
    final c = await repo.addPerson(name: 'C');
    await add(a, EntryKind.gave, 1000);
    await add(a, EntryKind.received, 300);
    await add(b, EntryKind.received, 700);
    for (final id in [a, b, c]) {
      final entries = await repo.watchEntries(id).first;
      expect((await summary(id)).balance, balanceOf(entries));
    }
    expect((await summary(a)).balance, 700);
    expect((await summary(b)).balance, -700);
    expect((await summary(c)).balance, 0);
    expect((await summary(c)).lastDay, isNull);
  });

  test('text is trimmed and blanks become null', () async {
    final id = await repo.addPerson(name: '  Sana ', phone: '  ', note: ' n ');
    final p = (await repo.watchPerson(id).first)!;
    expect((p.name, p.phone, p.note), ('Sana', null, 'n'));
    await repo.updatePerson(id, name: 'Sana K', phone: '0300');
    final q = (await repo.watchPerson(id).first)!;
    expect((q.name, q.phone, q.note), ('Sana K', '0300', null));
  });

  test('settle up both ways, and only once', () async {
    final a = await repo.addPerson(name: 'A');
    await add(a, EntryKind.gave, 12345);
    expect(await repo.settleUp(a), isNotNull);
    expect((await summary(a)).balance, 0);
    expect(await repo.settleUp(a), isNull);
    await add(a, EntryKind.received, 500);
    await repo.settleUp(a);
    final entries = await repo.watchEntries(a).first;
    expect(balanceOf(entries), 0);
    expect(entries.last.kind, EntryKind.gave);
    expect(entries.last.isSettlement, isTrue);
    expect(entries.last.day, today);
  });

  test('delete and undo restores the exact entry and order', () async {
    final a = await repo.addPerson(name: 'A');
    final first = await add(a, EntryKind.gave, 100);
    await add(a, EntryKind.gave, 200);
    final before = await repo.watchEntries(a).first;
    final entry = (await repo.getEntry(first))!;
    await repo.deleteEntry(first);
    expect(await repo.watchEntries(a).first, hasLength(1));
    await repo.restoreEntry(entry);
    await repo.restoreEntry(entry); // tapping twice is harmless
    expect(await repo.watchEntries(a).first, before);
  });

  test('update entry', () async {
    final a = await repo.addPerson(name: 'A');
    final id = await add(a, EntryKind.gave, 100, dueIn: 3);
    await repo.updateEntry(
      id,
      kind: EntryKind.received,
      amountPaisa: 250,
      day: today - 1,
      note: 'x',
    );
    final e = (await repo.getEntry(id))!;
    expect(
      (e.kind, e.amountPaisa, e.day, e.dueDay, e.note),
      (EntryKind.received, 250, today - 1, null, 'x'),
    );
  });

  test('deleting a person deletes their entries only', () async {
    final a = await repo.addPerson(name: 'A');
    final b = await repo.addPerson(name: 'B');
    await add(a, EntryKind.gave, 1);
    await add(b, EntryKind.gave, 2);
    await repo.deletePerson(a);
    expect((await db.select(db.entries).get()).single.personId, b);
  });

  test('database enforces foreign keys and positive amounts', () async {
    await expectLater(add(999, EntryKind.gave, 100), throwsException);
    final a = await repo.addPerson(name: 'A');
    await expectLater(add(a, EntryKind.gave, 0), throwsException);
    await expectLater(add(a, EntryKind.gave, -5), throwsException);
  });

  test('indexes exist', () async {
    final rows = await db
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'index'")
        .get();
    expect(
      rows.map((r) => r.read<String>('name')),
      containsAll(['entries_person_day', 'entries_due_day']),
    );
  });

  test('dues cover both directions, sorted by date', () async {
    final a = await repo.addPerson(name: 'A');
    final b = await repo.addPerson(name: 'B');
    final c = await repo.addPerson(name: 'C');
    await add(a, EntryKind.gave, 1000, daysAgo: 20, dueIn: 5);
    await add(a, EntryKind.received, 400);
    await add(b, EntryKind.received, 900, daysAgo: 9, dueIn: -2);
    await add(c, EntryKind.gave, 50);
    final dues = await repo.watchDues().first;
    expect(dues.map((d) => d.person.name), ['B', 'A']);
    expect(dues.map((d) => d.signedOutstanding), [-900, 600]);
  });

  group('backup', () {
    Future<void> seed() async {
      final a = await repo.addPerson(name: 'علی', phone: '0300 1234567');
      await add(a, EntryKind.gave, 150050, daysAgo: 3, dueIn: 4);
      await add(a, EntryKind.received, 50, daysAgo: 3);
      await repo.addPerson(name: 'Empty', note: 'no entries');
    }

    Future<Object?> contents() async {
      final json = jsonDecode(
        encodeBackup(await repo.snapshot(currency: 'Rs')),
      );
      return json;
    }

    test('export then restore gives identical data', () async {
      await seed();
      final before = await contents();
      final file = utf8.encode(
        encodeBackup(await repo.snapshot(currency: 'Rs')),
      );
      await repo.deleteEverything();
      expect(await repo.getPeople(), isEmpty);
      await repo.replaceAll(decodeBackup(file));
      expect(await contents(), before);
    });

    test('restore replaces what was there', () async {
      await seed();
      await repo.replaceAll(
        const BackupData(exportedAt: 0, currency: 'Rs', people: []),
      );
      expect(await repo.getPeople(), isEmpty);
      expect(await db.select(db.entries).get(), isEmpty);
    });

    test('a failure in the middle leaves the old data untouched', () async {
      await seed();
      final before = await contents();
      BackupEntry entry(int amount) => BackupEntry(
        kind: EntryKind.gave,
        amountPaisa: amount,
        day: 1,
        dueDay: null,
        note: null,
        isSettlement: false,
        createdAt: 1,
      );
      final bad = BackupData(
        exportedAt: 0,
        currency: 'Rs',
        people: [
          BackupPerson(
            name: 'New',
            phone: null,
            note: null,
            createdAt: 1,
            // The second entry breaks a database rule half way through.
            entries: [entry(100), entry(0)],
          ),
        ],
      );
      await expectLater(repo.replaceAll(bad), throwsException);
      expect(await contents(), before);
      await expectLater(
        repo.replaceAll(
          const BackupData(exportedAt: 0, currency: 'Rs', people: []),
          alsoInTransaction: () => throw Exception('settings failed'),
        ),
        throwsException,
      );
      expect(await contents(), before);
    });
  });

  test('settings round-trip and wipe', () async {
    final settings = SettingsRepository(db);
    expect((await settings.load()).onboarded, isFalse);
    expect((await settings.load()).currency, 'Rs');
    await settings.save(
      const AppSettings(
        onboarded: true,
        theme: AppThemeMode.dark,
        currency: '₨',
      ),
    );
    final s = await settings.load();
    expect((s.onboarded, s.theme, s.currency), (true, AppThemeMode.dark, '₨'));
    await repo.deleteEverything();
    expect((await settings.load()).onboarded, isFalse);
  });

  group('migrations', () {
    test('steps run in order', () async {
      final ran = <int>[];
      await runMigrations(Migrator(db), 1, 3, {
        1: (_) async => ran.add(1),
        2: (_) async => ran.add(2),
      });
      expect(ran, [1, 2]);
    });
    test('missing step and downgrade are refused', () async {
      await expectLater(
        runMigrations(Migrator(db), 1, 2, {}),
        throwsStateError,
      );
      await expectLater(
        runMigrations(Migrator(db), 3, 2, {}),
        throwsStateError,
      );
    });
    test('every version up to the current one has a step', () {
      for (var v = 1; v < db.schemaVersion; v++) {
        expect(migrationSteps, contains(v));
      }
    });
  });
}
