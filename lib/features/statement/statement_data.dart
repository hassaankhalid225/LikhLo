import '../../domain/ledger.dart';

/// Contents of a statement for a period, both ends included.
class StatementData<T extends LedgerLine> {
  const StatementData({
    required this.fromDay,
    required this.toDay,
    required this.opening,
    required this.rows,
    required this.totalGave,
    required this.totalReceived,
    required this.closing,
  });

  factory StatementData.build(
    Iterable<T> all, {
    required int fromDay,
    required int toDay,
  }) {
    final opening = balanceOf(all.where((l) => l.day < fromDay));
    final rows = withRunningBalance<T>(
      all.where((l) => l.day >= fromDay && l.day <= toDay),
      opening: opening,
    );
    int total(EntryKind kind) => rows.fold(
      0,
      (sum, r) => r.line.kind == kind ? sum + r.line.amountPaisa : sum,
    );
    return StatementData(
      fromDay: fromDay,
      toDay: toDay,
      opening: opening,
      rows: rows,
      totalGave: total(EntryKind.gave),
      totalReceived: total(EntryKind.received),
      closing: rows.isEmpty ? opening : rows.last.balanceAfter,
    );
  }

  final int fromDay;
  final int toDay;

  /// Balance before the first day of the period.
  final int opening;

  /// Oldest first.
  final List<RunningLine<T>> rows;
  final int totalGave;
  final int totalReceived;
  final int closing;
}
