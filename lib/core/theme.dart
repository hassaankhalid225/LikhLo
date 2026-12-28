import 'package:material_ui/material_ui.dart';

const Color brandInk = Color(0xFF1E3A5F);

/// Green and red for balances. Always shown together with an icon and label.
class LedgerColors extends ThemeExtension<LedgerColors> {
  const LedgerColors({
    required this.get,
    required this.getContainer,
    required this.give,
    required this.giveContainer,
  });

  static const light = LedgerColors(
    get: Color(0xFF0B6B35),
    getContainer: Color(0xFFDDF3E4),
    give: Color(0xFFB3261E),
    giveContainer: Color(0xFFFCE4E2),
  );
  static const dark = LedgerColors(
    get: Color(0xFF7FDBA0),
    getContainer: Color(0xFF123A23),
    give: Color(0xFFFFB4AB),
    giveContainer: Color(0xFF4A1F1C),
  );

  final Color get;
  final Color getContainer;
  final Color give;
  final Color giveContainer;

  static LedgerColors of(BuildContext context) =>
      Theme.of(context).extension<LedgerColors>()!;

  @override
  LedgerColors copyWith() => this;

  @override
  LedgerColors lerp(LedgerColors? other, double t) => LedgerColors(
    get: Color.lerp(get, other?.get, t)!,
    getContainer: Color.lerp(getContainer, other?.getContainer, t)!,
    give: Color.lerp(give, other?.give, t)!,
    giveContainer: Color.lerp(giveContainer, other?.giveContainer, t)!,
  );
}

const String latinFont = 'NotoSans';
const List<String> fontFallback = ['NotoSansArabic'];

ThemeData buildTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: brandInk,
    brightness: brightness,
  );
  const minSize = Size(64, 52);
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: latinFont,
    fontFamilyFallback: fontFallback,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    extensions: [
      brightness == Brightness.light ? LedgerColors.light : LedgerColors.dark,
    ],
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
      errorMaxLines: 3,
      helperMaxLines: 3,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: minSize),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(minimumSize: minSize),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
    ),
    listTileTheme: const ListTileThemeData(minTileHeight: 60),
    cardTheme: const CardThemeData(margin: EdgeInsets.zero),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
