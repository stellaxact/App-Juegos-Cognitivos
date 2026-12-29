import 'dart:math';
import 'package:flutter/material.dart';
import 'package:app_juego_cognitivo/theme.dart';
import 'juegos/ajedrez_motor.dart';
import 'juegos/nerdle_motor.dart';

/// Un reto concreto de cualquiera de los juegos.
class Reto {
  const Reto({
    required this.id,
    required this.juego,
    required this.titulo,
    required this.descripcion,
    required this.dificultad,
    required this.pista,
    this.datos = const {},
  });

  final String id;
  final String juego;
  final String titulo;
  final String descripcion;
  final String dificultad;
  final String pista;
  final Map<String, Object?> datos;
}

IconData iconoJuego(String juego) => switch (juego) {
      'Sudoku' => Icons.emoji_events_rounded,
      'Ajedrez' => Icons.sports_esports_rounded,
      'Ecuación' => Icons.calculate_outlined,
      '2048' => Icons.grid_3x3_rounded,
      'Torres de Hanoi' => Icons.layers_rounded,
      'Cálculo mental' => Icons.add_circle_outline_rounded,
      'Mastermind' => Icons.key_rounded,
      'Memoria numérica' => Icons.psychology_alt_rounded,
      'Kakuro' => Icons.local_offer_rounded,
      'Nonogram' => Icons.grid_on_rounded,
      'KenKen' => Icons.exposure_plus_1_rounded,
      'Crucigramas matemáticos' => Icons.assignment_rounded,
      'Secuencias y patrones' => Icons.timeline_rounded,
      'Acertijos matemáticos' => Icons.lightbulb_rounded,
      _ => Icons.bolt_rounded,
    };

Color colorJuego(String juego) => switch (juego) {
      'Sudoku' => TemaApp.acento,
      'Ajedrez' => TemaApp.oro,
      'Ecuación' => TemaApp.acentoClaro,
      '2048' => TemaApp.azul,
      'Torres de Hanoi' => TemaApp.violeta,
      'Cálculo mental' => TemaApp.acentoClaro,
      'Mastermind' => TemaApp.rojo,
      'Memoria numérica' => TemaApp.azul,
      'Kakuro' => TemaApp.rojo,
      'Nonogram' => TemaApp.azul,
      'KenKen' => TemaApp.azul,
      'Crucigramas matemáticos' => TemaApp.acento,
      'Secuencias y patrones' => TemaApp.violeta,
      'Acertijos matemáticos' => TemaApp.oro,
      _ => TemaApp.acento,
    };

final todosLosRetos = <Reto>[
  // Ajedrez: mates en una jugada verificados.
  for (final r in retosAjedrez)
    Reto(
      id: 'ajedrez-${r.id}',
      juego: 'Ajedrez',
      titulo: r.titulo,
      descripcion: r.descripcion,
      dificultad: r.dificultad,
      pista: r.pista,
      datos: {'reto': r},
    ),

  // Ecuación: deducción de la ecuación secreta de 8 caracteres.
  for (final r in retosEcuacion)
    Reto(
      id: 'ecuacion-${r.id}',
      juego: 'Ecuación',
      titulo: r.titulo,
      descripcion: r.descripcion,
      dificultad: r.dificultad,
      pista: r.pista,
      datos: {'reto': r},
    ),

  // Sudoku: tableros fijos con solución única y menos pistas.
  const Reto(
    id: 'sudoku-facil',
    juego: 'Sudoku',
    titulo: 'Tablero despejado',
    descripcion: 'Resuelve un Sudoku fácil con pocas pistas.',
    dificultad: 'Fácil',
    pista: 'Empieza por las filas y columnas con más números.',
    datos: {'dificultad': 'facil', 'nivel': 5},
  ),
  const Reto(
    id: 'sudoku-media',
    juego: 'Sudoku',
    titulo: 'Cuadrícula exigente',
    descripcion: 'Un Sudoku medio con menos de 30 pistas.',
    dificultad: 'Medio',
    pista: 'Busca parejas y números únicos dentro de cada bloque.',
    datos: {'dificultad': 'media', 'nivel': 10},
  ),
  const Reto(
    id: 'sudoku-dificil',
    juego: 'Sudoku',
    titulo: 'Prueba de concentración',
    descripcion: 'Tablero difícil: mínimas pistas iniciales.',
    dificultad: 'Difícil',
    pista: 'Usa eliminación por bloques antes de arriesgar.',
    datos: {'dificultad': 'dificil', 'nivel': 16},
  ),

  // 2048: metas concretas con límite de movimientos.
  const Reto(
    id: '2048-256',
    juego: '2048',
    titulo: 'Carrera a 256',
    descripcion: 'Alcanza la ficha 256 en 160 movimientos.',
    dificultad: 'Fácil',
    pista: 'Mantén la ficha más grande siempre en una esquina.',
    datos: {'meta': 256, 'limite': 160},
  ),
  const Reto(
    id: '2048-512',
    juego: '2048',
    titulo: 'Asalto a 512',
    descripcion: 'Alcanza la ficha 512 en 300 movimientos.',
    dificultad: 'Difícil',
    pista: 'Construye escaleras ordenadas y evita mezclar filas.',
    datos: {'meta': 512, 'limite': 300},
  ),

  // Torres de Hanoi: movimientos óptimos.
  const Reto(
    id: 'hanoi-4',
    juego: 'Torres de Hanoi',
    titulo: 'Cuatro discos, 15 jugadas',
    descripcion: 'Resuelve 4 discos sin pasar de 15 movimientos.',
    dificultad: 'Fácil',
    pista: 'El mínimo teórico es 2⁴ − 1 = 15 movimientos.',
    datos: {'discos': 4, 'limite': 15},
  ),
  const Reto(
    id: 'hanoi-5',
    juego: 'Torres de Hanoi',
    titulo: 'Cinco discos en orden',
    descripcion: 'Resuelve 5 discos en 31 movimientos o menos.',
    dificultad: 'Medio',
    pista: 'Mueve primero los 4 discos pequeños a la torre central.',
    datos: {'discos': 5, 'limite': 31},
  ),

  // Cálculo mental: rondas con operaciones compuestas.
  const Reto(
    id: 'calculo-agil',
    juego: 'Cálculo mental',
    titulo: 'Reflejos numéricos',
    descripcion: '12 operaciones con sumas, restas y productos.',
    dificultad: 'Fácil',
    pista: 'Descompón los productos en sumas más pequeñas.',
    datos: {'nivel': 5},
  ),
  const Reto(
    id: 'calculo-experto',
    juego: 'Cálculo mental',
    titulo: 'Divisiones y paréntesis',
    descripcion: '12 operaciones con prioridad y divisiones exactas.',
    dificultad: 'Medio',
    pista: 'Resuelve primero paréntesis, productos y divisiones.',
    datos: {'nivel': 10},
  ),
  const Reto(
    id: 'calculo-maestro',
    juego: 'Cálculo mental',
    titulo: 'Sin margen de error',
    descripcion: '12 operaciones complejas con solo 1 error permitido.',
    dificultad: 'Difícil',
    pista: 'Calcula cada término por separado antes de combinar.',
    datos: {'nivel': 17},
  ),

  // Mastermind: códigos secretos fijos.
  const Reto(
    id: 'mastermind-clasico',
    juego: 'Mastermind',
    titulo: 'Código de cuatro cifras',
    descripcion: 'Descubre el código en 8 intentos (cifras 1–5).',
    dificultad: 'Fácil',
    pista: 'Las cuatro cifras son distintas.',
    datos: {'secreto': [3, 1, 4, 2], 'nivel': 3, 'intentos': 8},
  ),
  const Reto(
    id: 'mastermind-cinco',
    juego: 'Mastermind',
    titulo: 'Cinco posiciones',
    descripcion: 'Descubre el código en 8 intentos (cifras 1–9).',
    dificultad: 'Medio',
    pista: 'Fija primero las posiciones con acierto verde.',
    datos: {'secreto': [7, 2, 9, 4, 5], 'nivel': 10, 'intentos': 8},
  ),
  const Reto(
    id: 'mastermind-seis',
    juego: 'Mastermind',
    titulo: 'Seis cifras, poco margen',
    descripcion: 'Descubre el código de seis cifras en 8 intentos.',
    dificultad: 'Difícil',
    pista: 'Cada respuesta verde reduce las posibilidades a la mitad.',
    datos: {'secreto': [5, 8, 1, 6, 3, 9], 'nivel': 15, 'intentos': 8},
  ),

  // Memoria numérica: secuencias fijas.
  const Reto(
    id: 'memoria-corta',
    juego: 'Memoria numérica',
    titulo: 'Cuatro dígitos',
    descripcion: 'Recuerda cuatro dígitos vistos durante 3 segundos.',
    dificultad: 'Fácil',
    pista: 'Agrupa los dígitos en dos parejas.',
    datos: {'secuencia': '4829', 'segundos': 3},
  ),
  const Reto(
    id: 'memoria-media',
    juego: 'Memoria numérica',
    titulo: 'Seis dígitos',
    descripcion: 'Recuerda seis dígitos vistos durante 3 segundos.',
    dificultad: 'Medio',
    pista: 'Repite la secuencia en voz baja en grupos de tres.',
    datos: {'secuencia': '739164', 'segundos': 3},
  ),
  const Reto(
    id: 'memoria-larga',
    juego: 'Memoria numérica',
    titulo: 'Ocho dígitos al vuelo',
    descripcion: 'Recuerda ocho dígitos vistos durante 4 segundos.',
    dificultad: 'Difícil',
    pista: 'Asócialo a un número de teléfono en dos bloques.',
    datos: {'secuencia': '52048713', 'segundos': 4},
  ),
  // Juegos de rejilla y razonamiento: un reto por dificultad.
  for (final juego in [
    'Kakuro',
    'Nonogram',
    'KenKen',
    'Crucigramas matemáticos',
    'Secuencias y patrones',
    'Acertijos matemáticos',
  ])
    for (final (dificultad, nivel) in [
      ('Fácil', 3),
      ('Medio', 10),
      ('Difícil', 18),
    ])
      Reto(
        id: '$juego-$nivel',
        juego: juego,
        titulo: '$juego · $dificultad',
        descripcion: 'Supera un desafío de nivel $nivel.',
        dificultad: dificultad,
        pista: 'Empieza por lo que solo admite una respuesta.',
        datos: {'nivel': nivel},
      ),
];

/// Nombres de los juegos que tienen retos, para el menú de filtros.
final juegosConRetos = [
  for (final j in todosLosRetos.map((r) => r.juego).toSet()) j,
];

/// Filtra los retos por juego ('Todos' devuelve todos).
List<Reto> retosDe(String juego) => juego == 'Todos'
    ? todosLosRetos
    : todosLosRetos.where((r) => r.juego == juego).toList();

/// Escoge un reto al azar, evitando repetir el anterior si es posible.
/// [disponible] permite restringir el sorteo a juegos desbloqueados.
Reto retoAleatorio(
    {String juego = 'Todos', Reto? excluir, bool Function(String)? disponible}) {
  var pool = retosDe(juego);
  if (disponible != null) {
    final filtrados = pool.where((r) => disponible(r.juego)).toList();
    if (filtrados.isNotEmpty) pool = filtrados;
  }
  final candidatos =
      pool.length > 1 && excluir != null
          ? pool.where((r) => r.id != excluir.id).toList()
          : pool;
  return candidatos[Random().nextInt(candidatos.length)];
}
