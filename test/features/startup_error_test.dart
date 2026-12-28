import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:likhlo/data/database.dart';
import 'package:likhlo/main.dart';

void main() {
  testWidgets('a database that cannot be opened shows an error and a retry', (
    tester,
  ) async {
    var opened = 0;
    AppDatabase broken() {
      opened++;
      return AppDatabase(LazyDatabase(() => throw Exception('disk')));
    }

    await start(broken);
    await tester.pumpAndSettle();
    expect(find.text('Your records could not be loaded.'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(opened, 2);
    expect(find.text('Your records could not be loaded.'), findsOneWidget);
  });
}
