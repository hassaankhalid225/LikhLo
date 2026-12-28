import '../../data/ledger_repository.dart';

enum DueGroup { overdue, today, soon, later }

DueGroup dueGroupOf(int dueDay, int today) => switch (dueDay - today) {
  < 0 => DueGroup.overdue,
  0 => DueGroup.today,
  <= 7 => DueGroup.soon,
  _ => DueGroup.later,
};

Map<DueGroup, List<DueItem>> groupDues(List<DueItem> dues, int today) {
  final result = <DueGroup, List<DueItem>>{};
  for (final d in dues) {
    (result[dueGroupOf(d.dueDay, today)] ??= []).add(d);
  }
  return result;
}
