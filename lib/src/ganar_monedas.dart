import 'package:flutter/material.dart';
import 'package:app_juego_cognitivo/theme.dart';
import 'anuncios.dart';
import 'progreso.dart';

class GanarMonedas extends StatefulWidget {
  const GanarMonedas({super.key});

  @override
  State<GanarMonedas> createState() => _GanarMonedasEstado();
}

class _GanarMonedasEstado extends State<GanarMonedas> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gana Monedas'),
      ),
      body: ListenableBuilder(
        listenable: progreso,
        builder: (context, _) {
          final vistos = anunciosVistosHoy;
          final tope = limiteAnunciosHoy;
          final premio = premioAnuncio;
          final puede = puedeVerAnuncio;

          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        gradient: TemaApp.degradadoOro,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.monetization_on_rounded,
                        size: 44,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Monedas actuales: 🪙 ${progreso.monedas}',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: TemaApp.texto,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Ve un anuncio recompensado para ganar +$premio 🪙.\n'
                      'Hoy has visto $vistos de $tope anuncios disponibles.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: TemaApp.textoSec,
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: puede
                            ? () async {
                                if (await verAnuncioRecompensado(context)) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('¡+$premio 🪙 acreditadas!'),
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  }
                                }
                              }
                            : null,
                        icon: const Icon(Icons.ondemand_video_rounded),
                        label: Text(
                          puede
                              ? 'Ver anuncio (+ $premio 🪙)'
                              : 'Límite diario alcanzado ($vistos/$tope)',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
