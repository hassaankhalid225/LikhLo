import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:likhlo/domain/backup.dart';
import 'package:likhlo/domain/ledger.dart';

Map<String, Object?> valid() => {
  'app': backupAppId,
  'formatVersion': 1,
  'exportedAt': 1750000000000,
  'currency': 'Rs',
  'people': [
    {
      'name': 'علی',
      'phone': null,
      'note': 'dost',
      'createdAt': 1750000000000,
      'entries': [
        {
          'type': 'gave',
          'amountPaisa': 150050,
          'date': '2026-06-01',
          'dueDate': '2026-07-01',
          'note': null,
          'settlement': false,
          'createdAt': 1750000000000,
        },
      ],
    },
  ],
};

void main() {
  BackupData decode(Object? json) =>
      decodeBackup(utf8.encode(jsonEncode(json)));
  Matcher fails(BackupProblem p) =>
      throwsA(isA<BackupException>().having((e) => e.problem, 'problem', p));

  test('valid file decodes and re-encodes to the same data', () {
    final d = decode(valid());
    expect(d.people.single.name, 'علی');
    expect(d.people.single.entries.single.kind, EntryKind.gave);
    expect(d.entryCount, 1);
    expect(d.totalGet, 150050);
    expect(d.totalGive, 0);
    expect(jsonDecode(encodeBackup(d)), valid());
  });

  test('rejects things that are not a backup', () {
    expect(
      () => decodeBackup(utf8.encode('hello')),
      fails(BackupProblem.notJson),
    );
    expect(
      () => decodeBackup([0xFF, 0xFE, 0x00]),
      fails(BackupProblem.notJson),
    );
    expect(() => decodeBackup([]), fails(BackupProblem.notJson));
    expect(() => decode([1, 2]), fails(BackupProblem.notLikhLo));
    expect(() => decode({'app': 'other'}), fails(BackupProblem.notLikhLo));
    expect(
      () => decode(valid()..['formatVersion'] = 2),
      fails(BackupProblem.newerVersion),
    );
  });

  test('rejects a truncated file', () {
    final bytes = utf8.encode(jsonEncode(valid()));
    expect(
      () => decodeBackup(bytes.sublist(0, bytes.length - 20)),
      fails(BackupProblem.notJson),
    );
  });

  group('rejects damaged fields', () {
    void entry(String name, String key, Object? value) => test(name, () {
      final v = valid();
      final p = (v['people']! as List).first as Map<String, Object?>;
      ((p['entries']! as List).first as Map<String, Object?>)[key] = value;
      expect(() => decode(v), fails(BackupProblem.damaged));
    });
    entry('negative amount', 'amountPaisa', -5);
    entry('zero amount', 'amountPaisa', 0);
    entry('fractional amount', 'amountPaisa', 10.5);
    entry('text amount', 'amountPaisa', '100');
    entry('huge amount', 'amountPaisa', 1 << 60);
    entry('unknown type', 'type', 'stole');
    entry('impossible date', 'date', '2026-02-31');
    entry('missing date', 'date', null);
    entry('bad due date', 'dueDate', 'soon');
    entry('bad settlement flag', 'settlement', 'yes');
    entry('overlong note', 'note', 'x' * 501);

    test('blank name', () {
      final v = valid();
      ((v['people']! as List).first as Map<String, Object?>)['name'] = '  ';
      expect(() => decode(v), fails(BackupProblem.damaged));
    });
    test('people is not a list', () {
      expect(
        () => decode(valid()..['people'] = 'x'),
        fails(BackupProblem.damaged),
      );
    });
  });
}
