/// The ledger's rules, free of any database or UI code.
///
/// SIGN CONVENTION (the only place it is defined):
///   * "I gave"     -> positive: the other person owes me more.
///   * "I received" -> negative: they owe me less, or I owe them.
///   * balance > 0  -> "You will get"
///   * balance < 0  -> "You will give"
///   * balance == 0 -> "Settled"
library;

enum EntryKind { gave, received }

enum BalanceSide { get, give, settled }

int signedPaisa(EntryKind kind, int paisa) =>
    kind == EntryKind.gave ? paisa : -paisa;

BalanceSide sideOf(int balance) => switch (balance) {
  > 0 => BalanceSide.get,
  < 0 => BalanceSide.give,
  _ => BalanceSide.settled,
};

/// The minimum the rules need to know about an entry.
abstract interface class LedgerLine {
  int get id;
  EntryKind get kind;
  int get amountPaisa;
  int get day;
  int? get dueDay;
}

int balanceOf(Iterable<LedgerLine> lines) =>
    lines.fold(0, (sum, l) => sum + signedPaisa(l.kind, l.amountPaisa));

/// Oldest first; entries on the same day keep the order they were added in.
int compareLines(LedgerLine a, LedgerLine b) {
  final byDay = a.day.compareTo(b.day);
  return byDay != 0 ? byDay : a.id.compareTo(b.id);
}

class RunningLine<T extends LedgerLine> {
  const RunningLine(this.line, this.balanceAfter);
  final T line;
  final int balanceAfter;
}

/// Entries oldest first, each with the balance right after it.
List<RunningLine<T>> withRunningBalance<T extends LedgerLine>(
  Iterable<T> lines, {
  int opening = 0,
}) {
  var balance = opening;
  return [
    for (final l in lines.toList()..sort(compareLines))
      RunningLine(l, balance += signedPaisa(l.kind, l.amountPaisa)),
  ];
}

/// The entry that brings [balance] to zero, or null when already settled.
({EntryKind kind, int amountPaisa})? settlementFor(int balance) =>
    switch (sideOf(balance)) {
      BalanceSide.get => (kind: EntryKind.received, amountPaisa: balance),
      BalanceSide.give => (kind: EntryKind.gave, amountPaisa: -balance),
      BalanceSide.settled => null,
    };

class OutstandingDue<T extends LedgerLine> {
  const OutstandingDue(this.line, this.outstandingPaisa);
  final T line;

  /// How much of the entry is still unpaid; never more than its amount.
  final int outstandingPaisa;
}

/// Which due-dated entries of ONE person are still unpaid, and by how much.
///
/// Only entries on the side of the current balance can be outstanding.
/// Repayments clear the earliest due entry first (entries without a due date
/// are ordered by their own date), so what is still open sits on the latest.
List<OutstandingDue<T>> outstandingDues<T extends LedgerLine>(
  Iterable<T> lines,
) {
  final all = lines.toList();
  final balance = balanceOf(all);
  if (balance == 0) return const [];
  final kind = balance > 0 ? EntryKind.gave : EntryKind.received;
  final open = all.where((l) => l.kind == kind).toList()
    ..sort((a, b) {
      final byDue = (a.dueDay ?? a.day).compareTo(b.dueDay ?? b.day);
      return byDue != 0 ? byDue : compareLines(a, b);
    });
  var left = balance.abs();
  final result = <OutstandingDue<T>>[];
  for (final l in open.reversed) {
    if (left == 0) break;
    final part = l.amountPaisa < left ? l.amountPaisa : left;
    left -= part;
    if (l.dueDay != null) result.add(OutstandingDue(l, part));
  }
  return result.reversed.toList();
}
