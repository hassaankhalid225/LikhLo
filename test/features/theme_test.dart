import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:likhlo/core/theme.dart';
import 'package:material_ui/material_ui.dart';

double contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (max(x, y) + 0.05) / (min(x, y) + 0.05);
}

void main() {
  for (final brightness in Brightness.values) {
    test('text colours are readable in ${brightness.name} theme', () {
      final theme = buildTheme(brightness);
      final c = theme.colorScheme;
      final l = theme.extension<LedgerColors>()!;
      final pairs = <String, (Color, Color)>{
        for (final (name, bg) in [
          ('surface', c.surface),
          ('container', c.surfaceContainerHigh),
          ('card', c.surfaceContainerLow),
        ]) ...{
          'get on $name': (l.get, bg),
          'give on $name': (l.give, bg),
          'muted on $name': (c.onSurfaceVariant, bg),
          'error on $name': (c.error, bg),
        },
        'get tile': (l.get, l.getContainer),
        'give tile': (l.give, l.giveContainer),
        'warning': (c.onErrorContainer, c.errorContainer),
        'button': (c.onPrimary, c.primary),
        'tonal button': (c.onSecondaryContainer, c.secondaryContainer),
        'floating button': (c.onPrimaryContainer, c.primaryContainer),
      };
      pairs.forEach((name, p) {
        expect(contrast(p.$1, p.$2), greaterThanOrEqualTo(4.5), reason: name);
      });
    });
  }
}
