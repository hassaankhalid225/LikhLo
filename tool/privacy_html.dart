import 'package:likhlo/features/settings/privacy_policy.dart';

/// Builds store/privacy-policy.html from the policy shown in the app.
/// Update with: UPDATE_POLICY=1 flutter test test/features/l10n_and_policy_test.dart
String privacyHtml() {
  String escape(String s) => s
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;');
  final sections = [
    for (final (h, b) in privacyPolicy)
      '<h2>${escape(h)}</h2>\n<p>${escape(b)}</p>',
  ].join('\n');
  return '''
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>LikhLo Privacy Policy</title>
<style>
body { font-family: system-ui, "Noto Sans", sans-serif; line-height: 1.7; max-width: 44rem; margin: 0 auto; padding: 1.5rem; color: #1b1b1f; background: #fff; }
h1 { color: #1e3a5f; line-height: 1.4; }
h2 { font-size: 1.15rem; margin-top: 1.75rem; }
@media (prefers-color-scheme: dark) { body { color: #e4e4e9; background: #14161a; } h1 { color: #a9c7f2; } }
</style>
</head>
<body>
<h1>LikhLo Privacy Policy</h1>
$sections
</body>
</html>
''';
}
