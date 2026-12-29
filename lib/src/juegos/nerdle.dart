import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:app_juego_cognitivo/theme.dart';
import 'package:app_juego_cognitivo/src/progreso.dart';
import 'package:app_juego_cognitivo/src/widgets.dart';
import '../ayuda.dart';
import 'nerdle_motor.dart';

const _teclas1 = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '0'];
const _teclas2 = ['+', '-', '*', '/', '='];

Color _colorValor(ValorLetra v) => switch (v) {
      ValorLetra.exacto => TemaApp.exacto,
      ValorLetra.presente => TemaApp.presente,
      ValorLetra.ausente => TemaApp.ausente,
    };

/// Juego de deducción de ecuaciones inspirado en Nerdle (8 caracteres).
class NerdlePantalla extends StatefulWidget {
  const NerdlePantalla({
    super.key,
    required this.nivel,
    this.reto,
    this.retoId,
    this.siguiente,
    this.aleatorio = false,
  });

  final int nivel;
  final RetoEcuacion? reto;
  final String? retoId;
  final VoidCallback? siguiente;
  final bool aleatorio;

  @override
  State<NerdlePantalla> createState() => NerdleEstado();
}

/// Estado del juego de ecuaciones (expuesto para pruebas de interacción).
class NerdleEstado extends State<NerdlePantalla> {
  final nodo = FocusNode();
  late String secreto;
  late int maxIntentos;
  final intentos = <String>[];
  String actual = '';
  String aviso = '';
  bool terminado = false;
  ({int indice, String caracter})? pista;
  final _pistasDadas = <int>{};

  @override
  void initState() {
    super.initState();
    _preparar();
  }

  @override
  void dispose() {
    nodo.dispose();
    super.dispose();
  }

  /// [otra] sortea una ecuación nueva: repetir la misma tras verla (o tras
  /// gastar intentos y pistas) regalaría el nivel.
  void _preparar({bool otra = false}) {
    progreso.inicio = DateTime.now();
    final anterior = otra && widget.reto == null ? secreto : null;
    setState(() {
      do {
        secreto = widget.reto?.ecuacion ??
            ecuacionDelNivel(widget.nivel,
                semilla: widget.aleatorio || otra
                    ? Random().nextInt(1 << 30)
                    : null);
      } while (secreto == anterior);
      maxIntentos =
          widget.reto != null ? 6 : intentosPorNivel(widget.nivel);
      intentos.clear();
      actual = '';
      aviso = '';
      pista = null;
      _pistasDadas.clear();
      terminado = false;
    });
  }

  bool get ganado => intentos.contains(secreto);

  void poner(String c) {
    if (terminado || actual.length >= 8) return;
    setState(() {
      aviso = '';
      final i = actual.indexOf(' ');
      actual = i == -1 ? '$actual$c' : actual.replaceRange(i, i + 1, c);
    });
  }

  void borrar() {
    if (terminado || actual.isEmpty) return;
    setState(() {
      aviso = '';
      final chars = actual.padRight(8).split('');
      for (var i = 7; i >= 0; i--) {
        if (chars[i] != ' ') {
          chars[i] = ' ';
          break;
        }
      }
      actual = chars.join().trimRight();
    });
  }

  void enviar() {
    if (terminado) return;
    if (actual.contains(' ') || actual.length < 8) {
      setState(() => aviso = 'Completa los 8 caracteres antes de enviar.');
      return;
    }
    if (!ecuacionValida(actual)) {
      setState(() =>
          aviso = 'Ecuación no válida: usa =, operaciones exactas y 8 caracteres.');
      return;
    }
    setState(() {
      intentos.add(actual);
      actual = '';
      aviso = '';
    });
    if (intentos.last == secreto) {
      _resultado(true);
    } else if (intentos.length >= maxIntentos) {
      _resultado(false);
    }
  }

  void darPista() {
    if (terminado || _pistasDadas.length >= 3) return;
    final p = pistaDisponible(secreto, intentos, excluir: _pistasDadas);
    if (p == null) return;
    setState(() {
      _pistasDadas.add(p.indice);
      pista = p;
      final chars = actual.padRight(8).split('');
      chars[p.indice] = p.caracter;
      actual = chars.join().trimRight();
      aviso = 'Pista ${_pistasDadas.length}/3: la casilla '
          '${p.indice + 1} es «${p.caracter}»';
    });
  }

  Future<void> _resultado(bool gano) async {
    terminado = true;
    if (gano) {
      if (widget.reto != null) {
        await progreso.completarReto(widget.retoId ?? widget.reto!.id);
      } else if (!widget.aleatorio) {
        await progreso.completar('Ecuación', widget.nivel);
      } else {
        await progreso.ganarMonedas(10);
      }
    }
    if (!mounted) return;
    await showDialog<void>(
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
            child: Icon(
                gano ? Icons.emoji_events_rounded : Icons.restart_alt_rounded,
                size: 36,
                color: Colors.black),
          ),
          const SizedBox(height: 16),
          Text(
              gano
                  ? (widget.reto != null
                      ? '¡Reto superado!'
                      : 'Nivel ${widget.nivel} superado')
                  : 'Se agotaron los intentos',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: TemaApp.texto)),
          const SizedBox(height: 8),
          Text(
              gano || widget.reto == null
                  ? 'La ecuación era $secreto'
                  : 'Repasa las pistas de color y vuelve a intentarlo.',
              textAlign: TextAlign.center),
          if (gano) ...[
            const SizedBox(height: 14),
            ChipDato(
                Icons.bolt_rounded,
                widget.reto != null
                    ? '+60 XP (1.ª vez)'
                    : widget.aleatorio
                        ? '+10 monedas'
                        : '+${progreso.ultimaXp} XP',
                TemaApp.oro),
          ],
          const SizedBox(height: 16),
          if (gano && widget.siguiente != null) ...[
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(c);
                widget.siguiente!();
              },
              icon: const Icon(Icons.arrow_forward_rounded),
              label: Text(widget.reto != null
                  ? 'Siguiente reto'
                  : 'Siguiente nivel'),
            ),
            const SizedBox(height: 8),
          ],
          SizedBox(
            width: double.infinity,
            child: gano && widget.siguiente != null
                ? OutlinedButton(
                    onPressed: () {
                      Navigator.pop(c);
                      Navigator.pop(context);
                    },
                    child: const Text('Volver'),
                  )
                : FilledButton(
                    onPressed: () {
                      Navigator.pop(c);
                      _preparar(otra: true);
                    },
                    child: Text(gano ? 'Otra ecuación' : 'Reintentar'),
                  ),
          ),
        ]),
      ),
    );
  }

  void _tecla(LogicalKeyboardKey key, String? caracter) {
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      enviar();
    } else if (key == LogicalKeyboardKey.backspace) {
      borrar();
    } else if (key == LogicalKeyboardKey.equal ||
        key == LogicalKeyboardKey.add) {
      // En muchos teclados `=` requiere Shift y `character` llega como '+'.
      poner(key == LogicalKeyboardKey.equal ? '=' : '+');
    } else if (caracter != null &&
        ('1234567890+-*/='.contains(caracter) && caracter.length == 1)) {
      poner(caracter);
    }
  }

  Map<String, ValorLetra> _estadoTeclas() {
    final mejor = <String, ValorLetra>{};
    final orden = {
      ValorLetra.ausente: 0,
      ValorLetra.presente: 1,
      ValorLetra.exacto: 2,
    };
    for (final intento in intentos) {
      final vals = valorarIntento(intento, secreto);
      for (var i = 0; i < 8; i++) {
        final c = intento[i];
        final v = vals[i];
        if (!mejor.containsKey(c) ||
            orden[v]! > orden[mejor[c]!]!) {
          mejor[c] = v;
        }
      }
    }
    return mejor;
  }

  Widget _casilla(int fila, int col) {
    final esFilaActual = fila == intentos.length;
    final yaEnviada = fila < intentos.length;
    final letra = yaEnviada
        ? intentos[fila][col]
        : (esFilaActual && col < actual.length ? actual[col] : '');
    final valor = yaEnviada ? valorarIntento(intentos[fila], secreto)[col] : null;
    final esPista = esFilaActual &&
        pista != null &&
        pista!.indice == col &&
        letra == pista!.caracter;
    final fondo = valor != null
        ? _colorValor(valor)
        : (esFilaActual ? TemaApp.superficie2 : TemaApp.superficie);
    final borde = esPista
        ? TemaApp.acentoClaro
        : (esFilaActual && letra.isNotEmpty
            ? TemaApp.borde
            : Colors.transparent);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
            color: borde, width: esFilaActual && letra.isNotEmpty ? 1.5 : 1),
      ),
      alignment: Alignment.center,
      child: Semantics(
        label: 'Fila ${fila + 1}, casilla ${col + 1}: $letra',
        child: Text(
          letra,
          style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: valor != null || esFilaActual
                  ? TemaApp.texto
                  : TemaApp.textoSec),
        ),
      ),
    );
  }

  Widget _teclaBoton(String t, {bool ancha = false}) {
    final estado = _estadoTeclas()[t];
    final fondo = estado != null
        ? _colorValor(estado)
        : (t == 'ENTER'
            ? TemaApp.acento
            : TemaApp.superficie3);
    return Expanded(
      flex: ancha ? 2 : 1,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
        child: Material(
          color: fondo,
          borderRadius: BorderRadius.circular(10),
          child: Semantics(
            label: 'Tecla $t',
            button: true,
            excludeSemantics: true,
            child: InkWell(
              onTap: terminado
                  ? null
                  : () {
                      if (t == 'ENTER') {
                        enviar();
                      } else if (t == 'BORRAR') {
                        borrar();
                      } else {
                        poner(t);
                      }
                    },
              borderRadius: BorderRadius.circular(10),
              child: Container(
                height: 48,
                alignment: Alignment.center,
                child: t == 'ENTER'
                    ? const Icon(Icons.check_rounded,
                        size: 20, color: Colors.black)
                    : t == 'BORRAR'
                        ? const Icon(Icons.backspace_rounded,
                            size: 20, color: TemaApp.texto)
                        : Text(t,
                            style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: TemaApp.texto)),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _teclado() => Column(
        children: [
          Row(children: [for (final t in _teclas1) _teclaBoton(t)]),
          Row(children: [
            _teclaBoton('ENTER', ancha: true),
            for (final t in _teclas2) _teclaBoton(t),
            _teclaBoton('BORRAR', ancha: true),
          ]),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final titulo = widget.reto != null
        ? 'Reto: ${widget.reto!.titulo}'
        : 'Ecuación · Nivel ${widget.nivel}';
    return Scaffold(
      appBar: AppBar(
        title: Text(titulo),
        actions: [
          const Ayuda('Ecuación'),
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: ChipDato(
                Icons.flag_rounded,
                '${maxIntentos - intentos.length} intentos',
                TemaApp.acentoClaro),
          ),
        ],
      ),
      body: KeyboardListener(
        focusNode: nodo,
        autofocus: true,
        onKeyEvent: (e) {
          if (e is KeyDownEvent) _tecla(e.logicalKey, e.character);
        },
        child: Focus(
          autofocus: true,
          child: GestureDetector(
            onTap: () => nodo.requestFocus(),
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(18),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (widget.reto != null) ...[
                                Row(children: [
                                  const Icon(Icons.bolt_rounded,
                                      color: TemaApp.oro),
                                  const SizedBox(width: 8),
                                  Expanded(
                                      child: Text(widget.reto!.descripcion)),
                                ]),
                                const SizedBox(height: 12),
                              ] else ...[
                                BarraNivel('Ecuación', widget.nivel,
                                    color: TemaApp.acento),
                                const SizedBox(height: 12),
                              ],
                              Wrap(spacing: 8, runSpacing: 8, children: [
                                Boton('Pista', darPista,
                                    icono: Icons.lightbulb_outline),
                                Boton(
                                    'Reiniciar',
                                    () => _preparar(
                                        otra: intentos.isNotEmpty ||
                                            _pistasDadas.isNotEmpty),
                                    icono: Icons.refresh_rounded),
                              ]),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Column(
                        children: [
                          for (var f = 0; f < maxIntentos; f++)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: AspectRatio(
                                aspectRatio: 8 / 1,
                                child: Row(children: [
                                  for (var c = 0; c < 8; c++)
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 3),
                                        child: _casilla(f, c),
                                      ),
                                    ),
                                ]),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                          height: 22,
                          child: Text(aviso,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  color: TemaApp.oro,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600))),
                      const SizedBox(height: 6),
                      _teclado(),
                      const SizedBox(height: 10),
                      const Text(
                        'Escribe una ecuación válida de 8 caracteres.\n'
                        'Verde: en su sitio · Ámbar: en otra posición · Gris: ausente',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: TemaApp.textoSec, fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
