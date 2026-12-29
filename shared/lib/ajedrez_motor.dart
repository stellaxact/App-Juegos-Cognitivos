import 'dart:math';

/// Representa una jugada de ajedrez entre dos casillas (0..63) con promoción opcional ('Q', 'R', 'B', 'N').
class Jugada {
  const Jugada(this.desde, this.hasta, {this.promo});

  final int desde;
  final int hasta;
  final String? promo;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Jugada &&
          runtimeType == other.runtimeType &&
          desde == other.desde &&
          hasta == other.hasta &&
          promo == other.promo;

  @override
  int get hashCode => desde.hashCode ^ hasta.hashCode ^ promo.hashCode;

  @override
  String toString() => '$desde->$hasta${promo != null ? '=$promo' : ''}';
}

enum NivelBot {
  novato('Novato', 600),
  intermedio('Intermedio', 1100),
  maestro('Maestro', 1700),
  granMaestro('Gran Maestro', 2200);

  const NivelBot(this.nombre, this.elo);
  final String nombre;
  final int elo;
}

class NivelBotInfo {
  const NivelBotInfo(this.nivel, this.nombre, this.elo);
  final NivelBot nivel;
  final String nombre;
  final int elo;
}

class RetoAjedrez {
  const RetoAjedrez({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.dificultad,
    required this.pista,
    required this.fen,
    required this.solucion,
  });

  final String id;
  final String titulo;
  final String descripcion;
  final String dificultad;
  final String pista;
  final String fen;
  final Jugada solucion;
}

NivelBot botParaNivel(int nivel) {
  if (nivel <= 5) return NivelBot.novato;
  if (nivel <= 10) return NivelBot.intermedio;
  if (nivel <= 15) return NivelBot.maestro;
  return NivelBot.granMaestro;
}

bool esBlanco(String? p) => p != null && p.startsWith('w');

/// Estado completo de un tablero de ajedrez.
class EstadoAjedrez {
  EstadoAjedrez({
    required this.t,
    required this.blancas,
    required this.derechos,
    this.ep,
    this.medioTurno = 0,
    this.turno = 1,
  });

  /// 64 casillas: 0 = a8, 7 = h8, 56 = a1, 63 = h1.
  /// Piezas: 'wP', 'wN', 'wB', 'wR', 'wQ', 'wK', 'bP', 'bN', etc. o null.
  List<String?> t;
  bool blancas;
  Set<String> derechos;
  int? ep;
  int medioTurno;
  int turno;

  factory EstadoAjedrez.inicial() {
    return EstadoAjedrez.desdeFen(
        'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1');
  }

  factory EstadoAjedrez.desdeFen(String fen) {
    final partes = fen.trim().split(RegExp(r'\s+'));
    final tableroStr = partes[0];
    final turnoStr = partes.length > 1 ? partes[1] : 'w';
    final derechosStr = partes.length > 2 ? partes[2] : '-';
    final epStr = partes.length > 3 ? partes[3] : '-';
    final medioStr = partes.length > 4 ? partes[4] : '0';
    final turnoNumStr = partes.length > 5 ? partes[5] : '1';

    final t = List<String?>.filled(64, null);
    final filas = tableroStr.split('/');
    for (var r = 0; r < 8 && r < filas.length; r++) {
      var c = 0;
      for (var i = 0; i < filas[r].length; i++) {
        final char = filas[r][i];
        if (RegExp(r'[1-8]').hasMatch(char)) {
          c += int.parse(char);
        } else {
          if (c < 8) {
            final esB = char == char.toUpperCase();
            final tipo = char.toUpperCase();
            t[r * 8 + c] = '${esB ? 'w' : 'b'}$tipo';
            c++;
          }
        }
      }
    }

    final blancas = turnoStr == 'w';
    final derechos = <String>{};
    if (derechosStr != '-') {
      for (var i = 0; i < derechosStr.length; i++) {
        derechos.add(derechosStr[i]);
      }
    }

    int? ep;
    if (epStr != '-') {
      ep = casillaDesdeNombre(epStr);
    }

    final medioTurno = int.tryParse(medioStr) ?? 0;
    final turno = int.tryParse(turnoNumStr) ?? 1;

    return EstadoAjedrez(
      t: t,
      blancas: blancas,
      derechos: derechos,
      ep: ep,
      medioTurno: medioTurno,
      turno: turno,
    );
  }

  static String nombreCasilla(int c) {
    final col = c % 8;
    final fila = 8 - (c ~/ 8);
    return '${'abcdefgh'[col]}$fila';
  }

  static int? casillaDesdeNombre(String s) {
    if (s.length != 2) return null;
    final col = 'abcdefgh'.indexOf(s[0]);
    final fila = int.tryParse(s[1]);
    if (col == -1 || fila == null || fila < 1 || fila > 8) return null;
    return (8 - fila) * 8 + col;
  }

  String aFen() {
    final sb = StringBuffer();
    for (var r = 0; r < 8; r++) {
      var vacias = 0;
      for (var c = 0; c < 8; c++) {
        final p = t[r * 8 + c];
        if (p == null) {
          vacias++;
        } else {
          if (vacias > 0) {
            sb.write(vacias);
            vacias = 0;
          }
          final esB = esBlanco(p);
          final tipo = p[1];
          sb.write(esB ? tipo : tipo.toLowerCase());
        }
      }
      if (vacias > 0) sb.write(vacias);
      if (r < 7) sb.write('/');
    }

    sb.write(blancas ? ' w ' : ' b ');
    if (derechos.isEmpty) {
      sb.write('-');
    } else {
      final orden = ['K', 'Q', 'k', 'q'];
      for (final d in orden) {
        if (derechos.contains(d)) sb.write(d);
      }
    }

    sb.write(' ');
    if (ep == null) {
      sb.write('-');
    } else {
      sb.write(nombreCasilla(ep!));
    }

    sb.write(' $medioTurno $turno');
    return sb.toString();
  }

  EstadoAjedrez copia() {
    return EstadoAjedrez(
      t: List<String?>.from(t),
      blancas: blancas,
      derechos: Set<String>.from(derechos),
      ep: ep,
      medioTurno: medioTurno,
      turno: turno,
    );
  }

  bool enJaque([bool? turnoBlanco]) {
    final b = turnoBlanco ?? blancas;
    final reyTipo = b ? 'wK' : 'bK';
    int reyPos = -1;
    for (var i = 0; i < 64; i++) {
      if (t[i] == reyTipo) {
        reyPos = i;
        break;
      }
    }
    if (reyPos == -1) return true;
    return esCasillaAtacada(reyPos, !b);
  }

  bool enReyCapturada(String color) {
    return enJaque(color == 'w');
  }

  bool esCasillaAtacada(int sq, bool atacanteBlanco) {
    final r = sq ~/ 8;
    final c = sq % 8;

    // Peones atacantes
    final dirP = atacanteBlanco ? 1 : -1;
    final rP = r + dirP;
    if (rP >= 0 && rP < 8) {
      for (final dc in [-1, 1]) {
        final cP = c + dc;
        if (cP >= 0 && cP < 8) {
          final p = t[rP * 8 + cP];
          if (p != null && esBlanco(p) == atacanteBlanco && p[1] == 'P') {
            return true;
          }
        }
      }
    }

    // Caballos
    const SaltosCaballo = [
      [-2, -1], [-2, 1], [-1, -2], [-1, 2],
      [1, -2], [1, 2], [2, -1], [2, 1]
    ];
    for (final s in SaltosCaballo) {
      final nr = r + s[0];
      final nc = c + s[1];
      if (nr >= 0 && nr < 8 && nc >= 0 && nc < 8) {
        final p = t[nr * 8 + nc];
        if (p != null && esBlanco(p) == atacanteBlanco && p[1] == 'N') {
          return true;
        }
      }
    }

    // Rey
    for (var dr = -1; dr <= 1; dr++) {
      for (var dc = -1; dc <= 1; dc++) {
        if (dr == 0 && dc == 0) continue;
        final nr = r + dr;
        final nc = c + dc;
        if (nr >= 0 && nr < 8 && nc >= 0 && nc < 8) {
          final p = t[nr * 8 + nc];
          if (p != null && esBlanco(p) == atacanteBlanco && p[1] == 'K') {
            return true;
          }
        }
      }
    }

    // Lineas rectas (Torre, Dama)
    const DirsR = [[-1, 0], [1, 0], [0, -1], [0, 1]];
    for (final d in DirsR) {
      var nr = r + d[0];
      var nc = c + d[1];
      while (nr >= 0 && nr < 8 && nc >= 0 && nc < 8) {
        final p = t[nr * 8 + nc];
        if (p != null) {
          if (esBlanco(p) == atacanteBlanco && (p[1] == 'R' || p[1] == 'Q')) {
            return true;
          }
          break;
        }
        nr += d[0];
        nc += d[1];
      }
    }

    // Diagonales (Alfil, Dama)
    const DirsB = [[-1, -1], [-1, 1], [1, -1], [1, 1]];
    for (final d in DirsB) {
      var nr = r + d[0];
      var nc = c + d[1];
      while (nr >= 0 && nr < 8 && nc >= 0 && nc < 8) {
        final p = t[nr * 8 + nc];
        if (p != null) {
          if (esBlanco(p) == atacanteBlanco && (p[1] == 'B' || p[1] == 'Q')) {
            return true;
          }
          break;
        }
        nr += d[0];
        nc += d[1];
      }
    }

    return false;
  }

  List<int> destinos(int sq) {
    final p = t[sq];
    if (p == null || esBlanco(p) != blancas) return [];
    return jugadasLegales()
        .where((j) => j.desde == sq)
        .map((j) => j.hasta)
        .toSet()
        .toList();
  }

  List<Jugada> movimientosLegales() => jugadasLegales();

  List<Jugada> jugadasLegales() {
    final seudolegales = _generarSeudolegales();
    final resultado = <Jugada>[];
    final mover = blancas;
    for (final j in seudolegales) {
      final c = copia();
      c._aplicarSeudolegal(j);
      if (!c.enJaque(mover)) {
        resultado.add(j);
      }
    }
    return resultado;
  }

  List<Jugada> _generarSeudolegales() {
    final lista = <Jugada>[];
    for (var sq = 0; sq < 64; sq++) {
      final p = t[sq];
      if (p == null || esBlanco(p) != blancas) continue;
      final r = sq ~/ 8;
      final c = sq % 8;
      final tipo = p[1];

      if (tipo == 'P') {
        final dir = blancas ? -1 : 1;
        final filaPromo = blancas ? 0 : 7;
        final filaSalida = blancas ? 6 : 1;

        // Avance simple
        final r1 = r + dir;
        if (r1 >= 0 && r1 < 8 && t[r1 * 8 + c] == null) {
          final sq1 = r1 * 8 + c;
          if (r1 == filaPromo) {
            for (final pr in ['Q', 'R', 'B', 'N']) {
              lista.add(Jugada(sq, sq1, promo: '${blancas ? 'w' : 'b'}$pr'));
            }
          } else {
            lista.add(Jugada(sq, sq1));
            // Doble avance
            final r2 = r + 2 * dir;
            if (r == filaSalida && t[r2 * 8 + c] == null) {
              lista.add(Jugada(sq, r2 * 8 + c));
            }
          }
        }

        // Capturas
        for (final dc in [-1, 1]) {
          final cCap = c + dc;
          if (cCap >= 0 && cCap < 8) {
            final sqCap = r1 * 8 + cCap;
            final pDest = t[sqCap];
            final esEP = ep == sqCap;
            if ((pDest != null && esBlanco(pDest) != blancas) || esEP) {
              if (r1 == filaPromo) {
                for (final pr in ['Q', 'R', 'B', 'N']) {
                  lista.add(Jugada(sq, sqCap, promo: '${blancas ? 'w' : 'b'}$pr'));
                }
              } else {
                lista.add(Jugada(sq, sqCap));
              }
            }
          }
        }
      } else if (tipo == 'N') {
        const Saltos = [
          [-2, -1], [-2, 1], [-1, -2], [-1, 2],
          [1, -2], [1, 2], [2, -1], [2, 1]
        ];
        for (final s in Saltos) {
          final nr = r + s[0];
          final nc = c + s[1];
          if (nr >= 0 && nr < 8 && nc >= 0 && nc < 8) {
            final dest = nr * 8 + nc;
            final pDest = t[dest];
            if (pDest == null || esBlanco(pDest) != blancas) {
              lista.add(Jugada(sq, dest));
            }
          }
        }
      } else if (tipo == 'K') {
        for (var dr = -1; dr <= 1; dr++) {
          for (var dc = -1; dc <= 1; dc++) {
            if (dr == 0 && dc == 0) continue;
            final nr = r + dr;
            final nc = c + dc;
            if (nr >= 0 && nr < 8 && nc >= 0 && nc < 8) {
              final dest = nr * 8 + nc;
              final pDest = t[dest];
              if (pDest == null || esBlanco(pDest) != blancas) {
                lista.add(Jugada(sq, dest));
              }
            }
          }
        }

        // Enroques
        if (!enJaque()) {
          if (blancas) {
            if (derechos.contains('K') && t[61] == null && t[62] == null) {
              if (!esCasillaAtacada(61, false) && !esCasillaAtacada(62, false)) {
                lista.add(const Jugada(60, 62));
              }
            }
            if (derechos.contains('Q') && t[59] == null && t[58] == null && t[57] == null) {
              if (!esCasillaAtacada(59, false) && !esCasillaAtacada(58, false)) {
                lista.add(const Jugada(60, 58));
              }
            }
          } else {
            if (derechos.contains('k') && t[5] == null && t[6] == null) {
              if (!esCasillaAtacada(5, true) && !esCasillaAtacada(6, true)) {
                lista.add(const Jugada(4, 6));
              }
            }
            if (derechos.contains('q') && t[3] == null && t[2] == null && t[1] == null) {
              if (!esCasillaAtacada(3, true) && !esCasillaAtacada(2, true)) {
                lista.add(const Jugada(4, 2));
              }
            }
          }
        }
      } else {
        // Lineas rectas / Diagonales
        final dirs = <List<int>>[];
        if (tipo == 'R' || tipo == 'Q') {
          dirs.addAll([[-1, 0], [1, 0], [0, -1], [0, 1]]);
        }
        if (tipo == 'B' || tipo == 'Q') {
          dirs.addAll([[-1, -1], [-1, 1], [1, -1], [1, 1]]);
        }
        for (final d in dirs) {
          var nr = r + d[0];
          var nc = c + d[1];
          while (nr >= 0 && nr < 8 && nc >= 0 && nc < 8) {
            final dest = nr * 8 + nc;
            final pDest = t[dest];
            if (pDest == null) {
              lista.add(Jugada(sq, dest));
            } else {
              if (esBlanco(pDest) != blancas) {
                lista.add(Jugada(sq, dest));
              }
              break;
            }
            nr += d[0];
            nc += d[1];
          }
        }
      }
    }
    return lista;
  }

  void _aplicarSeudolegal(Jugada j) {
    final p = t[j.desde];
    if (p == null) return;
    final esB = esBlanco(p);
    final tipo = p[1];

    medioTurno = tipo == 'P' || t[j.hasta] != null ? 0 : medioTurno + 1;

    // En passant capture
    if (tipo == 'P' && j.hasta == ep) {
      final dir = esB ? 1 : -1;
      t[j.hasta + dir * 8] = null;
    }

    // Actualizar casilla ep
    if (tipo == 'P' && (j.desde - j.hasta).abs() == 16) {
      ep = (j.desde + j.hasta) ~/ 2;
    } else {
      ep = null;
    }

    // Enroque mover torre
    if (tipo == 'K') {
      if (esB) {
        derechos.remove('K');
        derechos.remove('Q');
        if (j.desde == 60 && j.hasta == 62) {
          t[61] = 'wR';
          t[63] = null;
        } else if (j.desde == 60 && j.hasta == 58) {
          t[59] = 'wR';
          t[56] = null;
        }
      } else {
        derechos.remove('k');
        derechos.remove('q');
        if (j.desde == 4 && j.hasta == 6) {
          t[5] = 'bR';
          t[7] = null;
        } else if (j.desde == 4 && j.hasta == 2) {
          t[3] = 'bR';
          t[0] = null;
        }
      }
    }

    // Remover derechos de enroque al mover o capturar torres
    if (j.desde == 63 || j.hasta == 63) derechos.remove('K');
    if (j.desde == 56 || j.hasta == 56) derechos.remove('Q');
    if (j.desde == 7 || j.hasta == 7) derechos.remove('k');
    if (j.desde == 0 || j.hasta == 0) derechos.remove('q');

    t[j.hasta] = j.promo ?? p;
    t[j.desde] = null;

    blancas = !blancas;
    if (blancas) turno++; // el número de jugada avanza tras mover las negras
  }

  void aplicar(int desde, int hasta, {String? promo}) {
    hacer(desde, hasta, promo: promo);
  }

  bool hacer(int desde, int hasta, {String? promo}) {
    final legales = jugadasLegales();
    Jugada? match;
    for (final j in legales) {
      if (j.desde == desde && j.hasta == hasta) {
        if (promo == null || j.promo == promo || j.promo?.endsWith(promo[promo.length - 1]) == true) {
          match = j;
          break;
        }
      }
    }
    if (match == null) return false;
    _aplicarSeudolegal(match);
    return true;
  }

  /// Tablas que no dependen de las jugadas disponibles: 50 jugadas sin
  /// capturas ni peones, o material insuficiente para dar mate.
  bool get tablasPorReglas => medioTurno >= 100 || materialInsuficiente;

  bool get materialInsuficiente {
    var caballos = 0;
    final coloresAlfil = <int>[];
    for (var i = 0; i < 64; i++) {
      switch (t[i]?[1]) {
        case null || 'K':
          break;
        case 'N':
          caballos++;
        case 'B':
          coloresAlfil.add((i ~/ 8 + i % 8) % 2);
        default:
          return false;
      }
    }
    if (caballos + coloresAlfil.length <= 1) return true;
    return caballos == 0 && coloresAlfil.toSet().length == 1;
  }

  String estado() {
    final legales = jugadasLegales();
    final jaque = enJaque();
    if (legales.isEmpty) {
      return jaque ? 'jaque mate' : 'tablas';
    }
    if (tablasPorReglas) return 'tablas';
    if (jaque) return 'jaque';
    return blancas ? 'blancas' : 'negras';
  }

  bool terminado() {
    final st = estado();
    return st == 'jaque mate' || st == 'tablas';
  }
}

List<Jugada> matesEnUna(EstadoAjedrez e) {
  final resultado = <Jugada>[];
  for (final j in e.jugadasLegales()) {
    final c = e.copia();
    if (c.hacer(j.desde, j.hasta, promo: j.promo) && c.estado() == 'jaque mate') {
      resultado.add(j);
    }
  }
  return resultado;
}

Jugada? mejorJugada(EstadoAjedrez e, NivelBot nivel, {Random? azar, int? limiteMs}) {
  final legales = e.jugadasLegales();
  if (legales.isEmpty) return null;
  final r = azar ?? Random();

  // Buscar jaque mate inmediato
  for (final j in legales) {
    final c = e.copia();
    if (c.hacer(j.desde, j.hasta, promo: j.promo) && c.estado() == 'jaque mate') {
      return j;
    }
  }

  if (nivel == NivelBot.novato) {
    return legales[r.nextInt(legales.length)];
  }

  final profundidad = switch (nivel) {
    NivelBot.novato || NivelBot.intermedio => 1,
    NivelBot.maestro => 2,
    NivelBot.granMaestro => 4,
  };
  return _Buscador(
    limiteMs ?? 2500,
    // El Intermedio solo mira su propia jugada: puede dejarse capturar piezas.
    quietud: nivel != NivelBot.intermedio,
  ).elegir(e, legales..shuffle(r), profundidad);
}

const _valores = {'P': 100, 'N': 320, 'B': 330, 'R': 500, 'Q': 900, 'K': 0};
const _puntosMate = 100000;

class _SinTiempo implements Exception {
  const _SinTiempo();
}

/// Búsqueda negamax con poda alfa-beta, profundización iterativa y quietud.
class _Buscador {
  _Buscador(this.limiteMs, {required this.quietud});

  final int limiteMs;
  final bool quietud;
  final _crono = Stopwatch()..start();

  void _comprobarTiempo() {
    if (_crono.elapsedMilliseconds > limiteMs) throw const _SinTiempo();
  }

  /// Devuelve la mejor jugada de la última profundidad completada.
  Jugada elegir(EstadoAjedrez e, List<Jugada> legales, int profundidad) {
    var orden = legales;
    try {
      for (var p = 1; p <= profundidad; p++) {
        var alfa = -_puntosMate * 2;
        var mejor = orden.first;
        for (final j in orden) {
          final c = e.copia().._aplicarSeudolegal(j);
          final v = -_negamax(c, p - 1, -_puntosMate * 2, -alfa, 1);
          if (v > alfa) {
            alfa = v;
            mejor = j;
          }
        }
        // La mejor va primero en la siguiente vuelta: poda mucho más.
        orden = [mejor, ...orden.where((j) => j != mejor)];
      }
    } on _SinTiempo {
      // Se queda con la última profundidad terminada.
    }
    return orden.first;
  }

  int _negamax(EstadoAjedrez e, int prof, int alfa, int beta, int ply) {
    _comprobarTiempo();
    if (e.tablasPorReglas) return 0;
    if (prof == 0) return quietud ? _quietud(e, alfa, beta, 6) : _evaluar(e);
    var hayLegal = false;
    for (final j in _ordenar(e, e._generarSeudolegales())) {
      final c = e.copia().._aplicarSeudolegal(j);
      if (c.enJaque(e.blancas)) continue;
      hayLegal = true;
      final v = -_negamax(c, prof - 1, -beta, -alfa, ply + 1);
      if (v >= beta) return v;
      if (v > alfa) alfa = v;
    }
    if (!hayLegal) return e.enJaque() ? -_puntosMate + ply : 0;
    return alfa;
  }

  /// Sigue solo las capturas para no valorar a mitad de un cambio de piezas.
  int _quietud(EstadoAjedrez e, int alfa, int beta, int prof) {
    _comprobarTiempo();
    final base = _evaluar(e);
    if (base >= beta || prof == 0) return base;
    if (base > alfa) alfa = base;
    final capturas = e._generarSeudolegales().where((j) => e.t[j.hasta] != null);
    for (final j in _ordenar(e, capturas)) {
      final c = e.copia().._aplicarSeudolegal(j);
      if (c.enJaque(e.blancas)) continue;
      final v = -_quietud(c, -beta, -alfa, prof - 1);
      if (v >= beta) return v;
      if (v > alfa) alfa = v;
    }
    return alfa;
  }

  /// Primero las capturas más valiosas hechas con la pieza más barata.
  List<Jugada> _ordenar(EstadoAjedrez e, Iterable<Jugada> jugadas) {
    int peso(Jugada j) {
      final victima = e.t[j.hasta];
      return (victima == null
              ? 0
              : 10 * _valores[victima[1]]! - _valores[e.t[j.desde]![1]]!) +
          (j.promo == null ? 0 : 5 * _valores[j.promo![1]]!);
    }

    final conPeso = [for (final j in jugadas) (peso(j), j)]
      ..sort((a, b) => b.$1.compareTo(a.$1));
    return [for (final (_, j) in conPeso) j];
  }
}

/// Material más un pequeño premio por centro y avance de peones, desde el
/// punto de vista del bando que mueve.
int _evaluar(EstadoAjedrez e) {
  var total = 0;
  for (var i = 0; i < 64; i++) {
    final p = e.t[i];
    if (p == null) continue;
    final f = i ~/ 8, c = i % 8;
    final blanca = esBlanco(p);
    final centro = 6 - ((2 * f - 7).abs() + (2 * c - 7).abs()) ~/ 2;
    final v = _valores[p[1]]! +
        switch (p[1]) {
          'P' => (blanca ? 6 - f : f - 1) * 5 + centro * 2,
          'N' || 'B' => centro * 5,
          'K' => -centro * 3,
          _ => centro,
        };
    total += blanca ? v : -v;
  }
  return e.blancas ? total : -total;
}

const retosAjedrez = <RetoAjedrez>[
  RetoAjedrez(
    id: 'tonteria',
    titulo: 'Mate de la tontería',
    descripcion: 'Aprovecha la apertura débil para dar mate en una jugada con la dama.',
    dificultad: 'Fácil',
    pista: 'Mueve la dama a la diagonal expuesta del rey.',
    fen: 'rnbqkbnr/pppp1ppp/8/4p3/6P1/5P2/PPPPP2P/RNBQKBNR b KQkq g3 0 2',
    solucion: Jugada(3, 39), // d8 (3) -> h4 (39)
  ),
  RetoAjedrez(
    id: 'dama-esquina',
    titulo: 'Dama en la esquina',
    descripcion: 'Da jaque mate con la dama encorralando al rey.',
    dificultad: 'Fácil',
    pista: 'Acapara las casillas de escape del rey.',
    fen: 'k7/8/1K6/Q7/8/8/8/8 w - - 0 1',
    solucion: Jugada(24, 8), // a5 (24) -> a7 (8)
  ),
  RetoAjedrez(
    id: 'pasillo',
    titulo: 'Mate del pasillo',
    descripcion: 'La torre ataca al rey atrapado tras sus propios peones.',
    dificultad: 'Fácil',
    pista: 'Lleva la torre a la octava fila.',
    fen: '6k1/5ppp/8/8/8/8/8/1R4K1 w - - 0 1',
    solucion: Jugada(57, 1), // b1 (57) -> b8 (1)
  ),
  RetoAjedrez(
    id: 'pastor',
    titulo: 'Mate del pastor',
    descripcion: 'Jaque mate rápido sobre el peón f7.',
    dificultad: 'Fácil',
    pista: 'Ataca f7 con la dama.',
    fen: 'r1bqkb1r/pppp1ppp/2n5/4p3/2B1P3/5Q2/PPPP1PPP/RNB1K1NR w KQkq - 0 1',
    solucion: Jugada(45, 13), // f3 (45) -> f7 (13)
  ),
  RetoAjedrez(
    id: 'alfil-torre',
    titulo: 'Alfil y torre coordinados',
    descripcion: 'Combina el alfil y la torre para cerrar el escape.',
    dificultad: 'Medio',
    pista: 'Invade con la torre la última fila.',
    fen: '6k1/5p1p/6p1/8/8/8/1B6/3R2K1 w - - 0 1',
    solucion: Jugada(59, 3), // d1 (59) -> d8 (3)
  ),
  RetoAjedrez(
    id: 'caballo-doble',
    titulo: 'Jaque del caballo',
    descripcion: 'El caballo salta sobre la defensa.',
    dificultad: 'Medio',
    pista: 'Busca el jaque de caballo a c7.',
    fen: 'kr6/pp6/8/2KN4/8/8/8/8 w - - 0 1',
    solucion: Jugada(27, 10), // d5 (27) -> c7 (10)
  ),
  RetoAjedrez(
    id: 'dama-pasillo',
    titulo: 'Dama en el pasillo',
    descripcion: 'La dama entra en la fila trasera.',
    dificultad: 'Fácil',
    pista: 'Entra con la dama a d8.',
    fen: '6k1/5ppp/8/8/8/8/8/3Q2K1 w - - 0 1',
    solucion: Jugada(59, 3), // d1 (59) -> d8 (3)
  ),
  RetoAjedrez(
    id: 'dos-torres',
    titulo: 'Escalera de dos torres',
    descripcion: 'Corta las filas de escape del rey enemigo.',
    dificultad: 'Fácil',
    pista: 'Cierra la fila a5 con la torre.',
    fen: 'k7/8/1R6/2R5/8/8/8/4K3 w - - 0 1',
    solucion: Jugada(26, 24), // c5 (26) -> a5 (24)
  ),
  RetoAjedrez(
    id: 'rey-dama',
    titulo: 'Apoyo del rey',
    descripcion: 'El rey blanco sostiene el golpe definitivo de la dama.',
    dificultad: 'Medio',
    pista: 'Coloca la dama frente al rey en b7.',
    fen: 'k7/8/2K5/8/8/8/1Q6/8 w - - 0 1',
    solucion: Jugada(49, 9), // b2 (49) -> b7 (9)
  ),
  RetoAjedrez(
    id: 'enfilada-mate',
    titulo: 'Batería de gran diagonal',
    descripcion: 'Batería de dama y alfil apuntando al rey.',
    dificultad: 'Medio',
    pista: 'Avanza la dama a h7.',
    fen: '5rk1/5pp1/8/8/8/3Q4/2B5/6K1 w - - 0 1',
    solucion: Jugada(43, 15), // d3 (43) -> h7 (15)
  ),
  RetoAjedrez(
    id: 'beso-muerte',
    titulo: 'El beso de la muerte',
    descripcion: 'La dama se coloca justo al lado del rey con apoyo del alfil.',
    dificultad: 'Difícil',
    pista: 'Captura en f7 con la dama.',
    fen: 'r1bqk2r/pppp1ppp/2n5/4p3/2B1P3/5Q2/PPPP1PPP/RNB1K2R w KQkq - 0 1',
    solucion: Jugada(45, 13), // f3 (45) -> f7 (13)
  ),
];
