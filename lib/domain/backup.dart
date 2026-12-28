import 'dart:convert';

import 'day.dart';
import 'ledger.dart';
import 'money.dart';

const String backupAppId = 'com.hassaankhalid.likhlo';
const int backupFormatVersion = 1;
const int maxBackupBytes = 50 * 1024 * 1024;
const int maxCurrencyLength = 5;

const int _maxPeople = 100000;
const int _maxEntries = 1000000;
// Same limits as the forms, see data/database.dart.
const int _maxName = 80, _maxPhone = 30, _maxNote = 500;
// 2100-12-31 in milliseconds.
const int _maxTimestamp = 4133894400000;

class BackupEntry {
  const BackupEntry({
    required this.kind,
    required this.amountPaisa,
    required this.day,
    required this.dueDay,
    required this.note,
    required this.isSettlement,
    required this.createdAt,
  });

  final EntryKind kind;
  final int amountPaisa;
  final int day;
  final int? dueDay;
  final String? note;
  final bool isSettlement;
  final int createdAt;
}

class BackupPerson {
  const BackupPerson({
    required this.name,
    required this.phone,
    required this.note,
    required this.createdAt,
    required this.entries,
  });

  final String name;
  final String? phone;
  final String? note;
  final int createdAt;
  final List<BackupEntry> entries;

  int get balance =>
      entries.fold(0, (sum, e) => sum + signedPaisa(e.kind, e.amountPaisa));
}

class BackupData {
  const BackupData({
    required this.exportedAt,
    required this.currency,
    required this.people,
  });

  final int exportedAt;
  final String currency;
  final List<BackupPerson> people;

  int get entryCount => people.fold(0, (n, p) => n + p.entries.length);
  int get totalGet =>
      people.fold(0, (n, p) => p.balance > 0 ? n + p.balance : n);
  int get totalGive =>
      people.fold(0, (n, p) => p.balance < 0 ? n - p.balance : n);
}

enum BackupProblem { tooLarge, notJson, notLikhLo, newerVersion, damaged }

class BackupException implements Exception {
  const BackupException(this.problem, [this.where = '']);
  final BackupProblem problem;

  /// Path of the bad field, never its contents.
  final String where;

  @override
  String toString() => 'BackupException(${problem.name} $where)';
}

String encodeBackup(BackupData data) =>
    const JsonEncoder.withIndent('  ').convert({
      'app': backupAppId,
      'formatVersion': backupFormatVersion,
      'exportedAt': data.exportedAt,
      'currency': data.currency,
      'people': [
        for (final p in data.people)
          {
            'name': p.name,
            'phone': p.phone,
            'note': p.note,
            'createdAt': p.createdAt,
            'entries': [
              for (final e in p.entries)
                {
                  'type': e.kind.name,
                  'amountPaisa': e.amountPaisa,
                  'date': isoDay(e.day),
                  'dueDate': e.dueDay == null ? null : isoDay(e.dueDay!),
                  'note': e.note,
                  'settlement': e.isSettlement,
                  'createdAt': e.createdAt,
                },
            ],
          },
      ],
    });

/// Checks every field of a backup before anything touches the database.
/// Throws [BackupException] for anything that is not a valid backup.
BackupData decodeBackup(List<int> bytes) {
  if (bytes.length > maxBackupBytes) {
    throw const BackupException(BackupProblem.tooLarge);
  }
  final Object? root;
  try {
    root = jsonDecode(utf8.decode(bytes));
  } on FormatException {
    throw const BackupException(BackupProblem.notJson);
  }
  if (root is! Map<String, Object?> || root['app'] != backupAppId) {
    throw const BackupException(BackupProblem.notLikhLo);
  }
  final version = root['formatVersion'];
  if (version is! int || version < 1) {
    throw const BackupException(BackupProblem.damaged, 'formatVersion');
  }
  if (version > backupFormatVersion) {
    throw const BackupException(BackupProblem.newerVersion);
  }

  final people = _list(root, 'people', 'people', _maxPeople);
  var entryTotal = 0;
  return BackupData(
    exportedAt: _int(root, 'exportedAt', '', 0, _maxTimestamp),
    currency: _text(root, 'currency', '', maxCurrencyLength),
    people: [
      for (final (i, raw) in people.indexed)
        () {
          final at = 'people[$i]';
          final p = _map(raw, at);
          final entries = _list(p, 'entries', at, _maxEntries);
          entryTotal += entries.length;
          if (entryTotal > _maxEntries) {
            throw BackupException(BackupProblem.tooLarge, at);
          }
          return BackupPerson(
            name: _text(p, 'name', at, _maxName),
            phone: _optionalText(p, 'phone', at, _maxPhone),
            note: _optionalText(p, 'note', at, _maxNote),
            createdAt: _int(p, 'createdAt', at, 0, _maxTimestamp),
            entries: [
              for (final (j, e) in entries.indexed)
                _entry(_map(e, '$at.entries[$j]'), '$at.entries[$j]'),
            ],
          );
        }(),
    ],
  );
}

BackupEntry _entry(Map<String, Object?> e, String at) {
  final kind = EntryKind.values.asNameMap()[_text(e, 'type', at, 20)];
  if (kind == null) throw BackupException(BackupProblem.damaged, '$at.type');
  final settlement = e['settlement'];
  if (settlement is! bool) {
    throw BackupException(BackupProblem.damaged, '$at.settlement');
  }
  return BackupEntry(
    kind: kind,
    amountPaisa: _int(e, 'amountPaisa', at, 1, maxEntryPaisa),
    day: _day(e, 'date', at),
    dueDay: e['dueDate'] == null ? null : _day(e, 'dueDate', at),
    note: _optionalText(e, 'note', at, _maxNote),
    isSettlement: settlement,
    createdAt: _int(e, 'createdAt', at, 0, _maxTimestamp),
  );
}

Map<String, Object?> _map(Object? v, String at) => v is Map<String, Object?>
    ? v
    : throw BackupException(BackupProblem.damaged, at);

List<Object?> _list(Map<String, Object?> m, String key, String at, int max) {
  final v = m[key];
  if (v is! List<Object?>) {
    throw BackupException(BackupProblem.damaged, '$at.$key');
  }
  if (v.length > max) throw BackupException(BackupProblem.tooLarge, '$at.$key');
  return v;
}

int _int(Map<String, Object?> m, String key, String at, int min, int max) {
  final v = m[key];
  if (v is! int || v < min || v > max) {
    throw BackupException(BackupProblem.damaged, '$at.$key');
  }
  return v;
}

String _text(Map<String, Object?> m, String key, String at, int max) {
  final v = m[key];
  if (v is! String || v.trim().isEmpty || v.length > max) {
    throw BackupException(BackupProblem.damaged, '$at.$key');
  }
  return v;
}

String? _optionalText(Map<String, Object?> m, String key, String at, int max) =>
    m[key] == null ? null : _text(m, key, at, max);

int _day(Map<String, Object?> m, String key, String at) {
  final v = m[key];
  final day = v is String ? parseIsoDay(v) : null;
  if (day == null || day < minDay || day > maxDay) {
    throw BackupException(BackupProblem.damaged, '$at.$key');
  }
  return day;
}
