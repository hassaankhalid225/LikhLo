import 'package:flutter_test/flutter_test.dart';
import 'package:likhlo/domain/ledger.dart';

class L implements LedgerLine {
  const L(this.id, this.kind, this.amountPaisa, this.day, [this.dueDay]);
  @override
  final int id;
  @override
  final EntryKind kind;
  @override
  final int amountPaisa;
  @override
  final int day;
  @override
  final int? dueDay;
}

const gave = EntryKind.gave, received = EntryKind.received;

void main() {
  test('sign convention: gave is positive and means "will get"', () {
    expect(signedPaisa(gave, 500), 500);
    expect(signedPaisa(received, 500), -500);
    expect(sideOf(1), BalanceSide.get);
    expect(sideOf(-1), BalanceSide.give);
    expect(sideOf(0), BalanceSide.settled);
  });

  test('balance', () {
    expect(balanceOf(const <L>[]), 0);
    expect(
      balanceOf(const [L(1, gave, 1000, 1), L(2, received, 1500, 2)]),
      -500,
    );
  });

  test('running balance sorts by day, then by order of entry', () {
    final r = withRunningBalance(const [
      L(3, gave, 100, 5),
      L(2, received, 700, 2),
      L(1, gave, 1000, 2),
    ]);
    expect(r.map((x) => x.line.id), [1, 2, 3]);
    expect(r.map((x) => x.balanceAfter), [1000, 300, 400]);
  });

  test('running balance continues from an opening balance', () {
    final r = withRunningBalance(const [L(1, received, 50, 1)], opening: 80);
    expect(r.single.balanceAfter, 30);
  });

  group('settle up', () {
    for (final balance in [1, 12345, -1, -99999]) {
      test('brings $balance to zero', () {
        final s = settlementFor(balance)!;
        expect(s.amountPaisa, greaterThan(0));
        expect(balance + signedPaisa(s.kind, s.amountPaisa), 0);
      });
    }
    test('nothing to do when settled', () => expect(settlementFor(0), isNull));
  });

  group('outstanding dues', () {
    Map<int, int> dues(List<L> lines) => {
      for (final d in outstandingDues(lines)) d.line.id: d.outstandingPaisa,
    };

    test('unpaid entry is fully outstanding', () {
      expect(dues(const [L(1, gave, 1000, 1, 10)]), {1: 1000});
    });
    test('repayment clears the earliest due entry first', () {
      const lines = [
        L(1, gave, 1000, 1, 30),
        L(2, gave, 1000, 2, 10),
        L(3, received, 1200, 5),
      ];
      expect(dues(lines), {1: 800});
    });
    test('settled person has nothing due', () {
      expect(
        dues(const [L(1, gave, 1000, 1, 10), L(2, received, 1000, 2)]),
        isEmpty,
      );
    });
    test('works in the other direction', () {
      expect(dues(const [L(1, received, 900, 1, 10), L(2, gave, 400, 2)]), {
        1: 500,
      });
    });
    test('ignores due entries on the paid side', () {
      expect(
        dues(const [L(1, gave, 100, 1, 10), L(2, received, 900, 2)]),
        isEmpty,
      );
    });
    test('entries without due date absorb their share but are not listed', () {
      expect(
        dues(const [
          L(1, gave, 500, 1, 3),
          L(2, gave, 500, 5),
          L(3, received, 200, 6),
        ]),
        {1: 300},
      );
    });
  });
}
