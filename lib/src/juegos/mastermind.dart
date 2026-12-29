import 'dart:math';
import 'package:flutter/material.dart';
import 'package:app_juego_cognitivo/theme.dart';
import 'package:app_juego_cognitivo/src/progreso.dart';
import '../widgets.dart';
import '../efectos.dart';

final _azar = Random();

class Mastermind extends StatefulWidget {
  const Mastermind(
    this.nivel, {
    super.key,
    this.siguiente,
    this.retoId,
    this.secretoFijo,
    this.intentosFijos,
  });
  final int nivel;
  final VoidCallback? siguiente;
  final String? retoId;
  final List<int>? secretoFijo;
  final int? intentosFijos;

  @override
  State<Mastermind> createState() => _MastermindE();
}

class _MastermindE extends State<Mastermind> {
  late final cifras = min(4 + widget.nivel ~/ 2, 9);
  late List<int> secreto = widget.secretoFijo ?? _nuevoSecreto();
  List<int> _nuevoSecreto() =>
      List.generate(longitud, (_) => _azar.nextInt(cifras) + 1);
  late final longitud =
      widget.secretoFijo?.length ?? (widget.nivel <= 4 ? 4 : widget.nivel <= 11 ? 5 : 6);
  late final maxIntentos = widget.intentosFijos ??
      (widget.retoId != null ? 8 : max(7, 11 - widget.nivel ~/ 4));
  final intento = <int>[];
  final historial = <List<int>>[];

  ({int exactos, int desplazados}) _puntuar(List<int> intento) {
    var exactos = 0;
    for (var i = 0; i < longitud; i++) {
      if (intento[i] == secreto[i]) exactos++;
    }
    var comunes = 0;
    for (var d = 1; d <= cifras; d++) {
      comunes += min(
          intento.where((x) => x == d).length,
          secreto.where((x) => x == d).length);
    }
    return (exactos: exactos, desplazados: comunes - exactos);
  }

  void poner(int n) {
    if (historial.length >= maxIntentos || intento.length >= longitud) return;
    setState(() => intento.add(n));
  }

  void borrar() {
    if (intento.isEmpty) return;
    setState(() => intento.removeLast());
  }

  Future<void> enviar() async {
    if (intento.length < longitud || historial.length >= maxIntentos) return;
    final actual = [...intento];
    final p = _puntuar(actual);
    setState(() {
      historial.add(actual);
      intento.clear();
    });
    if (p.exactos == longitud || historial.length >= maxIntentos) {
      final gano = p.exactos == longitud;
      if (widget.retoId != null) {
        if (gano) await progreso.completarReto(widget.retoId!);
        if (!mounted) return;
        _dialogoReto(gano);
      } else {
        await terminar(context, 'Mastermind', widget.nivel,
            gano: gano,
            detalle: 'Código: ${secreto.join(' ')}',
            onSiguiente: widget.siguiente);
      }
    }
  }

  Future<void> reiniciar() async {
    setState(() {
      historial.clear();
      intento.clear();
      if (widget.secretoFijo == null) secreto = _nuevoSecreto();
    });
  }

  void _dialogoReto(bool gano) => showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (c) => AlertDialog(
          contentPadding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(gano ? Icons.emoji_events_rounded : Icons.restart_alt_rounded,
                size: 56, color: gano ? TemaApp.oro : TemaApp.rojo),
            const SizedBox(height: 12),
            Text(gano ? '¡Reto superado!' : 'Código no descubierto',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: TemaApp.texto)),
            const SizedBox(height: 8),
            // El código del reto es fijo: al fallar no se revela.
            Text(
                gano
                    ? 'El código era ${secreto.join(' ')}'
                    : 'Se agotaron los $maxIntentos intentos.',
                textAlign: TextAlign.center),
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

  Widget _filaHistorial(List<int> fila) {
    final p = _puntuar(fila);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(children: [
        for (final n in fila)
          Container(
            width: 32,
            height: 36,
            margin: const EdgeInsets.only(right: 5),
            decoration: BoxDecoration(
              color: TemaApp.superficie3,
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: Text('$n',
                style: const TextStyle(
                    fontWeight: FontWeight.w800, fontSize: 16)),
          ),
        const Spacer(),
        for (var i = 0; i < p.exactos; i++)
          Container(
            width: 12,
            height: 12,
            margin: const EdgeInsets.only(right: 4),
            decoration: const BoxDecoration(
                color: TemaApp.exacto, shape: BoxShape.circle),
          ),
        for (var i = 0; i < p.desplazados; i++)
          Container(
            width: 12,
            height: 12,
            margin: const EdgeInsets.only(right: 4),
            decoration: const BoxDecoration(
                color: TemaApp.presente, shape: BoxShape.circle),
          ),
        for (var i = 0; i < longitud - p.exactos - p.desplazados; i++)
          Container(
            width: 12,
            height: 12,
            margin: const EdgeInsets.only(right: 4),
            decoration: const BoxDecoration(
                color: TemaApp.ausente, shape: BoxShape.circle),
          ),
        const SizedBox(width: 8),
        Semantics(
          label: 'Exactos ${p.exactos}, fuera de sitio ${p.desplazados}',
          child: Text('${p.exactos}/${p.desplazados}',
              style: const TextStyle(
                  color: TemaApp.textoSec,
                  fontSize: 12,
                  fontWeight: FontWeight.w700)),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(children: [
                Row(children: [
                  const Icon(Icons.key_rounded, color: TemaApp.rojo, size: 24),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text('Adivina el código de $longitud cifras (1 a $cifras)'),
                  ),
                  ChipDato(Icons.flag_rounded,
                      '${maxIntentos - historial.length} intentos', TemaApp.oro),
                ]),
                if (widget.retoId == null) ...[
                  const SizedBox(height: 12),
                  BarraNivel('Mastermind', widget.nivel, color: TemaApp.rojo),
                ],
              ]),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 24),
            decoration: BoxDecoration(
              color: TemaApp.superficie,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: TemaApp.borde),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < longitud; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 140),
                    width: longitud >= 6 ? 42 : 48,
                    height: 56,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: i < intento.length
                          ? TemaApp.acento.withValues(alpha: 0.22)
                          : TemaApp.superficie3,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: i < intento.length
                              ? TemaApp.acento
                              : TemaApp.borde),
                    ),
                    alignment: Alignment.center,
                    child: rebote(i < intento.length, Text(i < intento.length ? '${intento[i]}' : '',
                        style: const TextStyle(
                            fontSize: 26, fontWeight: FontWeight.w800))),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (historial.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [for (final h in historial) entrada(_filaHistorial(h))],
                ),
              ),
            ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (var n = 1; n <= cifras; n++)
                SizedBox(
                  width: 46,
                  child: FilledButton.tonal(
                    style: FilledButton.styleFrom(
                      backgroundColor: TemaApp.superficie3,
                      foregroundColor: TemaApp.texto,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      textStyle: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                    onPressed: () => poner(n),
                    child: Text('$n'),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Center(
            child: Wrap(spacing: 8, children: [
              Boton('Borrar', borrar, icono: Icons.backspace_outlined),
              Boton('Comprobar', enviar,
                  icono: Icons.check_rounded,
                  estilo: EstiloBoton.primario),
              Boton('Reiniciar', reiniciar, icono: Icons.refresh_rounded),
            ]),
          ),
        ],
      );
}
