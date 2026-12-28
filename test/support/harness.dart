import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:likhlo/app.dart';
import 'package:likhlo/core/platform_files.dart';
import 'package:likhlo/core/providers.dart';
import 'package:likhlo/data/database.dart';
import 'package:likhlo/data/ledger_repository.dart';
import 'package:likhlo/data/settings_repository.dart';
import 'package:likhlo/domain/day.dart';
import 'package:likhlo/features/security/pin_service.dart';
import 'package:material_ui/material_ui.dart';

/// Fixed "now" for all tests.
final testNow = DateTime(2026, 6, 15, 10, 30);
final today = epochDay(testNow);

AppDatabase memoryDatabase() => AppDatabase(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);

class MemorySecretStore implements SecretStore {
  final Map<String, String> values = {};
  bool broken = false;

  @override
  Future<String?> read(String key) async {
    if (broken) throw PlatformException(code: 'broken');
    return values[key];
  }

  @override
  Future<void> write(String key, String value) async => values[key] = value;
  @override
  Future<void> delete(String key) async => values.remove(key);
}

class FakeFiles implements PlatformFiles {
  final List<String> sharedTexts = [];
  final List<Uint8List> sharedPdfs = [];
  Uint8List? saved;
  String? savedName;
  Uint8List? toPick;
  bool cancelSave = false;

  @override
  Future<void> shareText(String text) async => sharedTexts.add(text);
  @override
  Future<void> sharePdf(Uint8List bytes, String fileName, String title) async =>
      sharedPdfs.add(bytes);
  @override
  Future<bool> saveJson(Uint8List bytes, String fileName) async {
    if (cancelSave) return false;
    saved = bytes;
    savedName = fileName;
    return true;
  }

  @override
  Future<Uint8List?> pickFile({required int maxBytes}) async => toPick;
  @override
  Future<void> clear() async {}
}

Future<void> loadAppFonts() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final family in ['NotoSans', 'NotoSansArabic']) {
    final loader = FontLoader(family);
    for (final w in [400, 600, 700]) {
      loader.addFont(
        File('assets/fonts/$family-$w.ttf')
            .readAsBytes()
            .then((b) => ByteData.sublistView(b)),
      );
    }
    await loader.load();
  }
  final icons = File(
    '${Platform.environment['FLUTTER_ROOT']}'
    '/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (icons.existsSync()) {
    await (FontLoader('MaterialIcons')
          ..addFont(icons.readAsBytes().then((b) => ByteData.sublistView(b))))
        .load();
  }
}

class TestApp {
  TestApp({
    this.settings = const AppSettings(onboarded: true),
    this.pinEnabled = false,
  });

  final AppSettings settings;
  final bool pinEnabled;
  final db = memoryDatabase();
  final files = FakeFiles();
  final secrets = MemorySecretStore();
  final List<bool> secureWindow = [];
  DateTime now = testNow;

  late final ledger = LedgerRepository(db, now: () => now);
  late final pins = PinService(
    secrets,
    iterations: 10,
    now: () => now,
    hasher: (r) async => pbkdf2Sha256(r),
    random: Random(1),
  );

  Future<void> pump(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('likhlo/window'),
      (call) async {
        secureWindow.add(call.arguments as bool);
        return null;
      },
    );
    await SettingsRepository(db).save(settings);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          databaseProvider.overrideWithValue(db),
          initialSettingsProvider.overrideWithValue(settings),
          initialPinEnabledProvider.overrideWithValue(pinEnabled),
          clockProvider.overrideWithValue(() => now),
          platformFilesProvider.overrideWithValue(files),
          pinServiceProvider.overrideWithValue(pins),
        ],
        child: const LikhLoApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Call at the end of each test so no database timers stay behind.
  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await db.close();
  }
}
