/// Calendar days are stored as whole days since 1970-01-01, so they never
/// shift when the phone's time zone changes.
library;

int epochDay(DateTime date) =>
    DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;

/// Local midnight-style date for display and date pickers.
DateTime dateFromEpochDay(int day) {
  final utc = DateTime.fromMillisecondsSinceEpoch(
    day * Duration.millisecondsPerDay,
    isUtc: true,
  );
  return DateTime(utc.year, utc.month, utc.day);
}

String isoDay(int day) {
  final d = dateFromEpochDay(day);
  return '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}

/// Strict `YYYY-MM-DD` parser; returns null for impossible dates.
int? parseIsoDay(String text) {
  final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(text);
  if (m == null) return null;
  final y = int.parse(m[1]!), mo = int.parse(m[2]!), d = int.parse(m[3]!);
  final date = DateTime.utc(y, mo, d);
  if (date.year != y || date.month != mo || date.day != d) return null;
  return epochDay(date);
}

final int minDay = epochDay(DateTime.utc(1970));
final int maxDay = epochDay(DateTime.utc(2100, 12, 31));
