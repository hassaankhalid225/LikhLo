# LikhLo

A simple offline Android ledger for money you lent or borrowed. It only keeps
records: no payments, loans, interest or advice.

- Package: `com.hassaankhalid.likhlo`
- Developer: Hassaan Khalid, hassaankhalid225@gmail.com
- Flutter 3.50.4 (stable), Material 3, English

## Run it

```bash
flutter pub get
```

```bash
flutter run
```

Generated files (`*.g.dart`, `app_localizations*.dart`) are in git. After
changing a table or a text, run:

```bash
dart run build_runner build
```

```bash
flutter gen-l10n
```

## Folders

| Path | Contents |
| --- | --- |
| `lib/domain` | Money, dates, balance rules, backup format. No Flutter, no database |
| `lib/data` | Drift tables, queries, settings |
| `lib/features` | One folder per feature, screens and their logic |
| `lib/core` | Theme, routes, providers, shared widgets, sharing and file access |
| `test` | Unit and widget tests |
| `integration_test` | Real app on a device |
| `store` | Everything for the Play Store listing |
| `tool` | Keystore script, artwork, policy page generator |

## Tests

```bash
flutter analyze
```

```bash
flutter test
```

On a device or emulator, with LikhLo not installed. This installs a debug
build and **removes the app and its data afterwards**, so do not use a phone
with real records:

```bash
flutter test integration_test
```

Do not run tests while a release build is running: both rewrite the same
generated plugin file and the build can fail.

## Release build

Signing uses two files that are **not in git**:

- `android/upload-keystore.jks`: the upload key
- `android/key.properties`: its password

Back up both in two safe places. On a new computer, copy them back to the same
paths. Only if they never existed, create them once (the script refuses to
overwrite):

```bash
tool/create_keystore.sh
```

Raise `version:` in `pubspec.yaml` (for example `1.0.1+2`) and `appVersion` in
`lib/core/app_info.dart`, then:

```bash
flutter build appbundle --release
```

```bash
flutter build apk --release
```

Results: `build/app/outputs/bundle/release/app-release.aab` for the Play Store
and `build/app/outputs/flutter-apk/app-release.apk` for testing.

Check the permissions of the finished APK:

```bash
$ANDROID_HOME/build-tools/36.0.0/aapt2 dump permissions build/app/outputs/flutter-apk/app-release.apk
```

Only `com.hassaankhalid.likhlo.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` may
appear. AndroidX adds it; it is private to this app and gives access to nothing.

## Changing the database

1. Change the tables in `lib/data/database.dart` and raise `schemaVersion`.
2. Add a step to `migrationSteps`; a test fails if it is missing.
3. Export the new schema and commit it:

```bash
dart run drift_dev schema dump lib/data/database.dart drift_schemas/
```

4. Test upgrading from every older schema in `drift_schemas/`.

## Privacy policy

The text is in `lib/features/settings/privacy_policy.dart`. After changing it,
update the web page:

```bash
UPDATE_POLICY=1 flutter test test/features/l10n_and_policy_test.dart
```
