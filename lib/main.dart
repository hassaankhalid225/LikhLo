import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/platform_files.dart';
import 'core/providers.dart';
import 'data/open_database.dart';
import 'data/settings_repository.dart';
import 'features/security/lock_controller.dart';
import 'features/security/pin_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();
  unawaited(_cleanCache());

  final database = openAppDatabase();
  final settings = await SettingsRepository(database).load();

  bool pinEnabled;
  try {
    pinEnabled = await PinService(const SecureSecretStore()).isEnabled();
  } on PlatformException {
    // Secure storage could not be read: stay locked rather than open up.
    pinEnabled = true;
  }
  await setSecureWindow(pinEnabled);

  runApp(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        databaseProvider.overrideWithValue(database),
        initialSettingsProvider.overrideWithValue(settings),
        initialPinEnabledProvider.overrideWithValue(pinEnabled),
      ],
      child: const LikhLoApp(),
    ),
  );
}

Future<void> _cleanCache() async {
  try {
    await const DevicePlatformFiles().clear();
  } on Exception {
    // Old temporary files are removed on the next start instead.
  }
}

void registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final font in ['NotoSans', 'NotoSansArabic']) {
      final text = await rootBundle.loadString('assets/fonts/OFL-$font.txt');
      yield LicenseEntryWithLineBreaks([font], text);
    }
  });
}
