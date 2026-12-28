import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/ledger.dart';
import '../features/backup/backup_screen.dart';
import '../features/due/due_screen.dart';
import '../features/entries/entry_form_screen.dart';
import '../features/home/home_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/people/person_form_screen.dart';
import '../features/people/person_screen.dart';
import '../features/security/pin_screens.dart';
import '../features/settings/about_screen.dart';
import '../features/settings/privacy_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/statement/statement_screen.dart';
import 'providers.dart';

abstract final class Routes {
  static const home = '/';
  static const onboarding = '/onboarding';
  static const newPerson = '/people/new';
  static String person(int id) => '/people/$id';
  static String editPerson(int id) => '/people/$id/edit';
  static String statement(int id) => '/people/$id/statement';
  static String newEntry(int personId, EntryKind kind) =>
      '/people/$personId/entries/new?kind=${kind.name}';
  static String editEntry(int personId, int entryId) =>
      '/people/$personId/entries/$entryId';
  static const due = '/due';
  static const settings = '/settings';
  static const pin = '/settings/pin';
  static const pinSetup = '/settings/pin/setup';
  static const backup = '/settings/backup';
  static const privacy = '/settings/privacy';
  static const about = '/settings/about';
}

int _id(GoRouterState s, String key) =>
    int.tryParse(s.pathParameters[key]!) ?? -1;

final routerProvider = Provider<GoRouter>((ref) {
  final onboarded = ValueNotifier(ref.read(settingsProvider).onboarded);
  ref.listen(
    settingsProvider.select((s) => s.onboarded),
    (_, next) => onboarded.value = next,
  );
  final router = GoRouter(
    refreshListenable: onboarded,
    redirect: (context, state) {
      final atOnboarding = state.matchedLocation == Routes.onboarding;
      if (!onboarded.value) return atOnboarding ? null : Routes.onboarding;
      return atOnboarding ? Routes.home : null;
    },
    routes: [
      GoRoute(path: Routes.home, builder: (_, _) => const HomeScreen()),
      GoRoute(
        path: Routes.onboarding,
        builder: (_, _) => const OnboardingScreen(),
      ),
      GoRoute(
        path: Routes.newPerson,
        builder: (_, _) => const PersonFormScreen(),
      ),
      GoRoute(
        path: '/people/:id',
        builder: (_, s) => PersonScreen(_id(s, 'id')),
      ),
      GoRoute(
        path: '/people/:id/edit',
        builder: (_, s) => PersonFormScreen(personId: _id(s, 'id')),
      ),
      GoRoute(
        path: '/people/:id/statement',
        builder: (_, s) => StatementScreen(_id(s, 'id')),
      ),
      GoRoute(
        path: '/people/:id/entries/new',
        builder: (_, s) => EntryFormScreen(
          personId: _id(s, 'id'),
          initialKind:
              EntryKind.values.asNameMap()[s.uri.queryParameters['kind']] ??
              EntryKind.gave,
        ),
      ),
      GoRoute(
        path: '/people/:id/entries/:entryId',
        builder: (_, s) =>
            EntryFormScreen(personId: _id(s, 'id'), entryId: _id(s, 'entryId')),
      ),
      GoRoute(path: Routes.due, builder: (_, _) => const DueScreen()),
      GoRoute(path: Routes.settings, builder: (_, _) => const SettingsScreen()),
      GoRoute(path: Routes.pin, builder: (_, _) => const PinSettingsScreen()),
      GoRoute(path: Routes.pinSetup, builder: (_, _) => const PinSetupScreen()),
      GoRoute(path: Routes.backup, builder: (_, _) => const BackupScreen()),
      GoRoute(path: Routes.privacy, builder: (_, _) => const PrivacyScreen()),
      GoRoute(path: Routes.about, builder: (_, _) => const AboutScreen()),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    onboarded.dispose();
  });
  return router;
});
