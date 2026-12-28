import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/platform_files.dart';
import 'core/providers.dart';
import 'core/theme.dart';
import 'core/ui.dart';
import 'data/database.dart';
import 'data/open_database.dart';
import 'data/settings_repository.dart';
import 'features/security/lock_controller.dart';
import 'features/security/pin_service.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();
  unawaited(_cleanCache());

  await start(openAppDatabase);
}

/// Loads what the first screen needs, then shows the app. If the database
/// cannot be opened, nothing is changed and the user can try again.
Future<void> start(AppDatabase Function() open) async {
  final database = open();
  final AppSettings settings;
  try {
    settings = await SettingsRepository(database).load();
  } on Object {
    try {
      await database.close();
    } on Object {
      // It never opened, so there is nothing to close.
    }
    runApp(StartupErrorApp(onRetry: () => start(open)));
    return;
  }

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
      key: UniqueKey(),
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

class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({super.key, required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: buildTheme(Brightness.light),
    darkTheme: buildTheme(Brightness.dark),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: LoadError(onRetry: onRetry)),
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
