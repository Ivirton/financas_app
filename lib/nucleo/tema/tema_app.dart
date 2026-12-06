import 'package:flutter/material.dart';

/// Paleta de cores usada em todo o aplicativo.
class CoresApp {
  CoresApp._();

  static const Color fundo = Color(0xFF18181B);
  static const Color superficie = Color(0xFF1F1F24);
  static const Color superficieAlta = Color(0xFF2A2B33);
  static const Color borda = Color(0xFF30313A);
  static const Color textoSecundario = Color(0xFF9CA3AF);
  static const Color verde = Color(0xFF22C55E);
  static const Color vermelho = Color(0xFFEF4444);
  static const Color ambar = Color(0xFFF59E0B);
}


class TemaApp {
  TemaApp._();

  static ThemeData escuro() {
    final bordaCampo = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: CoresApp.borda),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: CoresApp.fundo,
      colorScheme: const ColorScheme.dark(
        primary: CoresApp.verde,
        secondary: CoresApp.verde,
        error: CoresApp.vermelho,
        surface: CoresApp.superficie,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: CoresApp.fundo,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: CoresApp.superficie,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: CoresApp.borda),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: CoresApp.superficie,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: CoresApp.borda),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: bordaCampo,
        enabledBorder: bordaCampo,
        focusedBorder: bordaCampo.copyWith(
          borderSide: const BorderSide(color: CoresApp.verde),
        ),
        hintStyle: const TextStyle(color: CoresApp.textoSecundario),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: CoresApp.verde,
        foregroundColor: Colors.white,
        shape: CircleBorder(),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: CoresApp.superficieAlta,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
