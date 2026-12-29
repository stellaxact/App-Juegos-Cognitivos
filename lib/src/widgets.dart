import 'dart:async';
import 'package:flutter/material.dart';
import 'package:app_juego_cognitivo/theme.dart';
import 'package:app_juego_cognitivo/src/progreso.dart';
import 'efectos.dart';
import 'ayuda.dart';

const _secciones = [
  ('Inicio', Icons.home_rounded),
  ('Juegos', Icons.grid_view_rounded),
  ('Retos', Icons.bolt_rounded),
  ('Comunidad', Icons.groups_rounded),
  ('Perfil', Icons.person_rounded),
];

/// Barra superior fija de Númina con navegación por secciones.
class BarraApp extends StatelessWidget {
  const BarraApp({required this.seccion, required this.onSeleccionar});

  final int seccion;
  final ValueChanged<int> onSeleccionar;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final ancho = c.maxWidth;
      final compacto = ancho < 1040;
      final muyCompacto = ancho < 500;
      return Container(
        height: 68,
        padding: EdgeInsets.symmetric(horizontal: muyCompacto ? 10 : 22),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [TemaApp.superficie, TemaApp.fondoProfundo],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          border: Border(
            bottom: BorderSide(color: TemaApp.borde, width: 1),
          ),
        ),
        child: Row(children: [
          Row(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: TemaApp.degradadoVerde,
                borderRadius: BorderRadius.circular(12),
                boxShadow: TemaApp.sombraDe(TemaApp.acento, blur: 16),
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.all_inclusive_rounded,
                  color: Colors.black, size: 26),
            ),
            if (!muyCompacto) ...[
              const SizedBox(width: 11),
              const Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                        text: 'Núm',
                        style: TextStyle(
                            color: TemaApp.texto,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5)),
                    TextSpan(
                        text: 'ina',
                        style: TextStyle(
                            color: TemaApp.acentoClaro,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5)),
                  ],
                ),
              ),
            ],
          ]),
          const Spacer(),
          if (!compacto) ...[
            ChipDato(Icons.bolt_rounded, '${progreso.xp} XP', TemaApp.oro),
            const SizedBox(width: 8),
            ChipDato(Icons.monetization_on_rounded, '${progreso.monedas}',
                TemaApp.oro),
            const SizedBox(width: 16),
          ],
          for (var i = 0; i < _secciones.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Tooltip(
                message: _secciones[i].$1,
                child: _BotonNav(
                  icono: _secciones[i].$2,
                  etiqueta: _secciones[i].$1,
                  activo: seccion == i,
                  compacto: compacto,
                  onTap: () => onSeleccionar(i),
                ),
              ),
            ),
        ]),
      );
    });
  }
}

class _BotonNav extends StatelessWidget {
  const _BotonNav({
    required this.icono,
    required this.etiqueta,
    required this.activo,
    required this.compacto,
    required this.onTap,
  });

  final IconData icono;
  final String etiqueta;
  final bool activo;
  final bool compacto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          hoverColor: TemaApp.acento.withValues(alpha: 0.08),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: EdgeInsets.symmetric(
                horizontal: compacto ? 12 : 15, vertical: 9),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: activo
                  ? LinearGradient(
                      colors: [
                        TemaApp.acento.withValues(alpha: 0.22),
                        TemaApp.acento.withValues(alpha: 0.08),
                      ],
                    )
                  : null,
              border: Border.all(
                color: activo
                    ? TemaApp.acento.withValues(alpha: 0.55)
                    : Colors.transparent,
              ),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(icono,
                  size: 19,
                  color: activo ? TemaApp.acentoClaro : TemaApp.textoSec),
              if (!compacto) ...[
                const SizedBox(width: 8),
                Text(etiqueta,
                    style: TextStyle(
                        fontSize: 13.5,
                        fontWeight:
                            activo ? FontWeight.w800 : FontWeight.w600,
                        color: activo
                            ? TemaApp.acentoClaro
                            : TemaApp.textoSec)),
              ],
            ]),
          ),
        ),
      );
}

/// Pastilla compacta con icono y valor (XP, monedas, tiempo...).
class ChipDato extends StatelessWidget {
  const ChipDato(this.icono, this.texto, this.color, {super.key});
  final IconData icono;
  final String texto;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(6, 5, 12, 5),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [TemaApp.superficie2, TemaApp.superficie],
          ),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: TemaApp.bordeClaro.withValues(alpha: 0.7)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(icono, size: 14, color: color),
          ),
          const SizedBox(width: 7),
          Flexible(
            child: Text(texto,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: TemaApp.texto)),
          ),
        ]),
      );
}

/// Etiqueta de estado o dificultad.
class Etiqueta extends StatelessWidget {
  const Etiqueta(this.texto, {super.key, this.color = TemaApp.acento});
  final String texto;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Text(texto,
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: color,
                letterSpacing: 0.2)),
      );
}

/// Encabezado de sección con acción opcional.
class TituloSeccion extends StatelessWidget {
  const TituloSeccion(this.titulo, {super.key, this.accion, this.onAccion});
  final String titulo;
  final String? accion;
  final VoidCallback? onAccion;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(children: [
          Container(
            width: 4,
            height: 22,
            margin: const EdgeInsets.only(right: 11),
            decoration: BoxDecoration(
              gradient: TemaApp.degradadoVerde,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Expanded(
            child: Text(titulo, style: Theme.of(context).textTheme.titleLarge),
          ),
          if (accion != null)
            TextButton.icon(
              onPressed: onAccion,
              icon: const Icon(Icons.arrow_forward_rounded, size: 15),
              label: Text(accion!,
                  style: const TextStyle(
                      color: TemaApp.acentoClaro, fontWeight: FontWeight.w800)),
            ),
        ]),
      );
}

/// Tarjeta del catálogo con icono en bloque de color, nivel y botón de jugar.
class TarjetaJuego extends StatefulWidget {
  const TarjetaJuego({
    required this.nombre,
    required this.icono,
    required this.subtitulo,
    required this.disponible,
    required this.onTap,
    this.color = TemaApp.acento,
    this.nivel,
    this.desbloqueado = true,
    this.precio,
    this.onDesbloquear,
    super.key,
  });

  final String nombre;
  final IconData icono;
  final String subtitulo;
  final bool disponible;
  final VoidCallback? onTap;
  final Color color;
  final int? nivel;
  final bool desbloqueado;
  final int? precio;
  final VoidCallback? onDesbloquear;
  @override
  State<TarjetaJuego> createState() => _TarjetaJuegoEstado();
}

class _TarjetaJuegoEstado extends State<TarjetaJuego> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.color;
    final activo = widget.disponible;
    final libre = widget.desbloqueado;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      transform: Matrix4.translationValues(0, _hover && activo ? -3 : 0, 0),
      decoration: BoxDecoration(
        gradient: activo
            ? (libre
                ? TemaApp.degradadoTarjeta
                : LinearGradient(
                    colors: [
                      Color.lerp(c, TemaApp.superficie, 0.82)!,
                      TemaApp.superficie,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ))
            : null,
        color: activo ? null : TemaApp.superficie,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _hover && activo
              ? c.withValues(alpha: 0.75)
              : (libre
                  ? TemaApp.borde.withValues(alpha: 0.8)
                  : c.withValues(alpha: 0.35)),
          width: _hover && activo ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
              color: const Color(0x66000000),
              offset: Offset(0, _hover && activo ? 6 : 4)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: activo
              ? (libre ? widget.onTap : widget.onDesbloquear)
              : null,
          onHover: (v) => setState(() => _hover = v),
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Row(children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: activo ? null : TemaApp.superficie2,
                  gradient: activo
                      ? LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color.lerp(c, Colors.white, .35)!, Color.lerp(c, Colors.black, .2)!])
                      : null,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: activo
                          ? c.withValues(alpha: 0.35)
                          : TemaApp.borde),
                  boxShadow: activo ? TemaApp.sombraDe(c, blur: 14) : null,
                ),
                alignment: Alignment.center,
                child: Icon(widget.icono,
                    size: 28,
                    color: activo
                        ? Colors.white
                        : TemaApp.textoSec.withValues(alpha: 0.4)),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.nombre,
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: activo
                                ? TemaApp.texto
                                : TemaApp.textoSec.withValues(alpha: 0.5))),
                    const SizedBox(height: 4),
                    Text(widget.subtitulo,
                        style: TextStyle(
                            fontSize: 12.5,
                            color: activo
                                ? TemaApp.textoSec
                                : TemaApp.textoSec.withValues(alpha: 0.4))),
                    if (activo && widget.nivel != null) ...[
                      const SizedBox(height: 9),
                      Row(children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(5),
                            child: LinearProgressIndicator(
                              value: (widget.nivel! - 1) /
                                  (Progreso.maxNivel - 1).toDouble(),
                              minHeight: 5,
                              backgroundColor: TemaApp.superficie3,
                              valueColor: AlwaysStoppedAnimation(c),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('Nv ${widget.nivel}',
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: c)),
                      ]),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              if (activo && libre)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                  decoration: BoxDecoration(
                    gradient: _hover ? TemaApp.degradadoVerde : null,
                    color: _hover ? null : TemaApp.acento.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: TemaApp.acento.withValues(alpha:
                            _hover ? 0.9 : 0.35)),
                    boxShadow: _hover
                        ? TemaApp.sombraDe(TemaApp.acento, blur: 14)
                        : null,
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text('Jugar',
                        style: TextStyle(
                            color: _hover ? Colors.black : TemaApp.acentoClaro,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(width: 3),
                    Icon(Icons.arrow_forward_rounded,
                        size: 16,
                        color: _hover ? Colors.black : TemaApp.acentoClaro),
                  ]),
                )
              else if (activo)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
                  decoration: BoxDecoration(
                    gradient: _hover ? TemaApp.degradadoOro : null,
                    color: _hover ? null : c.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: c.withValues(alpha: 0.45)),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.lock_rounded,
                        size: 15, color: _hover ? Colors.black : c),
                    const SizedBox(width: 4),
                    Text(widget.precio != null ? '🪙 ${widget.precio}' : 'Anuncio',
                        style: TextStyle(
                            color: _hover ? Colors.black : TemaApp.texto,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800)),
                  ]),
                )
              else
                const Etiqueta('Próximo', color: TemaApp.textoSec),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Variantes visuales de los botones de acción.
enum EstiloBoton { tonal, primario, contorno, oscuro }

/// Botón reutilizable con estados de hover/presión y acabados con volumen.
class Boton extends StatefulWidget {
  const Boton(
    this.texto,
    this.onPressed, {
    super.key,
    this.icono,
    this.estilo = EstiloBoton.tonal,
    this.color,
    this.expandido = false,
    this.compacto = false,
    this.altura,
  });

  final String texto;
  final VoidCallback onPressed;
  final IconData? icono;
  final EstiloBoton estilo;
  final Color? color;
  final bool expandido;
  final bool compacto;
  final double? altura;

  @override
  State<Boton> createState() => _BotonEstado();
}

class _BotonEstado extends State<Boton> {
  bool _hover = false;
  bool _presionado = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.color ?? TemaApp.acento;
    final primario = widget.estilo == EstiloBoton.primario;
    final contorno = widget.estilo == EstiloBoton.contorno;
    final oscuro = widget.estilo == EstiloBoton.oscuro;
    final fg = primario
        ? Colors.black
        : (contorno || oscuro ? (oscuro ? TemaApp.acentoClaro : c) : TemaApp.texto);
    final padding = widget.compacto
        ? const EdgeInsets.symmetric(horizontal: 12, vertical: 9)
        : const EdgeInsets.symmetric(horizontal: 18, vertical: 13);

    return Padding(
      padding: const EdgeInsets.all(4),
      child: AnimatedScale(
        scale: _presionado ? 0.96 : 1,
        duration: const Duration(milliseconds: 90),
        child: MouseRegion(
          onEnter: (_) => setState(() => _hover = true),
          onExit: (_) => setState(() => _hover = false),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onPressed,
              onTapDown: (_) => setState(() => _presionado = true),
              onTapUp: (_) => setState(() => _presionado = false),
              onTapCancel: () => setState(() => _presionado = false),
              onHover: (v) => setState(() => _hover = v),
              borderRadius: BorderRadius.circular(14),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                constraints: widget.altura != null
                    ? BoxConstraints(minHeight: widget.altura!)
                    : null,
                padding: padding,
                decoration: BoxDecoration(
                  gradient: primario
                      ? TemaApp.degradadoVerde
                      : (_hover && !contorno && !oscuro
                          ? const LinearGradient(
                              colors: [
                                TemaApp.superficie3,
                                TemaApp.superficie2,
                              ],
                            )
                          : null),
                  color: !primario && !(_hover && !contorno && !oscuro)
                      ? (oscuro
                          ? Colors.black.withValues(alpha: 0.82)
                          : contorno
                              ? (_hover
                                  ? c.withValues(alpha: 0.12)
                                  : Colors.transparent)
                              : TemaApp.superficie2)
                      : null,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: primario
                        ? TemaApp.acentoClaro.withValues(alpha: 0.7)
                        : (contorno || oscuro
                            ? c.withValues(alpha: _hover ? 0.95 : 0.5)
                            : (_hover ? c.withValues(alpha: 0.5) : TemaApp.borde)),
                    width: _hover ? 1.5 : 1,
                  ),
                  boxShadow: primario
                      ? [
                          BoxShadow(
                              color: TemaApp.acentoOscuro,
                              offset: Offset(0, _presionado ? 1 : 4))
                        ]
                      : (contorno
                          ? null
                          : [
                              BoxShadow(
                                  color: const Color(0x66000000),
                                  offset: Offset(0, _presionado ? 1 : 3))
                            ]),
                ),
                child: Row(
                  mainAxisSize:
                      widget.expandido ? MainAxisSize.max : MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.icono != null) ...[
                      Icon(widget.icono,
                          size: widget.altura != null && widget.altura! >= 64
                              ? 30
                              : 18,
                          color: fg),
                      const SizedBox(width: 10),
                    ],
                    Flexible(
                      child: Text(widget.texto,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: widget.altura != null &&
                                      widget.altura! >= 64
                                  ? 18
                                  : (widget.compacto ? 13 : 14),
                              fontWeight: FontWeight.w800,
                              color: fg)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Botón cuadrado con relieve para tableros, teclados y controles direccionales.
class BotonTactil extends StatefulWidget {
  const BotonTactil({
    super.key,
    required this.child,
    required this.onPressed,
    this.color,
    this.fondo,
    this.borde,
    this.tamano = 48,
    this.radio = 12,
    this.sombra,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final Color? color;
  final Color? fondo;
  final Color? borde;
  final double tamano;
  final double radio;
  final Color? sombra;

  @override
  State<BotonTactil> createState() => _BotonTactilEstado();
}

class _BotonTactilEstado extends State<BotonTactil> {
  bool _presionado = false;

  @override
  Widget build(BuildContext context) => AnimatedScale(
        scale: _presionado ? 0.93 : 1,
        duration: const Duration(milliseconds: 80),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onPressed,
            onTapDown: widget.onPressed == null
                ? null
                : (_) => setState(() => _presionado = true),
            onTapUp: widget.onPressed == null
                ? null
                : (_) => setState(() => _presionado = false),
            onTapCancel: () => setState(() => _presionado = false),
            borderRadius: BorderRadius.circular(widget.radio),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              width: widget.tamano,
              height: widget.tamano,
              decoration: BoxDecoration(
                gradient: widget.fondo == null && widget.sombra == null
                    ? const LinearGradient(
                        colors: [TemaApp.superficie3, TemaApp.superficie2],
                      )
                    : null,
                color: widget.fondo,
                borderRadius: BorderRadius.circular(widget.radio),
                border: Border.all(
                    color: widget.borde ?? TemaApp.bordeClaro,
                    width: 1),
                boxShadow: [
                  BoxShadow(
                    color: (widget.sombra ?? Colors.black)
                        .withValues(alpha: 0.25),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: DefaultTextStyle(
                style: TextStyle(
                    color: widget.color ?? TemaApp.texto,
                    fontWeight: FontWeight.w800,
                    fontSize: 18),
                child: widget.child,
              ),
            ),
          ),
        ),
      );
}

/// Indicador de nivel de un juego (20 niveles por juego).
class BarraNivel extends StatelessWidget {
  const BarraNivel(this.juego, this.nivel,
      {super.key, this.color = TemaApp.acento});
  final String juego;
  final int nivel;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Text('Nivel $nivel de ${Progreso.maxNivel}',
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w800, color: TemaApp.texto)),
            const Spacer(),
            Etiqueta(progreso.rango(juego), color: color),
          ]),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: (nivel - 1) / (Progreso.maxNivel - 1),
              minHeight: 8,
              backgroundColor: TemaApp.superficie3,
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
        ],
      );
}

/// Tarjeta de reto con icono del juego, dificultad, estado y botón de acción.
class TarjetaReto extends StatefulWidget {
  const TarjetaReto({
    required this.titulo,
    required this.descripcion,
    required this.dificultad,
    required this.icono,
    required this.color,
    required this.completado,
    required this.onResolver,
    this.numero,
    this.desbloqueado = true,
    this.precio,
    super.key,
  });
  final String titulo;
  final String descripcion;
  final String dificultad;
  final IconData icono;
  final Color color;
  final bool completado;
  final VoidCallback onResolver;
  final int? numero;
  final bool desbloqueado;
  final int? precio;
  @override
  State<TarjetaReto> createState() => _TarjetaRetoEstado();
}

class _TarjetaRetoEstado extends State<TarjetaReto> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.color;
    final dificultadColor = widget.dificultad == 'Fácil'
        ? TemaApp.acento
        : widget.dificultad == 'Medio'
            ? TemaApp.azul
            : TemaApp.rojo;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        gradient: TemaApp.degradadoTarjeta,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: _hover ? c.withValues(alpha: 0.65) : TemaApp.borde,
            width: _hover ? 1.5 : 1),
        boxShadow: _hover
            ? TemaApp.sombraDe(c, blur: 20)
            : [const BoxShadow(color: Color(0x2B000000), blurRadius: 8, offset: Offset(0, 3))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onResolver,
          onHover: (v) => setState(() => _hover = v),
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Row(children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  gradient: TemaApp.degradadoDe(c),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: c.withValues(alpha: 0.35)),
                  boxShadow: TemaApp.sombraDe(c, blur: 12),
                ),
                alignment: Alignment.center,
                child: Icon(widget.icono, color: c, size: 25),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      if (widget.numero != null) ...[
                        Text('#${widget.numero}  ',
                            style: const TextStyle(
                                color: TemaApp.oro,
                                fontSize: 12,
                                fontWeight: FontWeight.w800)),
                      ],
                      Expanded(
                        child: Text(widget.titulo,
                            style: Theme.of(context).textTheme.titleMedium),
                      ),
                    ]),
                    const SizedBox(height: 4),
                    Text(widget.descripcion,
                        style: Theme.of(context).textTheme.bodySmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 9),
                    Wrap(spacing: 6, runSpacing: 6, children: [
                      Etiqueta(widget.dificultad, color: dificultadColor),
                      if (widget.completado)
                        const Etiqueta('✓ Superado', color: TemaApp.acentoClaro),
                      if (!widget.desbloqueado)
                        Etiqueta(
                            widget.precio != null
                                ? '🔒 🪙 ${widget.precio} o anuncio'
                                : '🔒 Bloqueado',
                            color: TemaApp.oro),
                    ]),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding:
                    const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                decoration: BoxDecoration(
                  gradient: (widget.completado || !widget.desbloqueado)
                      ? null
                      : TemaApp.degradadoVerde,
                  color: (widget.completado || !widget.desbloqueado)
                      ? TemaApp.superficie3
                      : null,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: (widget.completado || !widget.desbloqueado)
                          ? TemaApp.bordeClaro
                          : TemaApp.acentoClaro.withValues(alpha: 0.7)),
                  boxShadow: (widget.completado || !widget.desbloqueado)
                      ? null
                      : TemaApp.sombraDe(TemaApp.acento, blur: 12),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(
                      !widget.desbloqueado
                          ? Icons.lock_rounded
                          : (widget.completado
                              ? Icons.replay_rounded
                              : Icons.play_arrow_rounded),
                      size: 17,
                      color: (widget.completado || !widget.desbloqueado)
                          ? TemaApp.texto
                          : Colors.black),
                  const SizedBox(width: 5),
                  Text(!widget.desbloqueado
                      ? 'Abrir'
                      : (widget.completado ? 'Repetir' : 'Resolver'),
                      style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12.5,
                          color: (widget.completado || !widget.desbloqueado)
                              ? TemaApp.texto
                              : Colors.black)),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

const _juegosConAyuda = [
  '2048', 'Torres de Hanoi', 'Cálculo mental', 'Mastermind',
  'Memoria numérica', 'Secuencias y patrones', 'Acertijos matemáticos', 'KenKen',
  'Kakuro', 'Nonogram', 'Crucigramas matemáticos',
];

/// Marco comun de los juegos que no tienen pantalla propia: incluye cronómetro.
class Marco extends StatefulWidget {
  const Marco({super.key, required this.titulo, required this.child});

  final String titulo;
  final Widget child;

  @override
  State<Marco> createState() => _MarcoEstado();
}

class _MarcoEstado extends State<Marco> {
  late final Timer reloj;
  int s = 0;

  @override
  void initState() {
    super.initState();
    progreso.inicio = DateTime.now();
    reloj = Timer.periodic(const Duration(seconds: 1), (_) => setState(() => s++));
  }

  @override
  void dispose() {
    reloj.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(widget.titulo),
          actions: [
            for (final j in _juegosConAyuda)
              if (widget.titulo.contains(j)) Ayuda(j),
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: ChipDato(Icons.timer_rounded,
                  '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}',
                  TemaApp.acentoClaro),
            ),
          ],
        ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.topCenter,
              radius: 1.2,
              colors: [Color(0xFF45413C), TemaApp.fondo],
            ),
          ),
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: entrada(widget.child),
              ),
            ),
          ),
        ),
      );
}

/// Medalla luminosa reutilizable para los diálogos de resultado.
Widget MedallaResultado(bool gano, {double tamano = 76}) {
  final medalla = Container(
      width: tamano,
      height: tamano,
      decoration: BoxDecoration(
        gradient: gano ? TemaApp.degradadoOro : TemaApp.degradadoDe(TemaApp.rojo),
        shape: BoxShape.circle,
        border: Border.all(
            color: gano
                ? Colors.white.withValues(alpha: 0.4)
                : TemaApp.rojo.withValues(alpha: 0.5),
            width: 2),
        boxShadow: [
          BoxShadow(
              color: (gano ? TemaApp.oro : TemaApp.rojo)
                  .withValues(alpha: 0.32),
              blurRadius: 24,
              spreadRadius: 2),
        ],
      ),
      alignment: Alignment.center,
      child: Icon(
          gano ? Icons.emoji_events_rounded : Icons.restart_alt_rounded,
          size: tamano * 0.5,
          color: gano ? Colors.black87 : TemaApp.texto),
  );
  return gano ? confeti(rebote(true, medalla)) : sacudida(medalla);
}

/// Diálogo de fin de partida con recompensa de XP y acceso al siguiente nivel.
Future<void> terminar(BuildContext context, String juego, int nivel,
    {bool gano = true,
    String detalle = '',
    VoidCallback? onSiguiente,
    String textoSiguiente = 'Siguiente nivel'}) async {
  if (gano) await progreso.completar(juego, nivel);
  if (!context.mounted) return;
  final puedeSeguir = gano && onSiguiente != null && nivel < Progreso.maxNivel;
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (c) => AlertDialog(
      contentPadding: const EdgeInsets.fromLTRB(24, 30, 24, 18),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        MedallaResultado(gano),
        const SizedBox(height: 18),
        Text(gano
            ? (nivel >= Progreso.maxNivel
                ? '¡Nivel máximo alcanzado!'
                : 'Nivel $nivel superado')
            : 'Inténtalo de nuevo',
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 22, fontWeight: FontWeight.w800, color: TemaApp.texto)),
        const SizedBox(height: 8),
        Text(detalle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: TemaApp.textoSec)),
        if (gano) ...[
          const SizedBox(height: 16),
          Wrap(spacing: 8, children: [
            ChipDato(Icons.bolt_rounded, '+${progreso.ultimaXp} XP', TemaApp.oro),
            ChipDato(Icons.monetization_on_rounded,
                '+${progreso.ultimasMonedas}', TemaApp.oro),
          ]),
        ],
        const SizedBox(height: 20),
        if (puedeSeguir) ...[
          SizedBox(
            width: double.infinity,
            child: Boton(textoSiguiente,
                () {
                  Navigator.pop(c);
                  onSiguiente();
                },
                icono: Icons.arrow_forward_rounded,
                estilo: EstiloBoton.primario,
                expandido: true),
          ),
          const SizedBox(height: 6),
          Center(
            child: TextButton(
              onPressed: () {
                Navigator.pop(c);
                Navigator.pop(context);
              },
              child: const Text('Volver'),
            ),
          ),
        ] else
          Center(
            child: Boton('Volver', () => Navigator.pop(c),
                estilo: EstiloBoton.primario),
          ),
      ]),
    ),
  );
  if (context.mounted && !puedeSeguir) Navigator.pop(context);
}
