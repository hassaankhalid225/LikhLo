/// Money helpers. Money is always an integer number of paisa (1 rupee = 100
/// paisa); floating point is never used.
library;

const int paisaPerRupee = 100;

/// Largest amount accepted for a single entry: 999,999,999,999.99.
const int maxEntryPaisa = 99999999999999;

enum AmountError { empty, invalid, zero, tooManyDecimals, tooLarge }

class AmountResult {
  const AmountResult.ok(int this.paisa) : error = null;
  const AmountResult.fail(AmountError this.error) : paisa = null;

  final int? paisa;
  final AmountError? error;
}

final _plain = RegExp(r'^\d*$');
final _westernGroups = RegExp(r'^\d{1,3}(,\d{3})+$');
final _southAsianGroups = RegExp(r'^\d{1,2}(,\d{2})*,\d{3}$');

/// Converts Urdu/Persian and Arabic-Indic digits and separators to ASCII.
String normalizeDigits(String input) {
  final out = StringBuffer();
  for (final c in input.runes) {
    if (c >= 0x06F0 && c <= 0x06F9) {
      out.writeCharCode(0x30 + c - 0x06F0);
    } else if (c >= 0x0660 && c <= 0x0669) {
      out.writeCharCode(0x30 + c - 0x0660);
    } else if (c == 0x066B) {
      out.write('.');
    } else if (c == 0x066C || c == 0x060C) {
      out.write(',');
    } else {
      out.writeCharCode(c);
    }
  }
  return out.toString();
}

/// Parses text typed by the user into paisa.
///
/// Thousands separators are only accepted in valid positions (1,234,567 or
/// 12,34,567) so that a mistyped "12,50" is rejected and never read as 1250.
AmountResult parseAmount(String input) {
  final text = normalizeDigits(input).replaceAll(RegExp(r'\s'), '');
  if (text.isEmpty) return const AmountResult.fail(AmountError.empty);

  final parts = text.split('.');
  if (parts.length > 2) return const AmountResult.fail(AmountError.invalid);
  final whole = parts[0];
  final fraction = parts.length == 2 ? parts[1] : '';
  final wholeOk =
      _plain.hasMatch(whole) ||
      _westernGroups.hasMatch(whole) ||
      _southAsianGroups.hasMatch(whole);
  if (!wholeOk || !_plain.hasMatch(fraction)) {
    return const AmountResult.fail(AmountError.invalid);
  }
  final digits = whole.replaceAll(',', '');
  if (digits.isEmpty && fraction.isEmpty) {
    return const AmountResult.fail(AmountError.invalid);
  }
  if (fraction.length > 2) {
    return const AmountResult.fail(AmountError.tooManyDecimals);
  }
  final significant = digits.replaceFirst(RegExp(r'^0+'), '');
  if (significant.length > 12) {
    return const AmountResult.fail(AmountError.tooLarge);
  }
  final paisa =
      (significant.isEmpty ? 0 : int.parse(significant)) * paisaPerRupee +
      int.parse(fraction.padRight(2, '0'));
  if (paisa == 0) return const AmountResult.fail(AmountError.zero);
  return AmountResult.ok(paisa);
}

/// Formats the magnitude of [paisa], e.g. `1,234` or `1,234.50`.
/// The sign is dropped on purpose: direction is always shown with a label.
String formatPaisa(int paisa, {bool grouping = true}) {
  final abs = paisa.abs();
  final whole = (abs ~/ paisaPerRupee).toString();
  final rest = abs % paisaPerRupee;
  final out = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    if (grouping && i > 0 && (whole.length - i) % 3 == 0) out.write(',');
    out.write(whole[i]);
  }
  if (rest != 0) out.write('.${rest.toString().padLeft(2, '0')}');
  return out.toString();
}

/// Amount with currency symbol, wrapped in directional isolates so that it
/// reads correctly next to right-to-left names.
String formatMoney(int paisa, String symbol) =>
    '\u2066$symbol\u00A0${formatPaisa(paisa)}\u2069';
