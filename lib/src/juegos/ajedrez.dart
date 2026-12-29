import 'dart:async';
import 'package:flutter/foundation.dart' show compute, kIsWeb;
import 'package:flutter/material.dart';
import 'package:app_juego_cognitivo/theme.dart';
import 'package:app_juego_cognitivo/src/progreso.dart';
import 'package:app_juego_cognitivo/src/widgets.dart';
import '../ayuda.dart';
import '../piezas.dart';
import '../tienda.dart';
import 'ajedrez_motor.dart';

export 'ajedrez_motor.dart'
    show
        EstadoAjedrez,
        Jugada,
        NivelBot,
        NivelBotInfo,
        RetoAjedrez,
        botParaNivel,
        retosAjedrez;

const _glifos = <String, String>{
  'R': '\u265C',
  'N': '\u265E',
  'B': '\u265D',
  'Q': '\u265B',
  'K': '\u265A',
  'P': '\u265F',
};

const _valorPieza = <String, int>{
  'P': 1, 'N': 3, 'B': 3, 'R': 5, 'Q': 9, 'K': 0,
};


enum AjedrezModo { bot, reto }

Jugada? _pensar((EstadoAjedrez, NivelBot) datos) => mejorJugada(
      datos.$1,
      datos.$2,
      limiteMs: kIsWeb ? 650 : null,
    );

class AjedrezPantalla extends StatefulWidget {
  const AjedrezPantalla(
    this.nivel, {
    super.key,
    this.nivelBot,
    this.reto,
    this.retoId,
    this.siguienteReto,
    this.siguiente,
  });

  final int nivel;
  final NivelBot? nivelBot;
  final RetoAjedrez? reto;
  final String? retoId;
  final VoidCallback? siguienteReto;
  final VoidCallback? siguiente;

  @override
  State<AjedrezPantalla> createState() => _AjedrezPantallaEstado();
}

class _AjedrezPantallaEstado extends State<AjedrezPantalla> {
  late EstadoAjedrez e;
  late NivelBot bot;
  late bool ladoHumano;
  int? sel;
  List<int> objetivos = [];
  int? ultimaOrigen, ultimaDestino;
  Set<int> pistaCasillas = const {};
  final historial = <String>[];
  bool pensando = false;
  bool _resultadoMostrado = false;
  /// Resultado de `e.estado()` en caché: calcularlo genera todas las jugadas.
  String _st = 'blancas';
  int _partida = 0;

  AjedrezModo get modo => widget.reto == null ? AjedrezModo.bot : AjedrezModo.reto;

  bool _negras = false, _girado = false, _sinTiempo = false;
  int _segBlancas = 600, _segNegras = 600;
  final _pila = <(EstadoAjedrez, List<String>)>[];
  Timer? _reloj;

  @override
  void dispose() {
    _reloj?.cancel();
    super.dispose();
  }

  /// Reloj de 10 minutos por bando en las partidas contra el bot.
  void _tic(Timer _) {
    if (modo != AjedrezModo.bot || historial.isEmpty || _terminado) return;
    setState(() {
      e.blancas ? _segBlancas-- : _segNegras--;
      _sinTiempo = _segBlancas <= 0 || _segNegras <= 0;
    });
    if (_sinTiempo) _mostrarResultado();
  }

  static String _posicion(EstadoAjedrez x) =>
      x.aFen().split(' ').take(4).join(' ');

  /// Se llama tras cada cambio de posición.
  void _refrescar() {
    _st = e.estado();
    if (_st == 'jaque mate') return;
    // Triple repetición: solo desde la última jugada irreversible.
    final actual = _posicion(e);
    final previas = _pila.reversed
        .take(e.medioTurno)
        .where((p) => _posicion(p.$1) == actual)
        .length;
    if (previas >= 2) _st = 'tablas';
  }

  void _deshacer() {
    if (pensando || _pila.isEmpty || _resultadoMostrado) return;
    setState(() {
      do {
        final (estado, jugadas) = _pila.removeLast();
        e = estado;
        historial
          ..clear()
          ..addAll(jugadas);
      } while (e.blancas != ladoHumano && _pila.isNotEmpty);
      _refrescar();
      sel = null;
      objetivos = [];
      ultimaOrigen = ultimaDestino = null;
      pistaCasillas = const {};
    });
    if (e.blancas != ladoHumano) _jugarBot();
  }

  Widget _controles() {
    String t(int s) => '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Text('♔ ${t(_segBlancas)}   ♚ ${t(_segNegras)}',
                  style: const TextStyle(fontWeight: FontWeight.w800)),
              TextButton.icon(
                  onPressed: _deshacer,
                  icon: const Icon(Icons.undo_rounded),
                  label: const Text('Deshacer')),
              TextButton.icon(
                  onPressed: () => setState(() => _girado = !_girado),
                  icon: const Icon(Icons.flip_camera_android_rounded),
                  label: const Text('Girar')),
              TextButton.icon(
                  onPressed: () {
                    _negras = !_negras;
                    _reiniciar();
                  },
                  icon: const Icon(Icons.swap_horiz_rounded),
                  label: Text(
                      _negras ? 'Jugar con blancas' : 'Jugar con negras')),
            ]),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    bot = widget.nivelBot ?? botParaNivel(widget.nivel);
    _reiniciar();
    _reloj = Timer.periodic(const Duration(seconds: 1), _tic);
  }

  void _reiniciar() {
    setState(() {
      _partida++;
      e = widget.reto == null
          ? EstadoAjedrez.inicial()
          : EstadoAjedrez.desdeFen(widget.reto!.fen);
      ladoHumano = modo == AjedrezModo.bot ? !_negras : e.blancas;
      _pila.clear();
      _segBlancas = _segNegras = 600;
      _sinTiempo = false;
      sel = null;
      objetivos = [];
      ultimaOrigen = ultimaDestino = null;
      pistaCasillas = const {};
      historial.clear();
      pensando = false;
      _resultadoMostrado = false;
      _refrescar();
    });
    progreso.inicio = DateTime.now();
    // Con negras, empieza el bot.
    if (modo == AjedrezModo.bot && !ladoHumano) _jugarBot();
  }

  void _cambiarNivel(NivelBot n) {
    if (n == bot) return;
    setState(() => bot = n);
    _reiniciar();
  }

  bool get _terminado =>
      _sinTiempo || _st == 'jaque mate' || _st == 'tablas';

  String get _estadoTexto {
    final st = _st;
    if (_sinTiempo) return 'Se acabó el tiempo';
    if (pensando) return 'El bot está pensando...';
    if (st == 'jaque mate') {
      return modo == AjedrezModo.reto
          ? '¡Mate! Reto superado'
          : e.blancas != ladoHumano
              ? '¡Jaque mate! Ganaste'
              : 'Jaque mate. Gana el bot';
    }
    if (st == 'jaque') return e.blancas ? '¡Jaque al rey blanco!' : '¡Jaque al rey negro!';
    if (st == 'tablas') return 'Tablas';
    if (modo == AjedrezModo.reto) return 'Tu turno · Encuentra el jaque mate';
    return e.blancas == ladoHumano ? 'Tu turno' : 'Turno del bot';
  }

  Color get _estadoColor {
    if (pensando) return TemaApp.azul;
    final st = _st;
    if (st == 'jaque mate' || st == 'jaque') return TemaApp.rojo;
    if (st == 'tablas') return TemaApp.textoSec;
    return modo == AjedrezModo.reto || e.blancas == ladoHumano
        ? TemaApp.acentoClaro
        : TemaApp.oro;
  }

  void _registrar(int from, int to, String? promo) {
    _pila.add((e.copia(), [...historial]));
    final pieza = e.t[from]!;
    final captura = e.t[to] != null || (pieza[1] == 'P' && e.ep == to);
    final notacion = '${EstadoAjedrez.nombreCasilla(from)}'
        '${captura ? 'x' : '-'}'
        '${EstadoAjedrez.nombreCasilla(to)}'
        '${promo == null ? '' : '=${promo[1]}'}';
    final numero = (historial.length ~/ 2) + 1;
    if (e.blancas) {
      historial.add('$numero. $notacion');
    } else {
      if (historial.isNotEmpty && !historial.last.contains('  ')) {
        historial[historial.length - 1] = '${historial.last}  $notacion';
      } else {
        historial.add('$numero... $notacion');
      }
    }
    setState(() {
      e.hacer(from, to, promo: promo);
      _refrescar();
      ultimaOrigen = from;
      ultimaDestino = to;
      sel = null;
      objetivos = [];
      pistaCasillas = const {};
    });
  }

  void _tocar(int i) {
    if (_terminado || pensando) return;
    if (modo == AjedrezModo.bot && e.blancas != ladoHumano) return;
    if (sel != null) {
      if (i == sel) {
        setState(() {
          sel = null;
          objetivos = [];
        });
        return;
      }
      if (objetivos.contains(i)) {
        final from = sel!;
        final pieza = e.t[from]!;
        // Vale cualquier jugada que dé mate, no solo la prevista.
        if (modo == AjedrezModo.reto &&
            (e.copia()..aplicar(from, i)).estado() != 'jaque mate') {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Esa no es la jugada del reto. Busca el jaque mate.'),
              behavior: SnackBarBehavior.floating,
            ),
          );
          return;
        }
        if (pieza[1] == 'P' && (i ~/ 8 == 0 || i ~/ 8 == 7)) {
          _elegirPromocion(from, i);
          return;
        }
        _registrar(from, i, null);
        _despuesDeJugada();
        return;
      }
    }
    if (e.t[i] != null && esBlanco(e.t[i]) == e.blancas) {
      setState(() {
        sel = i;
        objetivos = e.destinos(i);
      });
    } else {
      setState(() {
        sel = null;
        objetivos = [];
      });
    }
  }

  void _despuesDeJugada() {
    // Un jaque no termina la partida: solo el mate, las tablas o el tiempo.
    if (_terminado) {
      _mostrarResultado();
      return;
    }
    if (modo == AjedrezModo.bot && e.blancas != ladoHumano) _jugarBot();
  }

  Future<void> _jugarBot() async {
    setState(() => pensando = true);
    final partida = _partida;
    await Future<void>.delayed(const Duration(milliseconds: 320));
    if (!mounted || partida != _partida || _terminado) return;
    // Los niveles altos piensan en otro hilo (en la web no hay hilo aparte).
    final jugada = bot.index >= NivelBot.maestro.index
        ? await compute(_pensar, (e.copia(), bot))
        : mejorJugada(e, bot, limiteMs: kIsWeb ? 350 : null);
    if (!mounted || partida != _partida || _sinTiempo) return;
    if (jugada != null) {
      _registrar(jugada.desde, jugada.hasta, jugada.promo);
    }
    if (mounted) {
      setState(() => pensando = false);
      if (_terminado) _mostrarResultado();
    }
  }

  Future<void> _mostrarResultado() async {
    if (_resultadoMostrado || !mounted) return;
    _resultadoMostrado = true;
    final st = _st;
    final gano = _sinTiempo
        ? e.blancas != ladoHumano
        : st == 'jaque mate' &&
            (modo == AjedrezModo.reto || e.blancas != ladoHumano);
    if (modo == AjedrezModo.reto) {
      if (gano) progreso.completarReto(widget.retoId ?? widget.reto!.id);
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (c) => AlertDialog(
          contentPadding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            MedallaResultado(true),
            const SizedBox(height: 16),
            const Text('¡Reto superado!',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 21, fontWeight: FontWeight.w800,
                    color: TemaApp.texto)),
            const SizedBox(height: 6),
            Text('${widget.reto!.titulo} resuelto con jaque mate.',
                textAlign: TextAlign.center),
            const SizedBox(height: 14),
            const ChipDato(Icons.bolt_rounded, '+60 XP (1.ª vez)', TemaApp.oro),
            const SizedBox(height: 16),
            if (widget.siguienteReto != null)
              FilledButton(
                onPressed: () {
                  Navigator.pop(c);
                  widget.siguienteReto!();
                },
                child: const Text('Siguiente reto'),
              ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.pop(c);
                  _reiniciar();
                },
                child: const Text('Repetir reto'),
              ),
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: () {
                Navigator.pop(c);
                Navigator.pop(context);
              },
              child: const Text('Volver a retos'),
            ),
          ]),
        ),
      );
      return;
    }
    // Solo se sube de nivel con el bot que corresponde o uno más fuerte.
    final sube = gano && bot.index >= botParaNivel(widget.nivel).index;
    if (sube) await progreso.completar('Ajedrez', widget.nivel);
    if (!mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (c) => AlertDialog(
        contentPadding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              gradient: gano
                  ? TemaApp.degradadoOro
                  : TemaApp.degradadoDe(TemaApp.rojo),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(gano ? Icons.emoji_events_rounded : Icons.sports_esports,
                size: 36, color: Colors.black),
          ),
          const SizedBox(height: 16),
          Text(
              st == 'tablas'
                  ? 'Partida tablas'
                  : gano
                      ? '¡Victoria contra el bot!'
                      : 'El bot gana esta vez',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 21, fontWeight: FontWeight.w800,
                  color: TemaApp.texto)),
          const SizedBox(height: 6),
          Text('Dificultad: ${bot.nombre} (${bot.elo} ELO)'),
          if (sube) ...[
            const SizedBox(height: 14),
            Wrap(spacing: 8, children: [
              ChipDato(Icons.bolt_rounded, '+${progreso.ultimaXp} XP',
                  TemaApp.oro),
              ChipDato(Icons.monetization_on_rounded,
                  '+${progreso.ultimasMonedas}', TemaApp.oro),
            ]),
          ],
          const SizedBox(height: 16),
          if (sube && widget.siguiente != null) ...[
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(c);
                widget.siguiente!();
              },
              icon: const Icon(Icons.arrow_forward_rounded),
              label: const Text('Siguiente nivel'),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.pop(c);
                  Navigator.pop(context);
                },
                child: const Text('Salir'),
              ),
            ),
          ] else ...[
            FilledButton(
              onPressed: () {
                Navigator.pop(c);
                _reiniciar();
              },
              child: const Text('Revancha'),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.pop(c);
                  Navigator.pop(context);
                },
                child: const Text('Salir'),
              ),
            ),
          ],
        ]),
      ),
    );
  }

  void _elegirPromocion(int from, int to) {
    final color = esBlanco(e.t[from]) ? 'w' : 'b';
    showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Promoción de peón'),
        content: const Text('Elige la pieza a la que asciende:'),
        actions: [
          for (final pieza in const ['Q', 'R', 'B', 'N'])
            FilledButton.tonal(
              onPressed: () {
                Navigator.pop(c);
                _registrar(from, to, '$color$pieza');
                _despuesDeJugada();
              },
              child: SizedBox(width: 34, height: 34, child: Pieza(pieza, true)),
            ),
        ],
      ),
    );
  }

  void _mostrarPista() {
    // Un puzzle puede tener más de un mate válido; se resaltan todas las
    // casillas implicadas en los mates de una jugada.
    final mates = matesEnUna(e);
    final resaltar = <int>{
      for (final j in mates) ...[j.desde, j.hasta],
    };
    if (resaltar.isEmpty) {
      resaltar.addAll([widget.reto!.solucion.desde, widget.reto!.solucion.hasta]);
    }
    setState(() => pistaCasillas = resaltar);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text('${widget.reto!.pista} '
              '(cualquier jaque mate en una jugada es válido)'),
          behavior: SnackBarBehavior.floating),
    );
  }

  /// Diferencia de material (positiva = blancas, negativa = negras).
  int get _material {
    var total = 0;
    for (final p in e.t) {
      if (p == null) continue;
      final v = _valorPieza[p[1]] ?? 0;
      total += esBlanco(p) ? v : -v;
    }
    return total;
  }

  List<String> _capturadas(bool blancas) {
    const inicial = <String, int>{
      'P': 8, 'N': 2, 'B': 2, 'R': 2, 'Q': 1,
    };
    final actual = <String, int>{
      'P': 0, 'N': 0, 'B': 0, 'R': 0, 'Q': 0,
    };
    for (final p in e.t) {
      if (p != null && esBlanco(p) == blancas) actual[p[1]] = (actual[p[1]] ?? 0) + 1;
    }
    final faltan = <String>[];
    for (final tipo in const ['Q', 'R', 'B', 'N', 'P']) {
      final n = (inicial[tipo] ?? 0) - (actual[tipo] ?? 0);
      for (var i = 0; i < n; i++) {
        faltan.add(_glifos[tipo]!);
      }
    }
    return faltan;
  }

  Widget _casillaVista(int i) => _casilla(i, i ~/ 8, i % 8);

  Widget _casilla(int i, int r, int c) {
    final p = e.t[i];
    final blanco = esBlanco(p);
    final esSel = sel == i;
    final esDestino = objetivos.contains(i);
    final esUltima = ultimaOrigen == i || ultimaDestino == i;
    final esPista = pistaCasillas.contains(i);
    final enJaque = p != null && p[1] == 'K' && esBlanco(p) == e.blancas && e.enJaque();
    final colores = coloresTableroPara('Ajedrez');
    final base = (r + c) % 2 == 0 ? colores.$1 : colores.$2;
    final color = enJaque
        ? TemaApp.casillaAtaque
        : esSel
            ? TemaApp.casillaSel
            : esPista
                ? TemaApp.azul.withValues(alpha: 0.7)
                : esUltima
                    ? TemaApp.casillaUltima
                    : base;
    return Semantics(
      label: '${'abcdefgh'[c]}${8 - r}',
      container: true,
      explicitChildNodes: true,
      child: GestureDetector(
        onTap: () => _tocar(i),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          color: color,
          child: Stack(alignment: Alignment.center, children: [
            if (p == null && esDestino)
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: TemaApp.acento.withValues(alpha: 0.65),
                  shape: BoxShape.circle,
                ),
              ),
            if (p != null)
              Positioned.fill(
                child: Padding(
                    padding: const EdgeInsets.all(3),
                    child: Pieza(p[1], blanco)),
              ),
            if (p != null && esDestino)
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  border: Border.all(color: TemaApp.acento, width: 4),
                  shape: BoxShape.circle,
                ),
              ),
            if (c == (!ladoHumano != _girado ? 7 : 0))
              Positioned(
                top: 2,
                left: 3,
                child: Text('${8 - r}',
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: (r + c) % 2 == 0
                            ? colores.$2
                            : colores.$1)),
              ),
            if (r == (!ladoHumano != _girado ? 0 : 7))
              Positioned(
                bottom: 2,
                right: 3,
                child: Text('abcdefgh'[c],
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: (r + c) % 2 == 0
                            ? colores.$2
                            : colores.$1)),
              ),
          ]),
        ),
      ),
    );
  }

  Widget _tablero() => Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: TemaApp.superficie3,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: TemaApp.borde, width: 1),
          boxShadow: const [
            BoxShadow(color: Colors.black26, blurRadius: 18, offset: Offset(0, 8)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: AspectRatio(
            aspectRatio: 1,
            child: GridView.count(
              crossAxisCount: 8,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (var k = 0; k < 64; k++)
                  _casillaVista(!ladoHumano != _girado ? 63 - k : k)
              ],
            ),
          ),
        ),
      );

  Widget _jugadorBar(bool humano, IconData icono, String nombre, String? detalle,
      List<String> capturadas, int diferencia) {
    final ventaja = humano ? diferencia > 0 : diferencia < 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: TemaApp.superficie,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: TemaApp.borde),
      ),
      child: Row(children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            gradient: humano ? TemaApp.degradadoVerde : TemaApp.degradadoDe(TemaApp.azul),
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Icon(icono, color: Colors.black, size: 20),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Flexible(
                  child: Text(nombre,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 14)),
                ),
                if (detalle != null) ...[
                  const SizedBox(width: 8),
                  Etiqueta(detalle,
                      color: humano ? TemaApp.acento : TemaApp.azul),
                ],
              ]),
              const SizedBox(height: 2),
              if (capturadas.isNotEmpty)
                Text(capturadas.join(' '),
                    style: const TextStyle(fontSize: 14, color: TemaApp.textoSec)),
            ],
          ),
        ),
        if (ventaja)
          Text('+${diferencia.abs()}',
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: humano ? TemaApp.acentoClaro : TemaApp.textoSec)),
      ]),
    );
  }

  Widget _panel() {
    final tema = Theme.of(context);
    final esReto = modo == AjedrezModo.reto;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: TemaApp.superficie,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: TemaApp.borde),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                      color: _estadoColor, shape: BoxShape.circle),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(_estadoTexto,
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: _estadoColor)),
                ),
              ]),
              if (esReto) ...[
                const SizedBox(height: 10),
                Text(widget.reto!.descripcion,
                    style: tema.textTheme.bodyMedium),
              ] else ...[
                const SizedBox(height: 14),
                Text('Nivel del bot', style: tema.textTheme.bodySmall),
                const SizedBox(height: 8),
                Wrap(spacing: 6, children: [
                  for (final n in NivelBot.values)
                    ChoiceChip(
                      label: Text(n.nombre),
                      selected: n == bot,
                      onSelected: (_) => _cambiarNivel(n),
                      selectedColor: TemaApp.acento.withValues(alpha: 0.25),
                      backgroundColor: TemaApp.superficie2,
                      side: BorderSide(
                          color: n == bot ? TemaApp.acento : TemaApp.borde),
                      labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: n == bot ? TemaApp.acentoClaro : TemaApp.textoSec),
                      showCheckmark: false,
                    ),
                ]),
                const SizedBox(height: 8),
                Text('${bot.elo} ELO',
                    style: const TextStyle(
                        fontSize: 12, color: TemaApp.textoSec)),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: TemaApp.superficie,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: TemaApp.borde),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(esReto ? 'Tu objetivo' : 'Historial de jugadas',
                  style: tema.textTheme.titleMedium),
              const SizedBox(height: 8),
              SizedBox(
                height: 150,
                child: historial.isEmpty
                    ? const Center(
                        child: Text('Aún no hay jugadas',
                            style: TextStyle(color: TemaApp.textoSec)))
                    : ListView.builder(
                        itemCount: historial.length,
                        itemBuilder: (_, i) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(historial[i],
                              style: const TextStyle(
                                  fontSize: 13, color: TemaApp.textoSec)),
                        ),
                      ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (esReto) ...[
              Boton('Pista', _mostrarPista, icono: Icons.lightbulb_outline),
              Boton('Reiniciar', _reiniciar, icono: Icons.refresh_rounded),
              if (widget.siguienteReto != null)
                Boton('Siguiente', widget.siguienteReto!,
                    icono: Icons.arrow_forward_rounded),
            ] else ...[
              Boton('Nueva partida', _reiniciar,
                  icono: Icons.refresh_rounded),
              Boton('Rendirse', () => Navigator.pop(context),
                  icono: Icons.exit_to_app_rounded),
            ],
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final esReto = modo == AjedrezModo.reto;
    final diff = ladoHumano ? _material : -_material;
    return Scaffold(
      bottomNavigationBar: esReto ? null : _controles(),
      appBar: AppBar(
        title: Text(esReto
            ? 'Reto: ${widget.reto!.titulo}'
            : 'Ajedrez contra bot'),
        actions: [
          const Ayuda('Ajedrez'),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ChipDato(
                esReto ? Icons.bolt_rounded : Icons.smart_toy_rounded,
                esReto ? widget.reto!.dificultad : bot.nombre,
                esReto ? TemaApp.oro : TemaApp.acentoClaro),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: LayoutBuilder(
              builder: (context, c) {
                final ancho = c.maxWidth;
                final tablero = ConstrainedBox(
                  constraints: BoxConstraints(
                      maxWidth: ancho >= 700 ? 460 : double.infinity),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (esReto)
                        _jugadorBar(false, Icons.bolt_rounded,
                            'Posición del reto', widget.reto!.dificultad,
                            _capturadas(!ladoHumano), -diff)
                      else
                        _jugadorBar(false, Icons.smart_toy_rounded,
                            'Bot ${bot.nombre}', '${bot.elo} ELO',
                            _capturadas(!ladoHumano), -diff),
                      const SizedBox(height: 10),
                      _tablero(),
                      const SizedBox(height: 10),
                      _jugadorBar(true, Icons.person_rounded, 'Tú',
                          esReto
                              ? 'Juegas las ${ladoHumano ? 'blancas' : 'negras'}'
                              : ladoHumano
                                  ? 'Blancas'
                                  : 'Negras',
                          _capturadas(ladoHumano), diff),
                    ],
                  ),
                );
                if (ancho >= 700) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: Center(child: tablero)),
                      const SizedBox(width: 20),
                      SizedBox(width: 250, child: _panel()),
                    ],
                  );
                }
                return Column(children: [
                  tablero,
                  const SizedBox(height: 14),
                  _panel(),
                ]);
              },
            ),
          ),
        ),
      ),
    );
  }
}
