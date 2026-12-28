import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../data/ledger_repository.dart';
import '../data/settings_repository.dart';
import '../features/security/pin_service.dart';
import 'platform_files.dart';

Never _notReady() => throw StateError('Overridden in main() before runApp');

final databaseProvider = Provider<AppDatabase>((ref) => _notReady());
final initialSettingsProvider = Provider<AppSettings>((ref) => _notReady());
final initialPinEnabledProvider = Provider<bool>((ref) => _notReady());

/// The current time; replaced in tests.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final platformFilesProvider = Provider<PlatformFiles>(
  (ref) => const DevicePlatformFiles(),
);

final pinServiceProvider = Provider<PinService>(
  (ref) => PinService(const SecureSecretStore(), now: ref.watch(clockProvider)),
);

final ledgerProvider = Provider<LedgerRepository>(
  (ref) => LedgerRepository(
    ref.watch(databaseProvider),
    now: ref.watch(clockProvider),
  ),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(databaseProvider)),
);

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(
  SettingsController.new,
);

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.watch(initialSettingsProvider);

  Future<void> update(AppSettings Function(AppSettings) change) async {
    final next = change(state);
    await ref.read(settingsRepositoryProvider).save(next);
    state = next;
  }

  /// Used after a restore or a full wipe, when the database already changed.
  Future<void> reload() async {
    state = await ref.read(settingsRepositoryProvider).load();
  }
}

final peopleProvider = StreamProvider.autoDispose<List<PersonSummary>>(
  (ref) => ref.watch(ledgerProvider).watchPeople(),
);

final personProvider = StreamProvider.autoDispose.family<Person?, int>(
  (ref, id) => ref.watch(ledgerProvider).watchPerson(id),
);

final entriesProvider = StreamProvider.autoDispose.family<List<Entry>, int>(
  (ref, personId) => ref.watch(ledgerProvider).watchEntries(personId),
);

/// Read once, so an open form is not disturbed when its entry changes.
final entryProvider = FutureProvider.autoDispose.family<Entry?, int>(
  (ref, id) => ref.watch(ledgerProvider).getEntry(id),
);

final duesProvider = StreamProvider.autoDispose<List<DueItem>>(
  (ref) => ref.watch(ledgerProvider).watchDues(),
);
