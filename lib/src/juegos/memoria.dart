import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:app_juego_cognitivo/theme.dart';
import 'package:app_juego_cognitivo/src/progreso.dart';
import '../widgets.dart';

final _azar = Random();

class Memoria extends StatefulWidget {
  const Memoria(
    this.nivel, {
    super.key,
    this.siguiente,
    this.retoId,
    this.secuenciaFija,
    this.segundosFijos,
  });
  final int nivel;
  final VoidCallback? siguiente;
  final String? retoId;
  final String? secuenciaFija;
  final int? segundosFijos;

  @override
  State<Memoria> createState() => _MemoriaE();
}

class _MemoriaE extends State<Memoria> {
  late final String numero = widget.secuenciaFija ??
      List.generate(min(3 + widget.nivel, 14), (_) => _azar.nextInt(10)).join();
  late final int tiempo = widget.segundosFijos ??
      max(2, 3 + widget.nivel ~/ 5);
  final control = TextEditingController();
  Timer? reloj;
  bool visible = true;
  bool _repetido = false;
  bool _enviado = false; // evita comprobar dos veces la misma respuesta
  double restante = 1;

  @override
  void initState() {
    super.initState();
    _mostrar();
  }

  @override
  void dispose() {
    reloj?.cancel();
    control.dispose();
    super.dispose();
  }

  void _mostrar() {
    reloj?.cancel();
    control.clear();
    _enviado = false;
    final inicio = DateTime.now();
    final duracion = Duration(seconds: tiempo);
    setState(() {
      visible = true;
      restante = 1;
    });
    reloj = Timer.periodic(const Duration(milliseconds: 60), (t) {
      if (!mounted) return;
      final pasado = DateTime.now().difference(inicio);
      final ratio = 1 - pasado.inMilliseconds / duracion.inMilliseconds;
      if (ratio <= 0) {
        t.cancel();
        setState(() {
          visible = false;
          restante = 0;
        });
      } else {
        setState(() => restante = ratio);
      }
    });
  }

  Future<void> _comprobar(String valor) async {
    if (visible || _enviado) return;
    _enviado = true;
    final gano = valor.trim() == numero;
    if (widget.retoId != null) {
      if (gano) await progreso.completarReto(widget.retoId!);
      if (!mounted) return;
      _dialogoReto(gano);
      return;
    }
    await terminar(context, 'Memoria numérica', widget.nivel,
        gano: gano,
        detalle: 'El número era $numero',
        onSiguiente: widget.siguiente);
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
            Text(gano ? '¡Reto superado!' : 'Secuencia incorrecta',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: TemaApp.texto)),
            const SizedBox(height: 8),
            // El reto es fijo: al fallar no se revela la solución.
            Text(gano ? 'El número era $numero' : 'Vuelve a memorizarlo.',
                textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(c);
                if (gano && widget.siguiente != null) {
                  widget.siguiente!();
                } else {
                  _mostrar();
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

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(children: [
                Row(children: [
                  const Icon(Icons.psychology_alt_rounded,
                      color: TemaApp.azul, size: 24),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(visible
                        ? 'Memoriza la secuencia'
                        : 'Escribe el número que viste'),
                  ),
                  ChipDato(Icons.numbers_rounded, '${numero.length} dígitos',
                      TemaApp.azul),
                ]),
                if (widget.retoId == null) ...[
                  const SizedBox(height: 12),
                  BarraNivel('Memoria numérica', widget.nivel,
                      color: TemaApp.azul),
                ],
              ]),
            ),
          ),
          const SizedBox(height: 24),
          if (visible) ...[
            Container(
              padding: const EdgeInsets.symmetric(vertical: 44, horizontal: 8),
              decoration: BoxDecoration(
                gradient: TemaApp.degradadoAzul,
                borderRadius: BorderRadius.circular(20),
              ),
              child: FittedBox(
                child: Text(numero,
                    style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.w800,
                        color: Colors.black,
                        letterSpacing: 5)),
              ),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: restante,
                minHeight: 6,
                backgroundColor: TemaApp.superficie3,
                valueColor:
                    const AlwaysStoppedAnimation(TemaApp.acentoClaro),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text('Se ocultará en ${(restante * tiempo).ceil()} s',
                  style: Theme.of(context).textTheme.bodySmall),
            ),
          ] else ...[
            TextField(
              autofocus: true,
              controller: control,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              maxLength: numero.length,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: TemaApp.texto),
              decoration: const InputDecoration(
                  counterText: '',
                  labelText: 'Escribe el número y pulsa Enter'),
              onSubmitted: _comprobar,
            ),
            const SizedBox(height: 14),
            Center(
              child: Wrap(spacing: 8, children: [
                Boton('Comprobar', () => _comprobar(control.text),
                    icono: Icons.check_rounded,
                    estilo: EstiloBoton.primario),
                if (!_repetido)
                  Boton('Ver de nuevo (1 vez)', () {
                    _repetido = true;
                    _mostrar();
                  }, icono: Icons.visibility_rounded),
              ]),
            ),
          ],
        ],
      );
}
