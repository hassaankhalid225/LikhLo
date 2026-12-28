import 'package:drift/drift.dart';

import '../domain/backup.dart';
import '../domain/day.dart';
import '../domain/ledger.dart';
import 'database.dart';

class PersonSummary {
  const PersonSummary({
    required this.person,
    required this.balance,
    required this.entryCount,
    required this.lastDay,
  });

  final Person person;
  final int balance;
  final int entryCount;

  /// Day of the latest entry, or null without entries.
  final int? lastDay;
}

class DueItem {
  const DueItem(this.person, this.due);
  final Person person;
  final OutstandingDue<Entry> due;

  int get dueDay => due.line.dueDay!;

  /// Signed like a balance: positive means "you will get".
  int get signedOutstanding => signedPaisa(due.line.kind, due.outstandingPaisa);
}

/// Everything the app reads from or writes to the ledger tables.
class LedgerRepository {
  LedgerRepository(this._db, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;

  int get _timestamp => _now().toUtc().millisecondsSinceEpoch;

  // SQL mirror of signedPaisa(); a test asserts that both always agree.
  Expression<int> get _signedSum => _db.entries.kind
      .equalsValue(EntryKind.gave)
      .caseMatch(
        when: {const Constant(true): _db.entries.amountPaisa},
        orElse: -_db.entries.amountPaisa,
      )
      .sum();

  // ---- People -------------------------------------------------------------

  Stream<List<PersonSummary>> watchPeople() => _people().watch();

  Future<List<PersonSummary>> getPeople() => _people().get();

  Selectable<PersonSummary> _people() {
    final sum = _signedSum;
    final count = _db.entries.id.count();
    final last = _db.entries.day.max();
    final query =
        _db.select(_db.people).join([
            leftOuterJoin(
              _db.entries,
              _db.entries.personId.equalsExp(_db.people.id),
              useColumns: false,
            ),
          ])
          ..addColumns([sum, count, last])
          ..groupBy([_db.people.id]);
    return query.map(
      (r) => PersonSummary(
        person: r.readTable(_db.people),
        balance: r.read(sum) ?? 0,
        entryCount: r.read(count) ?? 0,
        lastDay: r.read(last),
      ),
    );
  }

  Stream<Person?> watchPerson(int id) => (_db.select(
    _db.people,
  )..where((p) => p.id.equals(id))).watchSingleOrNull();

  Future<int> addPerson({required String name, String? phone, String? note}) =>
      _db
          .into(_db.people)
          .insert(
            PeopleCompanion.insert(
              name: name.trim(),
              phone: Value(_clean(phone)),
              note: Value(_clean(note)),
              createdAt: _timestamp,
            ),
          );

  Future<void> updatePerson(
    int id, {
    required String name,
    String? phone,
    String? note,
  }) => (_db.update(_db.people)..where((p) => p.id.equals(id))).write(
    PeopleCompanion(
      name: Value(name.trim()),
      phone: Value(_clean(phone)),
      note: Value(_clean(note)),
    ),
  );

  /// Also deletes the person's entries (foreign key cascade).
  Future<void> deletePerson(int id) =>
      (_db.delete(_db.people)..where((p) => p.id.equals(id))).go();

  // ---- Entries ------------------------------------------------------------

  /// Oldest first.
  Stream<List<Entry>> watchEntries(int personId) =>
      (_db.select(_db.entries)
            ..where((e) => e.personId.equals(personId))
            ..orderBy([
              (e) => OrderingTerm(expression: e.day),
              (e) => OrderingTerm(expression: e.id),
            ]))
          .watch();

  Future<Entry?> getEntry(int id) => (_db.select(
    _db.entries,
  )..where((e) => e.id.equals(id))).getSingleOrNull();

  Future<int> addEntry({
    required int personId,
    required EntryKind kind,
    required int amountPaisa,
    required int day,
    int? dueDay,
    String? note,
    bool isSettlement = false,
  }) => _db
      .into(_db.entries)
      .insert(
        EntriesCompanion.insert(
          personId: personId,
          kind: kind,
          amountPaisa: amountPaisa,
          day: day,
          dueDay: Value(dueDay),
          note: Value(_clean(note)),
          isSettlement: Value(isSettlement),
          createdAt: _timestamp,
        ),
      );

  Future<void> updateEntry(
    int id, {
    required EntryKind kind,
    required int amountPaisa,
    required int day,
    int? dueDay,
    String? note,
  }) => (_db.update(_db.entries)..where((e) => e.id.equals(id))).write(
    EntriesCompanion(
      kind: Value(kind),
      amountPaisa: Value(amountPaisa),
      day: Value(day),
      dueDay: Value(dueDay),
      note: Value(_clean(note)),
    ),
  );

  Future<void> deleteEntry(int id) =>
      (_db.delete(_db.entries)..where((e) => e.id.equals(id))).go();

  /// Puts back a deleted entry exactly as it was, including its position.
  Future<void> restoreEntry(Entry entry) =>
      _db.into(_db.entries).insert(entry, mode: InsertMode.insertOrIgnore);

  /// Adds the balancing entry for today and returns its id, or null when the
  /// person is already settled. Balance and insert share one transaction.
  Future<int?> settleUp(int personId) => _db.transaction(() async {
    final entries = await (_db.select(
      _db.entries,
    )..where((e) => e.personId.equals(personId))).get();
    final settlement = settlementFor(balanceOf(entries));
    if (settlement == null) return null;
    return addEntry(
      personId: personId,
      kind: settlement.kind,
      amountPaisa: settlement.amountPaisa,
      day: epochDay(_now()),
      isSettlement: true,
    );
  });

  // ---- Due dates ----------------------------------------------------------

  /// Unpaid due amounts of everyone, earliest due date first.
  Stream<List<DueItem>> watchDues() {
    final withDue = _db.selectOnly(_db.entries, distinct: true)
      ..addColumns([_db.entries.personId])
      ..where(_db.entries.dueDay.isNotNull());
    final query = _db.select(_db.entries).join([
      innerJoin(_db.people, _db.people.id.equalsExp(_db.entries.personId)),
    ])..where(_db.entries.personId.isInQuery(withDue));
    return query.watch().map((rows) {
      final people = <int, Person>{};
      final entries = <int, List<Entry>>{};
      for (final r in rows) {
        final person = r.readTable(_db.people);
        people[person.id] = person;
        (entries[person.id] ??= []).add(r.readTable(_db.entries));
      }
      return [
        for (final MapEntry(:key, :value) in entries.entries)
          for (final due in outstandingDues(value)) DueItem(people[key]!, due),
      ]..sort((a, b) {
        final byDay = a.dueDay.compareTo(b.dueDay);
        return byDay != 0 ? byDay : a.due.line.id.compareTo(b.due.line.id);
      });
    });
  }

  // ---- Backup -------------------------------------------------------------

  Future<BackupData> snapshot({required String currency}) =>
      _db.transaction(() async {
        final people = await (_db.select(
          _db.people,
        )..orderBy([(p) => OrderingTerm(expression: p.id)])).get();
        final entries = await (_db.select(
          _db.entries,
        )..orderBy([(e) => OrderingTerm(expression: e.id)])).get();
        final byPerson = <int, List<BackupEntry>>{};
        for (final e in entries) {
          (byPerson[e.personId] ??= []).add(
            BackupEntry(
              kind: e.kind,
              amountPaisa: e.amountPaisa,
              day: e.day,
              dueDay: e.dueDay,
              note: e.note,
              isSettlement: e.isSettlement,
              createdAt: e.createdAt,
            ),
          );
        }
        return BackupData(
          exportedAt: _timestamp,
          currency: currency,
          people: [
            for (final p in people)
              BackupPerson(
                name: p.name,
                phone: p.phone,
                note: p.note,
                createdAt: p.createdAt,
                entries: byPerson[p.id] ?? const [],
              ),
          ],
        );
      });

  /// Replaces the whole ledger in one transaction. If anything fails, the
  /// transaction rolls back and the existing data stays exactly as it was.
  Future<void> replaceAll(
    BackupData data, {
    Future<void> Function()? alsoInTransaction,
  }) => _db.transaction(() async {
    await _db.delete(_db.entries).go();
    await _db.delete(_db.people).go();
    for (final p in data.people) {
      final id = await _db
          .into(_db.people)
          .insert(
            PeopleCompanion.insert(
              name: p.name,
              phone: Value(p.phone),
              note: Value(p.note),
              createdAt: p.createdAt,
            ),
          );
      await _db.batch(
        (b) => b.insertAll(_db.entries, [
          for (final e in p.entries)
            EntriesCompanion.insert(
              personId: id,
              kind: e.kind,
              amountPaisa: e.amountPaisa,
              day: e.day,
              dueDay: Value(e.dueDay),
              note: Value(e.note),
              isSettlement: Value(e.isSettlement),
              createdAt: e.createdAt,
            ),
        ]),
      );
    }
    await alsoInTransaction?.call();
  });

  /// Deletes every row of every table, including settings.
  Future<void> deleteEverything() async {
    await _db.transaction(() async {
      await _db.delete(_db.entries).go();
      await _db.delete(_db.people).go();
      await _db.delete(_db.settingRows).go();
    });
    // Rewrites the file so deleted records do not linger in free pages.
    await _db.customStatement('VACUUM');
  }

  static String? _clean(String? s) {
    final t = s?.trim();
    return t == null || t.isEmpty ? null : t;
  }
}
