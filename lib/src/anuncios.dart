import 'package:flutter/material.dart';
import 'progreso.dart';

int get anunciosVistosHoy => progreso.anunciosHoy;
int get premioAnuncio => Progreso.adPremio;
bool get puedeVerAnuncio => progreso.puedeVerAnuncio;

/// Duración del anuncio simulado. Al integrar un SDK real, [verAnuncio] debe
/// devolver `true` solo cuando el proveedor confirme la visualización completa.
const duracionAnuncio = Duration(seconds: 5);

/// Muestra un anuncio simulado; `true` solo si se vio hasta el final.
/// No da monedas: se usa tal cual para los desbloqueos.
Future<bool> verAnuncio(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _AnuncioSimulado(),
    ) ??
    false;

/// Muestra un anuncio y, si se completa, abona [premioAnuncio] monedas.
Future<bool> verAnuncioRecompensado(BuildContext context) async {
  if (!puedeVerAnuncio || !await verAnuncio(context)) return false;
  return await progreso.reclamarAnuncio() > 0;
}

class _AnuncioSimulado extends StatefulWidget {
  const _AnuncioSimulado();

  @override
  State<_AnuncioSimulado> createState() => _AnuncioSimuladoEstado();
}

class _AnuncioSimuladoEstado extends State<_AnuncioSimulado>
    with SingleTickerProviderStateMixin {
  late final _avance =
      AnimationController(vsync: this, duration: duracionAnuncio)..forward();

  @override
  void dispose() {
    _avance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _avance,
        builder: (context, _) => AlertDialog(
          title: const Text('Anuncio de prueba'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.ondemand_video_rounded, size: 48),
            const SizedBox(height: 16),
            LinearProgressIndicator(value: _avance.value),
          ]),
          actions: [
            if (_avance.isCompleted)
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Anuncio completado'),
              )
            else
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cerrar sin premio'),
              ),
          ],
        ),
      );
}
