// Tema sementara Tahap 1: cukup agar light/dark mengikuti sistem.
// Palet lengkap (header, bubble, background, teks) dikerjakan di Tahap 2.

import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static const _primary = Color(0xFF25D366);

  static final ThemeData light = _build(Brightness.light);
  static final ThemeData dark = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: _primary,
      brightness: brightness,
    ),
  );
}
