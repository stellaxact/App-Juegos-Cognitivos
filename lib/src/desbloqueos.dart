import 'package:flutter/material.dart';
import '../theme.dart';
import 'anuncios.dart';
import 'progreso.dart';
import 'retos.dart';
import 'widgets.dart';

/// Hoja o diálogo para desbloquear el 1 vs 1 online (solo con 🪙).
Future<void> mostrarDesbloqueoOnline(BuildContext context) async {
  final precio = Progreso.precioDesbloqueoOnline;
  showDialog<void>(
    context: context,
    builder: (c) => ListenableBuilder(
      listenable: progreso,
      builder: (c, _) => AlertDialog(
        title: const Text('Desbloquear Ajedrez 1 vs 1'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.sports_esports_rounded, size: 48, color: TemaApp.oro),
            const SizedBox(height: 12),
            const Text(
              'Acceso permanente al modo online sin apuestas. Entrada y premios fijos. '
              'Para jugar hace falta conexión con el servidor.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ChipDato(Icons.monetization_on_rounded, '🪙 $precio', TemaApp.oro),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Cancelar'),
          ),
          FilledButton.icon(
            onPressed: progreso.monedas >= precio
                ? () async {
                    Navigator.pop(c);
                    final ok = await progreso.desbloquearOnline();
                    if (ok && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('¡Ajedrez 1 vs 1 desbloqueado!'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  }
                : null,
            icon: const Icon(Icons.monetization_on_rounded),
            label: Text('Desbloquear ($precio 🪙)'),
          ),
        ],
      ),
    ),
  );
}

/// Hoja para desbloquear cualquier juego con monedas o viendo un anuncio.
Future<void> mostrarDesbloqueoJuego(BuildContext context, String juego) async {
  final precio = progreso.precioJuego(juego);
  showDialog<void>(
    context: context,
    builder: (c) => ListenableBuilder(
      listenable: progreso,
      builder: (c, _) => AlertDialog(
        title: Text('Desbloquear $juego'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock_open_rounded, size: 48, color: colorJuego(juego)),
            const SizedBox(height: 12),
            Text(
              'Desbloquea $juego de forma permanente con monedas o viendo un anuncio.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                ChipDato(Icons.monetization_on_rounded, '🪙 $precio', TemaApp.oro),
                const ChipDato(Icons.ondemand_video_rounded, '1 anuncio', TemaApp.acentoClaro),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Cancelar'),
          ),
          OutlinedButton.icon(
            onPressed: () async {
              Navigator.pop(c);
              if (await verAnuncio(context)) {
                await progreso.desbloquearJuegoPorAnuncio(juego);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('¡$juego desbloqueado!'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              }
            },
            icon: const Icon(Icons.ondemand_video_rounded),
            label: const Text('Ver anuncio'),
          ),
          FilledButton.icon(
            onPressed: progreso.monedas >= precio
                ? () async {
                    Navigator.pop(c);
                    final ok = await progreso.desbloquearJuego(juego);
                    if (ok && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('¡$juego desbloqueado!'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  }
                : null,
            icon: const Icon(Icons.monetization_on_rounded),
            label: Text('🪙 $precio'),
          ),
        ],
      ),
    ),
  );
}

/// Hoja para desbloquear el modo aleatorio (solo con anuncio).
Future<void> mostrarDesbloqueoAleatorio(BuildContext context) async {
  showDialog<void>(
    context: context,
    builder: (c) => AlertDialog(
      title: const Text('Desbloquear Modo Aleatorio'),
      content: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.bolt_rounded, size: 48, color: TemaApp.oro),
          SizedBox(height: 12),
          Text(
            'El modo de retos aleatorios solo se desbloquea viendo un anuncio recompensado.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c),
          child: const Text('Cancelar'),
        ),
        FilledButton.icon(
          onPressed: () async {
            Navigator.pop(c);
            if (await verAnuncio(context)) {
              await progreso.desbloquearAleatorioPorAnuncio();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('¡Modo Aleatorio desbloqueado!'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            }
          },
          icon: const Icon(Icons.ondemand_video_rounded),
          label: const Text('Ver anuncio'),
        ),
      ],
    ),
  );
}
