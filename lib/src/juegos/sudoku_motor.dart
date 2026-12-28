import 'dart:math';

enum Dificultad {
  facil('Fácil', 40, 1),
  media('Media', 32, 2),
  dificil('Difícil', 27, 3);

  const Dificultad(this.nombre, this.pistas, this.factor);
  final String nombre;
  final int pistas; // casillas visibles que se intentan dejar
  final int factor;
}

class Sudoku {
  Sudoku._(this.inicial, this.solucion);
  final List<int> inicial; // 81 casillas, 0 = vacía
  final List<int> solucion;

  /// El mismo nivel y dificultad producen siempre el mismo tablero.
  /// A niveles más altos hay menos pistas visibles y mayor dificultad.
  factory Sudoku.nivel(Dificultad d, int nivel) {
    final pistas = max(22, d.pistas - ((nivel - 1) ~/ 2));
    final azar = Random(d.index * 100000 + nivel * 37);
    List<int> orden() {
      final grupos = [0, 1, 2]..shuffle(azar);
      return [
        for (final g in grupos)
          for (final i in [0, 1, 2]..shuffle(azar)) g * 3 + i
      ];
    }

    final filas = orden(), columnas = orden();
    final numeros = List.generate(9, (i) => i + 1)..shuffle(azar);
    final solucion = [
      for (final f in filas)
        for (final c in columnas) numeros[(f * 3 + f ~/ 3 + c) % 9]
    ];
    final tablero = [...solucion];
    var visibles = 81;
    for (final i in List.generate(81, (i) => i)..shuffle(azar)) {
      if (visibles <= pistas) break;
      final anterior = tablero[i];
      tablero[i] = 0;
      if (contarSoluciones([...tablero]) == 1) {
        visibles--;
      } else {
        tablero[i] = anterior;
      }
    }
    return Sudoku._(tablero, solucion);
  }

  static bool cabe(List<int> t, int i, int n) {
    final f = i ~/ 9, c = i % 9;
    for (var k = 0; k < 9; k++) {
      final caja = (f ~/ 3 * 3 + k ~/ 3) * 9 + c ~/ 3 * 3 + k % 3;
      if (t[f * 9 + k] == n || t[k * 9 + c] == n || t[caja] == n) return false;
    }
    return true;
  }

  /// Cuenta soluciones hasta 2 (suficiente para saber si es única).
  static int contarSoluciones(List<int> t) {
    var mejor = -1;
    var opciones = <int>[];
    for (var i = 0; i < 81; i++) {
      if (t[i] != 0) continue;
      final o = [
        for (var n = 1; n <= 9; n++)
          if (cabe(t, i, n)) n
      ];
      if (mejor == -1 || o.length < opciones.length) {
        mejor = i;
        opciones = o;
      }
    }
    if (mejor == -1) return 1;
    var total = 0;
    for (final n in opciones) {
      t[mejor] = n;
      total += contarSoluciones(t);
      if (total > 1) break;
    }
    t[mejor] = 0;
    return total;
  }
}

int puntuar(Dificultad d, int segundos, int errores, int ayudas) =>
    max(100, 1000 * d.factor - segundos - errores * 50 - ayudas * 100);
