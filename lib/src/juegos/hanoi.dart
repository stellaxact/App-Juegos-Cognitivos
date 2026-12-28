import 'dart:math';
import 'package:flutter/material.dart';
import 'package:app_juego_cognitivo/theme.dart';
import 'package:app_juego_cognitivo/src/progreso.dart';
import '../widgets.dart';
import '../efectos.dart';

/// Torres de Hanoi con estética luminosa y motivadora: discos de colores
/// vivos, metas visibles y mensajes de ánimo según el avance.
class Hanoi extends StatefulWidget {
  const Hanoi(
    this.nivel, {
    super.key,
    this.siguiente,
    this.retoId,
    this.discosFijos,
    this.limiteMovimientos,
  });
  final int nivel;
  final VoidCallback? siguiente;
  final String? retoId;
  final int? discosFijos;
  final int? limiteMovimientos;

  @override
  State<Hanoi> createState() => _HanoiE();
}

class _HanoiE extends State<Hanoi> {
  late final discos =
      widget.discosFijos ?? min(2 + widget.nivel, 9);
  late final torres = [List.generate(discos, (i) => discos - i), <int>[], <int>[]];
  int? origen;
  int movimientos = 0;
  bool _terminado = false;

  int get optimo => (1 << discos) - 1;

  static const _paleta = [
    Color(0xFFFF6B8B),
    Color(0xFFFFB84D),
    Color(0xFF6EE7A8),
    Color(0xFF5AC8FA),
    Color(0xFFC792FF),
    Color(0xFFFF8A65),
    Color(0xFFFDE068),
    Color(0xFF7CE8D8),
    Color(0xFFF47ED9),
  ];

  Color _color(int d) => _paleta[(d - 1) % _paleta.length];

  void reiniciar() {
    setState(() {
      torres[0]
        ..clear()
        ..addAll(List.generate(discos, (i) => discos - i));
      torres[1].clear();
      torres[2].clear();
      origen = null;
      movimientos = 0;
      _terminado = false;
    });
  }

  void tocar(int t) {
    if (_terminado) return;
    final o = origen;
    if (o == null) {
      if (torres[t].isNotEmpty) setState(() => origen = t);
      return;
    }
    setState(() {
      origen = null;
      if (o != t && (torres[t].isEmpty || torres[t].last > torres[o].last)) {
        torres[t].add(torres[o].removeLast());
        movimientos++;
      }
    });
    final gano = torres[2].length == discos;
    final agotado = widget.limiteMovimientos != null &&
        movimientos >= widget.limiteMovimientos!;
    if (gano || agotado) {
      _terminado = true;
      _final(gano);
    }
  }

  Future<void> _final(bool gano) async {
    final detalle =
        'Completado en $movimientos movimientos (óptimo: $optimo)';
    if (widget.retoId != null) {
      if (gano) await progreso.completarReto(widget.retoId!);
    } else if (gano) {
      await terminar(context, 'Torres de Hanoi', widget.nivel,
          detalle: detalle, onSiguiente: widget.siguiente);
      return;
    }
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (c) => AlertDialog(
        contentPadding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(gano ? Icons.emoji_events_rounded : Icons.restart_alt_rounded,
              size: 56, color: gano ? TemaApp.oro : TemaApp.rojo),
          const SizedBox(height: 12),
          Text(gano ? '¡Reto superado!' : 'Se agotaron los movimientos',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: TemaApp.texto)),
          const SizedBox(height: 8),
          Text(detalle, textAlign: TextAlign.center),
          if (gano) ...[
            const SizedBox(height: 14),
            const ChipDato(Icons.bolt_rounded, '+60 XP (1.ª vez)', TemaApp.oro),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () {
              Navigator.pop(c);
              if (gano && widget.siguiente != null) {
                widget.siguiente!();
              } else {
                reiniciar();
              }
            },
            icon: const Icon(Icons.refresh_rounded),
            label: Text(gano && widget.siguiente != null
                ? 'Siguiente reto'
                : 'Reintentar'),
          ),
        ]),
      ),
    );
  }

  String get _anim {
    if (torres[2].length == discos) return '¡Meta cumplida! Eres un maestro ✨';
    if (torres[2].length >= discos ~/ 2) return '¡Vas muy bien! Ya casi está 🎯';
    if (movimientos > optimo) return 'Sigue intentando: cada paso cuenta 💪';
    if (movimientos > 0) return '¡Buen ritmo! Mueve el disco pequeño 🌟';
    return 'Toca una torre y lleva los discos a la derecha 🚀';
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: TemaApp.degradadoVioleta,
              borderRadius: BorderRadius.circular(20),
              boxShadow: TemaApp.sombraDe(TemaApp.violeta, blur: 18),
            ),
            child: Column(children: [
              Row(children: [
                const Icon(Icons.layers_rounded,
                    color: Colors.white, size: 26),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text('Mueve todos los discos\na la torre derecha',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 15)),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.swap_horiz_rounded,
                        size: 15, color: Colors.white),
                    const SizedBox(width: 5),
                    Text('$movimientos',
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 15)),
                  ]),
                ),
              ]),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: (torres[2].length / discos).clamp(0.0, 1.0),
                  minHeight: 8,
                  backgroundColor: Colors.black26,
                  valueColor: const AlwaysStoppedAnimation(Color(0xFFFDE068)),
                ),
              ),
              const SizedBox(height: 8),
              Text(_anim,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700)),
            ]),
          ),
          const SizedBox(height: 12),
          if (widget.retoId == null)
            BarraNivel('Torres de Hanoi', widget.nivel,
                color: TemaApp.violeta)
          else
            Row(children: [
              Etiqueta('$discos discos', color: TemaApp.violeta),
              const SizedBox(width: 8),
              if (widget.limiteMovimientos != null)
                Etiqueta('Máx. ${widget.limiteMovimientos} mov.',
                    color: TemaApp.oro),
              const Spacer(),
              Text('Óptimo: $optimo',
                  style: Theme.of(context).textTheme.bodySmall),
            ]),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF242A44), Color(0xFF343B63)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                  color: TemaApp.violeta.withValues(alpha: 0.4), width: 1.5),
              boxShadow: [
                BoxShadow(
                    color: TemaApp.violeta.withValues(alpha: 0.16),
                    blurRadius: 24,
                    offset: const Offset(0, 8)),
              ],
            ),
            child: Row(children: [
              for (var t = 0; t < 3; t++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: InkWell(
                      onTap: () => tocar(t),
                      borderRadius: BorderRadius.circular(16),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 170),
                        height: 246,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              (origen == t
                                      ? TemaApp.acento.withValues(alpha: .22)
                                      : (t == 2
                                          ? TemaApp.oro.withValues(alpha: .14)
                                          : Colors.white.withValues(alpha: .06))),
                              Colors.white.withValues(alpha: 0.02),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: origen == t
                                ? TemaApp.acentoClaro
                                : (t == 2
                                    ? TemaApp.oro.withValues(alpha: 0.7)
                                    : Colors.white.withValues(alpha: 0.14)),
                            width: origen == t || t == 2 ? 2 : 1,
                          ),
                        ),
                        child: Stack(
                          children: [
                            if (t == 2)
                              Positioned(
                                top: 8,
                                left: 0,
                                right: 0,
                                child: Icon(Icons.emoji_events_rounded,
                                    size: 22,
                                    color: TemaApp.oro.withValues(alpha: .85)),
                              ),
                            if (t == 0 && origen == null && movimientos == 0)
                              const Positioned(
                                top: 8,
                                left: 0,
                                right: 0,
                                child: Text('¡Empieza aquí!',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        color: TemaApp.acentoClaro,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800)),
                              ),
                            // Vara luminosa del poste.
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 22,
                              height: 196,
                              child: Center(
                                child: Container(
                                  width: 8,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        TemaApp.oro.withValues(alpha: 0.25),
                                        TemaApp.oro,
                                      ],
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                    ),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ),
                            ),
                            for (final entry in torres[t].asMap().entries)
                              AnimatedPositioned(
                                key: ValueKey('$t-${entry.value}'),
                                duration: const Duration(milliseconds: 170),
                                left: 0,
                                right: 0,
                                bottom: 22 + entry.key * 20 +
                                    (origen == t &&
                                            entry.value == torres[t].last
                                        ? 22
                                        : 0),
                                child: Center(
                                  child: rebote('$t-${entry.value}', Container(
                                    height: 19,
                                    width:
                                        (28.0 + entry.value * 11).clamp(26.0, 106.0),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Color.lerp(
                                              _color(entry.value), Colors.white,
                                              0.42)!,
                                          _color(entry.value),
                                          Color.lerp(
                                              _color(entry.value), Colors.black,
                                              0.18)!,
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      borderRadius: BorderRadius.circular(9),
                                      border: Border.all(
                                          color: Colors.white
                                              .withValues(alpha: 0.45)),
                                      boxShadow: [
                                        BoxShadow(
                                          color: _color(entry.value)
                                              .withValues(alpha: 0.45),
                                          blurRadius: 8,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    alignment: Alignment.centerLeft,
                                    padding: const EdgeInsets.only(
                                        left: 8, right: 8),
                                    child: Container(
                                      height: 4,
                                      decoration: BoxDecoration(
                                        color: Colors.white
                                            .withValues(alpha: 0.45),
                                        borderRadius:
                                            BorderRadius.circular(2),
                                      ),
                                    ),
                                  )),
                                ),
                              ),
                            Positioned(
                              left: 4,
                              right: 4,
                              bottom: 10,
                              height: 10,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(colors: [
                                    TemaApp.oro.withValues(alpha: 0.75),
                                    TemaApp.oro.withValues(alpha: 0.3),
                                  ]),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ]),
          ),
          const SizedBox(height: 14),
          Center(
              child: Boton('Reiniciar', reiniciar,
                  icono: Icons.refresh_rounded,
                  color: TemaApp.violeta,
                  estilo: EstiloBoton.contorno)),
        ],
      );
}
