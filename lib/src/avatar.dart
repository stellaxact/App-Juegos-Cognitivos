import 'package:flutter/material.dart';
import '../theme.dart';
import 'cuenta.dart';
import 'progreso.dart';
import 'tienda.dart';

/// Avatar del jugador: su foto de Google o, si se puso uno de la tienda, ese.
/// Con el avatar «Clásico» vuelve la foto.
class AvatarJugador extends StatelessWidget {
  const AvatarJugador({super.key, this.radio = 20, this.soloFoto = false});
  final double radio;

  /// Enseña la foto aunque haya un avatar de la tienda puesto.
  final bool soloFoto;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([cuenta, progreso]),
        builder: (context, _) {
          final foto = soloFoto || progreso.avatar == avatares.first.id
              ? cuenta.usuario?.foto
              : null;
          final icono = Icon(iconoAvatar, color: TemaApp.texto, size: radio * 1.2);
          return CircleAvatar(
            radius: radio,
            backgroundColor: TemaApp.superficie2,
            child: foto == null
                ? icono
                : ClipOval(
                    child: Image.network(
                      foto,
                      width: radio * 2,
                      height: radio * 2,
                      fit: BoxFit.cover,
                      semanticLabel: 'Tu foto de perfil',
                      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                      errorBuilder: (_, __, ___) => icono,
                    ),
                  ),
          );
        },
      );
}
