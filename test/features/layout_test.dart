import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:likhlo/core/router.dart';
import 'package:likhlo/data/settings_repository.dart';
import 'package:likhlo/domain/ledger.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';

/// Opens every screen in both themes, on a normal phone and on
/// a small phone with double-size text. Overflowing layouts fail the test.
void main() {
  setUpAll(loadAppFonts);
  final screenshotDir = Platform.environment['LIKHLO_SHOTS'];

  Future<void> seed(TestApp app) async {
    final a = await app.ledger.addPerson(
      name: 'Muhammad Abdullah Farooqi Construction Supplies',
      phone: '+92 300 1234567',
      note: 'دکان والے بھائی، ہر مہینے کی پانچ تاریخ کو ملتے ہیں',
    );
    final b = await app.ledger.addPerson(name: 'عائشہ صدیقہ');
    await app.ledger.addPerson(name: 'Bilal');
    Future<void> add(
      int p,
      EntryKind k,
      int amount,
      int ago, [
      int? due,
      String? note,
    ]) => app.ledger
        .addEntry(
          personId: p,
          kind: k,
          amountPaisa: amount,
          day: today - ago,
          dueDay: due == null ? null : today + due,
          note: note,
        )
        .then((_) {});
    await add(a, EntryKind.gave, 1234567890, 20, -3, 'سیمنٹ اور ریت کے پیسے');
    await add(a, EntryKind.received, 250050, 12);
    await add(a, EntryKind.gave, 5000000, 2, 5, 'Advance for the next order');
    await add(b, EntryKind.received, 7500000, 4, 0);
  }

  final screens = <String, String>{
    'home': Routes.home,
    'person': Routes.person(1),
    'person_empty': Routes.person(3),
    'person_new': Routes.newPerson,
    'person_edit': Routes.editPerson(1),
    'entry_new': Routes.newEntry(1, EntryKind.gave),
    'entry_edit': Routes.editEntry(1, 1),
    'missing': Routes.person(99),
    'statement': Routes.statement(1),
    'due': Routes.due,
    'settings': Routes.settings,
    'pin': Routes.pin,
    'pin_setup': Routes.pinSetup,
    'backup': Routes.backup,
    'privacy': Routes.privacy,
    'about': Routes.about,
  };

  Future<void> shot(WidgetTester tester, String name) async {
    if (screenshotDir == null) return;
    final view = tester.binding.renderViews.single;
    // ignore: invalid_use_of_protected_member
    final layer = view.layer! as OffsetLayer;
    await tester.runAsync(() async {
      final image = await layer.toImage(
        Offset.zero & (view.size * view.flutterView.devicePixelRatio),
      );
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$screenshotDir/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
    });
  }

  for (final theme in [AppThemeMode.light, AppThemeMode.dark]) {
    for (final (label, size, scale) in [
      ('normal', const Size(390, 844), 1.0),
      ('small_large_text', const Size(320, 568), 2.0),
    ]) {
      final id = '${theme.name}_$label';
      testWidgets('all screens fit: $id', (tester) async {
        final semantics = tester.ensureSemantics();
        final app = TestApp(
          settings: AppSettings(onboarded: true, theme: theme),
        );
        await seed(app);
        await app.pump(tester, size: size, textScale: scale);
        final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
        for (final MapEntry(:key, :value) in screens.entries) {
          if (value != Routes.home) {
            unawaited(router.push(value));
            await tester.pumpAndSettle();
          }
          expect(tester.takeException(), isNull, reason: '$id $key');
          await shot(tester, '${id}_$key');
          await expectLater(
            tester,
            meetsGuideline(labeledTapTargetGuideline),
            reason: '$id $key',
          );
          await expectLater(
            tester,
            meetsGuideline(androidTapTargetGuideline),
            reason: '$id $key',
          );
          // Build everything further down as well.
          final list = find.byType(Scrollable);
          for (var i = 0; i < 12; i++) {
            if (list.evaluate().isEmpty) break;
            await tester.drag(
              list.first,
              const Offset(0, -400),
              warnIfMissed: false,
            );
            await tester.pump(const Duration(milliseconds: 100));
          }
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$id $key scrolled');
          if (value != Routes.home) {
            router.pop();
            await tester.pumpAndSettle();
          }
        }
        semantics.dispose();
        await app.close(tester);
      });

      testWidgets('onboarding fits: $id', (tester) async {
        final app = TestApp(settings: AppSettings(theme: theme));
        await app.pump(tester, size: size, textScale: scale);
        for (var page = 0; page < 3; page++) {
          expect(tester.takeException(), isNull, reason: '$id page $page');
          await shot(tester, '${id}_onboarding_$page');
          await tester.tap(find.byType(FilledButton).last);
          await tester.pumpAndSettle();
        }
        await app.close(tester);
      });
    }
  }
}
