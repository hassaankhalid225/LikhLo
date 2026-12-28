import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:likhlo/data/database.dart';
import 'package:likhlo/domain/day.dart';
import 'package:likhlo/domain/ledger.dart';
import 'package:likhlo/features/statement/statement_data.dart';
import 'package:likhlo/features/statement/statement_renderer.dart';
import 'package:likhlo/features/statement/statement_screen.dart';
import 'package:likhlo/l10n/app_localizations.dart';

import '../support/harness.dart';

Entry e(
  int id,
  EntryKind kind,
  int amount,
  int day, {
  String? note,
  int? due,
}) => Entry(
  id: id,
  personId: 1,
  kind: kind,
  amountPaisa: amount,
  day: day,
  dueDay: due,
  note: note,
  isSettlement: false,
  createdAt: 0,
);

void main() {
  test('opening, totals and closing balance for a period', () {
    final s = StatementData<Entry>.build(
      [
        e(1, EntryKind.gave, 1000, 1),
        e(2, EntryKind.received, 300, 5),
        e(3, EntryKind.gave, 50, 9),
        e(4, EntryKind.gave, 7, 10),
      ],
      fromDay: 5,
      toDay: 9,
    );
    expect(s.opening, 1000);
    expect(s.rows.map((r) => r.balanceAfter), [700, 750]);
    expect((s.totalGave, s.totalReceived, s.closing), (50, 300, 750));
    expect(s.opening + s.totalGave - s.totalReceived, s.closing);
  });

  test('empty period keeps the opening balance', () {
    final s = StatementData<Entry>.build(
      [e(1, EntryKind.received, 100, 1)],
      fromDay: 5,
      toDay: 6,
    );
    expect((s.opening, s.closing, s.rows.length), (-100, -100, 0));
  });

  test('preset periods', () {
    final d = epochDay(DateTime(2026, 3, 10));
    expect(periodRange(StatementPeriod.thisMonth, d, null), (
      epochDay(DateTime(2026, 3)),
      d,
    ));
    expect(periodRange(StatementPeriod.lastMonth, d, null), (
      epochDay(DateTime(2026, 2)),
      epochDay(DateTime(2026, 2, 28)),
    ));
    final jan = epochDay(DateTime(2026, 1, 31));
    expect(
      periodRange(StatementPeriod.lastMonth, jan, null).$1,
      epochDay(DateTime(2025, 12)),
    );
    expect(periodRange(StatementPeriod.all, d, 5), (5, d));
  });

  {
    const locale = 'en';
    testWidgets('PDF renders, with Urdu names and notes', (tester) async {
      await tester.runAsync(() async {
        await loadAppFonts();
        await initializeDateFormatting(locale);
        final entries = [
          e(
            1,
            EntryKind.gave,
            1500000,
            today - 40,
            note: 'گھر کے کرایے کے لیے ادھار',
            due: today + 5,
          ),
          e(
            2,
            EntryKind.received,
            400050,
            today - 30,
            note: 'Bank transfer (HBL) سے واپس کیے',
          ),
          for (var i = 3; i < 60; i++)
            e(
              i,
              i.isEven ? EntryKind.gave : EntryKind.received,
              i * 1000,
              today - 60 + i ~/ 2 + 5,
              note: i % 7 == 0 ? 'ڈاکٹر کی فیس، ٹیکسی اور پیٹرول' : null,
            ),
        ];
        final pdf = await StatementRenderer(
          l10n: lookupAppLocalizations(Locale(locale)),
          person: const Person(
            id: 1,
            name: 'محمد علی Khan',
            phone: '+92 300 1234567',
            createdAt: 0,
          ),
          data: StatementData<Entry>.build(
            entries,
            fromDay: today - 60,
            toDay: today,
          ),
          currency: 'Rs',
          createdDay: today,
        ).render();
        final text = latin1.decode(pdf);
        expect(text, startsWith('%PDF-1.4'));
        expect(text.trimRight(), endsWith('%%EOF'));
        // More than one page, and the offset table points at its objects.
        final pages = int.parse(RegExp(r'/Count (\d+)').firstMatch(text)![1]!);
        expect(pages, greaterThan(1));
        final xref = int.parse(
          RegExp(r'startxref\n(\d+)').firstMatch(text)![1]!,
        );
        expect(text.substring(xref, xref + 4), 'xref');
        final offsets = RegExp(r'(\d{10}) 00000 n')
            .allMatches(text.substring(xref))
            .map((m) => int.parse(m[1]!))
            .toList();
        expect(offsets, hasLength(3 + pages * 3));
        for (final (i, o) in offsets.indexed) {
          expect(text.substring(o), startsWith('${i + 1} 0 obj'));
        }
        final out = Platform.environment['LIKHLO_PDF_DIR'];
        if (out != null) {
          File('$out/statement_$locale.pdf').writeAsBytesSync(pdf);
        }
      });
    });
  }
}
