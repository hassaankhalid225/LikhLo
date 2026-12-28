import 'package:flutter_test/flutter_test.dart';
import 'package:likhlo/data/database.dart';
import 'package:likhlo/data/ledger_repository.dart';
import 'package:likhlo/features/home/people_filter.dart';

PersonSummary p(int id, String name, int balance, {int? day, String? phone}) =>
    PersonSummary(
      person: Person(id: id, name: name, phone: phone, createdAt: 0),
      balance: balance,
      entryCount: day == null ? 0 : 1,
      lastDay: day,
    );

void main() {
  final all = [
    p(1, 'Bilal', 500, day: 10, phone: '0300-123 4567'),
    p(2, 'ayesha', -900, day: 12),
    p(3, 'Danish', 0, day: 11),
    p(4, 'علي', 100),
  ];
  List<int> ids({
    String query = '',
    PeopleFilter filter = PeopleFilter.all,
    PeopleSort sort = PeopleSort.recent,
  }) => arrangePeople(
    all,
    query: query,
    filter: filter,
    sort: sort,
  ).map((x) => x.person.id).toList();

  test('totals', () {
    final t = Totals.of(all);
    expect((t.get, t.give, t.net), (600, 900, -300));
  });
  test('filters', () {
    expect(ids(filter: PeopleFilter.get), [4, 1]);
    expect(ids(filter: PeopleFilter.give), [2]);
    expect(ids(filter: PeopleFilter.settled), [3]);
  });
  test('sorts', () {
    expect(ids(), [4, 2, 3, 1]);
    expect(ids(sort: PeopleSort.name), [2, 1, 3, 4]);
    expect(ids(sort: PeopleSort.amount), [2, 1, 4, 3]);
  });
  test('search by name, phone and Urdu letter variants', () {
    expect(ids(query: ' BIL'), [1]);
    expect(ids(query: '03001234'), [1]);
    expect(ids(query: '۰۳۰۰'), [1]);
    expect(ids(query: 'علی'), [4]);
    expect(ids(query: 'zzz'), isEmpty);
  });
}
