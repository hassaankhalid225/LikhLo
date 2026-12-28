import '../../data/ledger_repository.dart';
import '../../domain/ledger.dart';
import '../../domain/money.dart';

enum PeopleFilter { all, get, give, settled }

enum PeopleSort { recent, name, amount }

class Totals {
  const Totals(this.get, this.give);

  factory Totals.of(Iterable<PersonSummary> people) {
    var get = 0, give = 0;
    for (final p in people) {
      if (p.balance > 0) get += p.balance;
      if (p.balance < 0) give -= p.balance;
    }
    return Totals(get, give);
  }

  final int get;
  final int give;
  int get net => get - give;
}

List<PersonSummary> arrangePeople(
  List<PersonSummary> all, {
  String query = '',
  PeopleFilter filter = PeopleFilter.all,
  PeopleSort sort = PeopleSort.recent,
}) {
  final q = _fold(query);
  final phoneQuery = q.replaceAll(RegExp(r'[\s\-()]'), '');
  bool matches(PersonSummary p) {
    if (q.isEmpty) return true;
    if (_fold(p.person.name).contains(q)) return true;
    final phone = p.person.phone;
    return phone != null &&
        phoneQuery.isNotEmpty &&
        _fold(phone).replaceAll(RegExp(r'[\s\-()]'), '').contains(phoneQuery);
  }

  bool passes(PersonSummary p) => switch (filter) {
    PeopleFilter.all => true,
    PeopleFilter.get => sideOf(p.balance) == BalanceSide.get,
    PeopleFilter.give => sideOf(p.balance) == BalanceSide.give,
    PeopleFilter.settled => sideOf(p.balance) == BalanceSide.settled,
  };

  int byName(PersonSummary a, PersonSummary b) {
    final c = _fold(a.person.name).compareTo(_fold(b.person.name));
    return c != 0 ? c : a.person.id.compareTo(b.person.id);
  }

  int compare(PersonSummary a, PersonSummary b) {
    switch (sort) {
      case PeopleSort.name:
        return byName(a, b);
      case PeopleSort.amount:
        final c = b.balance.abs().compareTo(a.balance.abs());
        return c != 0 ? c : byName(a, b);
      case PeopleSort.recent:
        // People without entries were just added, so they come first.
        const none = 1 << 40;
        final c = (b.lastDay ?? none).compareTo(a.lastDay ?? none);
        return c != 0 ? c : b.person.id.compareTo(a.person.id);
    }
  }

  return all.where((p) => matches(p) && passes(p)).toList()..sort(compare);
}

/// Lower case, plain digits, and one form for letters that Urdu and Arabic
/// keyboards type differently.
String _fold(String s) =>
    normalizeDigits(s)
        .toLowerCase()
        .trim()
        .replaceAll('\u064A', '\u06CC')
        .replaceAll('\u0649', '\u06CC')
        .replaceAll('\u0643', '\u06A9')
        .replaceAll('\u0647', '\u06C1');
