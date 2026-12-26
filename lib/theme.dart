import 'package:material_ui/material_ui.dart';

/// Severity colours are the only strong colours in the app, as on a SOC board.
class Tones {
  const Tones(this.good, this.bad, this.warn);
  final Color good, bad, warn;

  static Tones of(BuildContext c) => Theme.of(c).brightness == Brightness.dark
      ? const Tones(Color(0xFF6CCB95), Color(0xFFFF8A80), Color(0xFFF2B65A))
      : const Tones(Color(0xFF1B7A46), Color(0xFFB3261E), Color(0xFF8F5600));

  Color level(int level) => level >= 12
      ? bad
      : level >= 8
      ? warn
      : good;
}

ThemeData appTheme(Brightness b) {
  final dark = b == Brightness.dark;
  final ink = dark ? const Color(0xFFE6EBF0) : const Color(0xFF14202B);
  final line = dark ? const Color(0xFF33424F) : const Color(0xFFCBD4DC);
  final panel = dark ? const Color(0xFF1A2630) : Colors.white;
  final page = dark ? const Color(0xFF111A22) : const Color(0xFFEFF3F6);
  final scheme =
      ColorScheme.fromSeed(
        seedColor: const Color(0xFF0B5C8A),
        brightness: b,
      ).copyWith(
        primary: dark ? const Color(0xFF7CC4EE) : const Color(0xFF0B5C8A),
        onPrimary: dark ? const Color(0xFF06283C) : Colors.white,
        surface: page,
        onSurface: ink,
        onSurfaceVariant: dark
            ? const Color(0xFFA5B3BF)
            : const Color(0xFF4C5D6B),
        surfaceContainer: panel,
        surfaceContainerLow: panel,
        surfaceContainerHigh: panel,
        outlineVariant: line,
      );
  return ThemeData(
    colorScheme: scheme,
    fontFamily: 'Roboto',
    scaffoldBackgroundColor: page,
    appBarTheme: AppBarTheme(
      backgroundColor: page,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        color: ink,
        fontFamily: 'Roboto',
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(
          fontFamily: 'Roboto',
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}

const heading = TextStyle(fontSize: 18, fontWeight: FontWeight.w700);
