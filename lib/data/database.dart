import 'package:drift/drift.dart';

import '../domain/ledger.dart';

part 'database.g.dart';

const int maxNameLength = 80;
const int maxPhoneLength = 30;
const int maxNoteLength = 500;

@DataClassName('Person')
class People extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: maxNameLength)();
  TextColumn get phone => text().nullable()();
  TextColumn get note => text().nullable()();

  /// Milliseconds since epoch, UTC.
  IntColumn get createdAt => integer()();
}

@DataClassName('Entry', implementing: [LedgerLine])
@TableIndex(name: 'entries_person_day', columns: {#personId, #day, #id})
@TableIndex(name: 'entries_due_day', columns: {#dueDay})
class Entries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get personId =>
      integer().references(People, #id, onDelete: KeyAction.cascade)();
  TextColumn get kind => textEnum<EntryKind>()();
  IntColumn get amountPaisa =>
      integer().check(const CustomExpression('amount_paisa > 0'))();

  /// Days since epoch, see domain/day.dart.
  IntColumn get day => integer()();
  IntColumn get dueDay => integer().nullable()();
  TextColumn get note => text().nullable()();
  BoolColumn get isSettlement => boolean().withDefault(const Constant(false))();
  IntColumn get createdAt => integer()();
}

/// Non-sensitive preferences. The PIN is never stored here.
@DataClassName('SettingRow')
class SettingRows extends Table {
  @override
  String get tableName => 'settings';

  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

typedef MigrationStep = Future<void> Function(Migrator m);

/// Steps keyed by the version they start from: `{1: (m) => ...}` upgrades
/// version 1 to 2. Add one step for each increase of [AppDatabase.schemaVersion]
/// and export the new schema (see README, "Changing the database").
final Map<int, MigrationStep> migrationSteps = {};

Future<void> runMigrations(
  Migrator m,
  int from,
  int to,
  Map<int, MigrationStep> steps,
) async {
  if (from > to) {
    throw StateError('Database version $from is newer than this app ($to)');
  }
  for (var v = from; v < to; v++) {
    final step = steps[v];
    if (step == null) throw StateError('No migration from version $v');
    await step(m);
  }
}

@DriftDatabase(tables: [People, Entries, SettingRows])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    // One transaction: a failed upgrade leaves the old data untouched.
    onUpgrade: (m, from, to) =>
        transaction(() => runMigrations(m, from, to, migrationSteps)),
    beforeOpen: (details) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
