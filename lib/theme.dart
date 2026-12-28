import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';

/// Identidad visual propia de Númina: noche azulada con acentos turquesa,
/// violeta y oro, tarjetas con volumen y gradientes luminosos.
class TemaApp {
  static const Color fondo = Color(0xFF151926);
  static const Color fondoProfundo = Color(0xFF0F1220);
  static const Color superficie = Color(0xFF1D2233);
  static const Color superficie2 = Color(0xFF2A3149);
  static const Color superficie3 = Color(0xFF39425F);
  static const Color borde = Color(0xFF3B4461);
  static const Color bordeClaro = Color(0xFF5D698C);
  static const Color texto = Color(0xFFF6F8FF);
  static const Color textoSec = Color(0xFFC2CBE0);
  static const Color acento = Color(0xFF4FD6C8);
  static const Color acentoClaro = Color(0xFF8BF5E6);
  static const Color acentoOscuro = Color(0xFF1B877F);
  static const Color oro = Color(0xFFF8CA63);
  static const Color azul = Color(0xFF6DB9FF);
  static const Color violeta = Color(0xFFB993FF);
  static const Color rojo = Color(0xFFF57A7A);
  static const Color rosa = Color(0xFFFF8FC4);

  // Tablero por defecto: menta y pizarra (identidad propia).
  static const Color casillaClara = Color(0xFFE8F5F0);
  static const Color casillaOscura = Color(0xFF5CA69C);
  static const Color casillaSel = Color(0xFFF9EC7C);
  static const Color casillaUltima = Color(0xFFBFE08A);
  static const Color casillaAtaque = Color(0xFFF27A7A);

  // Colores de valoración para juegos de deducción (Ecuación / Mastermind).
  static const Color exacto = Color(0xFF4FD6C8);
  static const Color presente = Color(0xFFF3B44B);
  static const Color ausente = Color(0xFF2C334A);

  static const LinearGradient degradadoHero = LinearGradient(
    colors: [Color(0xFF1D7F86), Color(0xFF2D3A70), Color(0xFF151926)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient degradadoVerde = LinearGradient(
    colors: [Color(0xFF8BF5E6), Color(0xFF3FC9BC), Color(0xFF1F9A93)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient degradadoVioleta = LinearGradient(
    colors: [Color(0xFFC9A6FF), Color(0xFF7C5CE0), Color(0xFF423A8C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient degradadoOro = LinearGradient(
    colors: [Color(0xFFFDE29B), Color(0xFFF2B34B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient degradadoAzul = LinearGradient(
    colors: [Color(0xFF9BD4FF), Color(0xFF4B86E8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient degradadoCoral = LinearGradient(
    colors: [Color(0xFFFFA68A), Color(0xFFF46B8E), Color(0xFFB54384)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient degradadoTarjeta = LinearGradient(
    colors: [Color(0xFF232A40), Color(0xFF1C2133)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient degradadoDe(Color color) => LinearGradient(
        colors: [
          color.withValues(alpha: 0.95),
          Color.lerp(color, Colors.white, 0.2)!.withValues(alpha: 0.72),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static List<BoxShadow> sombraDe(Color color, {double blur = 18}) => [
        BoxShadow(
          color: color.withValues(alpha: 0.28),
          blurRadius: blur,
          offset: const Offset(0, 6),
        ),
      ];
}

ThemeData temaDe(Brightness brillo) {
  final esquema = ColorScheme.fromSeed(
    seedColor: TemaApp.acento,
    brightness: brillo,
    surface: TemaApp.superficie,
    primary: TemaApp.acento,
    onPrimary: Colors.black,
  );
  return ThemeData(
    useMaterial3: true,
    fontFamily: GoogleFonts.nunito().fontFamily,
    colorScheme: esquema,
    scaffoldBackgroundColor: TemaApp.fondo,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.macOS: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
      },
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: TemaApp.fondoProfundo,
      foregroundColor: TemaApp.texto,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: TemaApp.texto,
        fontSize: 20,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.4,
      ),
    ),
    cardTheme: CardThemeData(
      color: TemaApp.superficie,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: TemaApp.borde, width: 1),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: TemaApp.acento,
        foregroundColor: Colors.black,
        elevation: 4,
        shadowColor: TemaApp.acentoOscuro,
        disabledBackgroundColor: TemaApp.superficie3,
        disabledForegroundColor: TemaApp.textoSec,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: TemaApp.texto,
        backgroundColor: TemaApp.superficie2,
        side: const BorderSide(color: TemaApp.bordeClaro),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: TemaApp.superficie,
      selectedColor: TemaApp.acento.withValues(alpha: 0.22),
      side: const BorderSide(color: TemaApp.borde),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30),
      ),
      labelStyle: const TextStyle(
          fontSize: 12.5, fontWeight: FontWeight.w700, color: TemaApp.textoSec),
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: TemaApp.superficie2,
      labelStyle: const TextStyle(color: TemaApp.textoSec),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: TemaApp.borde),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: TemaApp.acento, width: 2),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: TemaApp.superficie2,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(26),
        side: const BorderSide(color: TemaApp.bordeClaro),
      ),
      titleTextStyle: const TextStyle(
        color: TemaApp.texto, fontSize: 21, fontWeight: FontWeight.w800),
      contentTextStyle: const TextStyle(color: TemaApp.textoSec, fontSize: 15),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: TemaApp.superficie2,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: TemaApp.bordeClaro,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
    ),
    dividerTheme: const DividerThemeData(color: TemaApp.borde, space: 1),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        color: TemaApp.texto, fontSize: 32, fontWeight: FontWeight.w800,
        letterSpacing: -0.9),
      headlineMedium: TextStyle(
        color: TemaApp.texto, fontSize: 25, fontWeight: FontWeight.w800,
        letterSpacing: -0.6),
      titleLarge: TextStyle(
        color: TemaApp.texto, fontSize: 19, fontWeight: FontWeight.w800),
      titleMedium: TextStyle(
        color: TemaApp.texto, fontSize: 16, fontWeight: FontWeight.w700),
      bodyLarge: TextStyle(color: TemaApp.texto, fontSize: 15),
      bodyMedium: TextStyle(color: TemaApp.textoSec, fontSize: 13.5),
      bodySmall: TextStyle(color: TemaApp.textoSec, fontSize: 12),
      labelLarge: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
    ),
  );
}
