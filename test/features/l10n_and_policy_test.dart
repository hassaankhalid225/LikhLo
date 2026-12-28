import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:likhlo/core/app_info.dart';

import '../../tool/privacy_html.dart';

void main() {
  test('the app and its published texts contain no Urdu', () {
    final arabic = RegExp('[\\u0600-\\u06FF]');
    final files =
        [
          ...Directory('lib').listSync(recursive: true),
          ...Directory('store').listSync(recursive: true),
        ].whereType<File>().where(
          (f) => RegExp(r'\.(dart|arb|md|txt|html)$').hasMatch(f.path),
        );
    for (final f in files) {
      expect(arabic.hasMatch(f.readAsStringSync()), isFalse, reason: f.path);
    }
  });

  test('shown version matches pubspec', () {
    expect(
      File('pubspec.yaml').readAsStringSync(),
      contains('version: $appVersion+'),
    );
  });

  test('published privacy policy matches the one inside the app', () {
    final file = File('store/privacy-policy.html');
    if (Platform.environment['UPDATE_POLICY'] == '1') {
      file.writeAsStringSync(privacyHtml());
    }
    expect(file.readAsStringSync(), privacyHtml());
  });
}
