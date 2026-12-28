import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme.dart';
import 'progreso.dart';
import 'tienda.dart';

/// Barra superior: perfil y racha a la izquierda, nombre y monedas.
class BarraSuperior extends StatelessWidget {
  const BarraSuperior({super.key, required this.onPerfil});
  final VoidCallback onPerfil;

  Widget _dato(IconData icono, Color color, String valor) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icono, color: color, size: 24),
        const SizedBox(width: 3),
        Text(valor,
            style: const TextStyle(
                color: TemaApp.texto, fontWeight: FontWeight.w800)),
      ]);

  @override
  Widget build(BuildContext context) => Container(
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        color: TemaApp.fondoProfundo,
        child: Row(children: [
          InkWell(
            onTap: onPerfil,
            child: Container(
              padding: EdgeInsets.all(marcoPerfil == null ? 0 : 3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: marcoPerfil == null
                    ? null
                    : Border.all(color: marcoPerfil!, width: 2.5),
              ),
              child: CircleAvatar(
                  backgroundColor: TemaApp.superficie2,
                  child: Icon(iconoAvatar, color: TemaApp.texto)),
            ),
          ),
          const SizedBox(width: 10),
          _dato(Icons.local_fire_department_rounded, Colors.deepOrange,
              '${progreso.racha}'),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('Númina',
                  style: GoogleFonts.fredoka(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      color: TemaApp.texto)),
            ),
          ),
          InkWell(
            onTap: () => Navigator.push(context,
                MaterialPageRoute<void>(builder: (_) => const Tienda())),
            child: _dato(Icons.monetization_on_rounded, TemaApp.oro,
                '${progreso.monedas}'),
          ),
          const SizedBox(width: 10),
          _dato(Icons.bolt_rounded, Colors.lightBlueAccent, '${progreso.xp}'),
        ]),
      );
}

/// Barra inferior con las cinco secciones.
class BarraInferior extends StatelessWidget {
  const BarraInferior(
      {super.key, required this.seccion, required this.onSeleccionar});
  final int seccion;
  final ValueChanged<int> onSeleccionar;

  static const _items = [
    ('Inicio', Icons.home_rounded),
    ('Juegos', Icons.extension_rounded),
    ('Retos', Icons.emoji_events_rounded),
    ('Comunidad', Icons.groups_rounded),
    ('Perfil', Icons.account_circle_rounded),
  ];

  @override
  Widget build(BuildContext context) => Material(
        color: TemaApp.fondoProfundo,
        child: SafeArea(
          top: false,
          child: Row(children: [
            for (final (i, item) in _items.indexed)
              Expanded(
                child: Tooltip(
                  message: item.$1,
                  child: InkWell(
                  onTap: () => onSeleccionar(i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(item.$2,
                          size: 28,
                          color: seccion == i
                              ? TemaApp.acentoClaro
                              : TemaApp.textoSec),
                      FittedBox(
                        child: Text(item.$1,
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: seccion == i
                                    ? TemaApp.texto
                                    : TemaApp.textoSec)),
                      ),
                    ]),
                  ),
                ),
                ),
              ),
          ]),
        ),
      );
}
