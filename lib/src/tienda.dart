import 'package:flutter/material.dart';

import '../theme.dart';
import 'anuncios.dart';
import 'desbloqueos.dart';
import 'progreso.dart';
import 'servicio.dart';
import 'widgets.dart';

class Articulo {
  const Articulo(
    this.id,
    this.nombre,
    this.precio, {
    this.icono,
    this.colores,
    this.borde,
    this.categoria,
  });
  final String id, nombre;
  final int precio; // 0 = incluido
  final IconData? icono; // avatares y marcos
  final (Color, Color)? colores; // tableros: casilla clara y oscura
  final Color? borde; // marcos de perfil
  final String? categoria;

  String get tipo => categoria ?? (icono != null ? 'avatar' : 'tablero');
}

const avatares = [
  Articulo('persona', 'Clásico', 0, icono: Icons.person_rounded),
  Articulo('cohete', 'Cohete', 30, icono: Icons.rocket_launch_rounded),
  Articulo('mascota', 'Mascota', 40, icono: Icons.pets_rounded),
  Articulo('rayo', 'Rayo', 60, icono: Icons.flash_on_rounded),
  Articulo('genio', 'Genio', 100, icono: Icons.psychology_rounded),
  Articulo('campeon', 'Campeón', 200, icono: Icons.emoji_events_rounded),
  Articulo('estrella', 'Estrella', 35, icono: Icons.auto_awesome_rounded),
  Articulo('planeta', 'Planeta', 45, icono: Icons.public_rounded),
  Articulo('ajedrez', 'Alfil', 50, icono: Icons.castle_rounded),
  Articulo('gata', 'Gata', 55, icono: Icons.pets_rounded),
  Articulo('diamante', 'Diamante', 120, icono: Icons.diamond_rounded),
  Articulo('fuego', 'Llama', 150, icono: Icons.local_fire_department_rounded),
];

const tableros = [
  Articulo('verde', 'Menta clásica', 0,
      colores: (TemaApp.casillaClara, TemaApp.casillaOscura)),
  Articulo('madera', 'Madera', 60,
      colores: (Color(0xFFF0D9B5), Color(0xFFB58863))),
  Articulo('oceano', 'Océano', 80,
      colores: (Color(0xFFDEE9F2), Color(0xFF5D85B0))),
  Articulo('rosa', 'Cerezo', 100,
      colores: (Color(0xFFFBE3EA), Color(0xFFC9718C))),
  Articulo('noche', 'Noche', 150,
      colores: (Color(0xFFB9B6D3), Color(0xFF5A5480))),
  Articulo('ambar', 'Ámbar', 70,
      colores: (Color(0xFFFFE9B8), Color(0xFFD98C3F))),
  Articulo('menta', 'Menta viva', 90,
      colores: (Color(0xFFD9F8E8), Color(0xFF48B998))),
  Articulo('lava', 'Lava', 110,
      colores: (Color(0xFFFFDCC9), Color(0xFFE0684F))),
  Articulo('cielo', 'Cielo', 130,
      colores: (Color(0xFFDCEEFF), Color(0xFF6AA0E8))),
  Articulo('grafito', 'Grafito', 180,
      colores: (Color(0xFFCFD5E3), Color(0xFF46506B))),
];

const marcos = [
  Articulo('ninguno', 'Sin marco', 0,
      icono: Icons.circle_outlined, borde: TemaApp.bordeClaro,
      categoria: 'marco'),
  Articulo('turquesa', 'Turquesa', 40,
      icono: Icons.radio_button_checked_rounded, borde: TemaApp.acento,
      categoria: 'marco'),
  Articulo('oro', 'Oro', 70,
      icono: Icons.workspace_premium_rounded, borde: TemaApp.oro,
      categoria: 'marco'),
  Articulo('violeta', 'Aurora', 90,
      icono: Icons.auto_awesome_rounded, borde: TemaApp.violeta,
      categoria: 'marco'),
  Articulo('rosa', 'Coral', 110,
      icono: Icons.favorite_rounded, borde: TemaApp.rosa,
      categoria: 'marco'),
  Articulo('leyenda', 'Leyenda', 220,
      icono: Icons.emoji_events_rounded, borde: TemaApp.azul,
      categoria: 'marco'),
];

IconData get iconoAvatar => avatares
    .firstWhere((a) => a.id == progreso.equipado('avatar'),
        orElse: () => avatares.first)
    .icono!;

/// Color del marco de perfil equipado (null = sin marco).
Color? get marcoPerfil {
  final id = progreso.equipado('marco') ?? 'ninguno';
  return marcos.firstWhere((m) => m.id == id, orElse: () => marcos.first).borde;
}

/// Tablero equipado para un juego concreto, con herencia del tablero global.
String get _tableroGlobal =>
    progreso.equipado('tablero') ?? tableros.first.id;

String tableroEquipado(String juego) =>
    progreso.equipado('tablero_$juego') ?? _tableroGlobal;

(Color, Color) coloresTableroPara(String juego) => tableros
    .firstWhere((a) => a.id == tableroEquipado(juego),
        orElse: () => tableros.first)
    .colores!;

(Color, Color) get coloresTablero => coloresTableroPara('Ajedrez');

const _ordenes = [
  ('xp', 'XP', Icons.bolt_rounded),
  ('niveles', 'Niveles', Icons.military_tech_rounded),
  ('retos', 'Retos', Icons.emoji_events_rounded),
  ('racha', 'Racha', Icons.local_fire_department_rounded),
  ('elo', 'ELO', Icons.sports_esports_rounded),
];

class Tienda extends StatefulWidget {
  const Tienda({super.key});

  @override
  State<Tienda> createState() => _TiendaEstado();
}

class _TiendaEstado extends State<Tienda> {
  String _orden = 'xp';
  List<Map<String, dynamic>> _top = [];
  bool _cargando = false;

  @override
  void initState() {
    super.initState();
    _cargarTop();
  }

  Future<void> _cargarTop() async {
    setState(() => _cargando = true);
    final lista = await servicio.top(_orden);
    if (!mounted) return;
    setState(() {
      _top = lista;
      _cargando = false;
    });
  }

  Future<void> _tocar(BuildContext context, Articulo a, [String? juego]) async {
    final tipo = juego == null ? a.tipo : 'tablero_$juego';
    if (a.precio == 0 || progreso.tiene(a.id)) {
      await progreso.equipar(tipo, a.id);
      return;
    }
    final falta = a.precio - progreso.monedas;
    final si = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(falta > 0 ? 'Aún no te alcanza' : '¿Comprar ${a.nombre}?'),
        content: Text(falta > 0
            ? 'Te faltan $falta monedas. Gánalas superando niveles, retos o viendo anuncios.'
            : 'Cuesta ${a.precio} monedas. Se desbloquea de forma permanente.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c), child: const Text('Cerrar')),
          if (falta <= 0)
            FilledButton(
                onPressed: () => Navigator.pop(c, true),
                child: const Text('Comprar')),
        ],
      ),
    );
    if (si == true) {
      if (juego != null) {
        if (await progreso.comprar(a.id, a.precio, 'tablero', a.nombre)) {
          await progreso.equipar('tablero_$juego', a.id);
        }
      } else {
        await progreso.comprar(a.id, a.precio, a.tipo, a.nombre);
      }
    }
  }

  Widget _tarjeta(BuildContext context, Articulo a, [String? juego]) {
    final tipo = juego == null ? a.tipo : 'tablero_$juego';
    final propio = a.precio == 0 || progreso.tiene(a.id);
    final puesto = (juego != null
            ? tableroEquipado(juego)
            : progreso.equipado(tipo)) ==
        a.id;
    return InkWell(
      onTap: () => _tocar(context, a, juego),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          gradient: puesto
              ? LinearGradient(colors: [
                  TemaApp.acento.withValues(alpha: 0.18),
                  TemaApp.superficie,
                ])
              : TemaApp.degradadoTarjeta,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: puesto ? TemaApp.oro : TemaApp.borde, width: puesto ? 2 : 1),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          if (a.borde != null)
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: a.borde!, width: 4),
                color: TemaApp.superficie2,
              ),
              alignment: Alignment.center,
              child: Icon(a.icono, size: 26, color: a.borde),
            )
          else if (a.icono != null)
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: TemaApp.superficie2,
                border: Border.all(color: TemaApp.bordeClaro.withValues(alpha: .5)),
              ),
              alignment: Alignment.center,
              child: Icon(a.icono, size: 32, color: TemaApp.texto),
            )
          else
            SizedBox(
              width: 56,
              height: 56,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: GridView.count(
                  crossAxisCount: 2,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    for (final c in [
                      a.colores!.$1,
                      a.colores!.$2,
                      a.colores!.$2,
                      a.colores!.$1
                    ])
                      ColoredBox(color: c)
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          Text(a.nombre,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
          const SizedBox(height: 3),
          Text(puesto ? '✓ En uso' : (propio ? 'Usar' : '🪙 ${a.precio}'),
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: puesto ? TemaApp.oro : TemaApp.textoSec)),
        ]),
      ),
    );
  }

  Widget _seccion(BuildContext context, String titulo, List<Articulo> lista,
          {String? juego}) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        TituloSeccion(titulo),
        GridView.extent(
          maxCrossAxisExtent: 140,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 0.82,
          children: [for (final a in lista) _tarjeta(context, a, juego)],
        ),
        const SizedBox(height: 14),
      ]);

  Widget _bannerAnuncio() {
    final vistos = anunciosVistosHoy;
    final tope = limiteAnunciosHoy;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: TemaApp.degradadoVerde,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: TemaApp.acentoClaro, width: 1.5),
        boxShadow: TemaApp.sombraDe(TemaApp.acento, blur: 24),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const Icon(Icons.play_circle_filled_rounded,
              size: 42, color: Colors.black),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Gana monedas viendo anuncios',
                    style: TextStyle(
                        color: Colors.black,
                        fontSize: 18,
                        fontWeight: FontWeight.w800)),
                Text('+$premioAnuncio 🪙 por anuncio · Hoy $vistos de $tope',
                    style: const TextStyle(
                        color: Colors.black, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ]),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: (vistos / tope).clamp(0.0, 1.0),
            minHeight: 7,
            backgroundColor: Colors.black12,
            valueColor: const AlwaysStoppedAnimation(Colors.black87),
          ),
        ),
        const SizedBox(height: 14),
        Boton(
          puedeVerAnuncio
              ? 'Ver anuncio · +$premioAnuncio 🪙'
              : 'Límite diario alcanzado',
          () async {
            if (await verAnuncioRecompensado(context)) {
              ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('¡+$premioAnuncio 🪙 acreditadas!')));
            }
          },
          icono: Icons.ad_units_rounded,
          estilo: EstiloBoton.oscuro,
          expandido: true,
          altura: 78,
        ),
      ]),
    );
  }

  Widget _desbloqueos() {
    final bloqueados = progreso.bloqueadosDe(Progreso.preciosDesbloqueo.keys);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const TituloSeccion('Desbloquea más juegos'),
      if (bloqueados.isEmpty)
        const Card(
            child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('¡Ya tienes desbloqueados los 14 juegos!'),
        ))
      else
        ...bloqueados.map((j) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  leading: const Icon(Icons.lock_rounded,
                      color: TemaApp.violeta),
                  title: Text(j,
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text('🪙 ${progreso.precioJuego(j)} o con un anuncio'),
                  trailing: FilledButton.tonal(
                    onPressed: () => mostrarDesbloqueoJuego(context, j),
                    child: const Text('Abrir'),
                  ),
                ),
              ),
            )),
      const SizedBox(height: 6),
      Card(
        child: ListTile(
          leading: const Icon(Icons.shuffle_rounded, color: TemaApp.acento),
          title: const Text('Reto sorpresa'),
          subtitle: const Text('Solo con anuncio'),
          trailing: progreso.aleatorioDesbloqueado
              ? const Icon(Icons.check_circle_rounded,
                  color: TemaApp.acentoClaro)
              : FilledButton.tonal(
                  onPressed: () => mostrarDesbloqueoAleatorio(context),
                  child: const Text('Ver anuncio'),
                ),
        ),
      ),
      const SizedBox(height: 8),
      Card(
        child: ListTile(
          leading: const Icon(Icons.sports_esports_rounded, color: TemaApp.azul),
          title: const Text('Ajedrez 1 vs 1'),
          subtitle: const Text('Solo con monedas · no es apuesta'),
          trailing: progreso.onlineDesbloqueado
              ? const Icon(Icons.check_circle_rounded,
                  color: TemaApp.acentoClaro)
              : FilledButton.tonal(
                  onPressed: () => mostrarDesbloqueoOnline(context),
                  child: const Text('Abrir'),
                ),
        ),
      ),
      const SizedBox(height: 16),
    ]);
  }

  Widget _tablaPosiciones() {
    final valorDe = (Map<String, dynamic> c) => switch (_orden) {
          'niveles' => '${c['niveles'] ?? 0} niveles',
          'retos' => '${c['retos'] ?? 0} retos',
          'racha' => '${c['racha'] ?? 0} días',
          'elo' => 'ELO ${c['elo'] ?? 1200}',
          _ => '${c['xp'] ?? 0} XP',
        };
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(
            child: TituloSeccion('Tabla de posiciones',
                accion: 'Actualizar', onAccion: _cargarTop)),
      ]),
      SizedBox(
        height: 40,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: _ordenes.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final (clave, etiqueta, icono) = _ordenes[i];
            final activo = _orden == clave;
            return ChoiceChip(
              avatar: Icon(icono,
                  size: 15,
                  color: activo ? TemaApp.acentoClaro : TemaApp.textoSec),
              label: Text(etiqueta),
              selected: activo,
              onSelected: (_) {
                setState(() => _orden = clave);
                _cargarTop();
              },
              labelStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: activo ? TemaApp.acentoClaro : TemaApp.textoSec),
            );
          },
        ),
      ),
      const SizedBox(height: 12),
      if (_cargando)
        const Padding(
            padding: EdgeInsets.all(20),
            child: Center(child: CircularProgressIndicator()))
      else if (_top.isEmpty)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              servicio.enLinea
                  ? 'Aún no hay jugadores en esta clasificación.'
                  : 'Conéctate al servidor para ver la tabla mundial.',
              textAlign: TextAlign.center,
            ),
          ),
        )
      else
        ..._top.take(8).map((c) {
          final pos = (c['posicion'] as int?) ?? 0;
          final yo = c['id'] == servicio.idCuenta;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              color: yo ? TemaApp.acento.withValues(alpha: .14) : null,
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: pos == 1
                      ? TemaApp.oro
                      : (pos == 2
                          ? const Color(0xFFCBD5E8)
                          : (pos == 3
                              ? const Color(0xFFD99A6C)
                              : TemaApp.superficie3)),
                  child: Text('$pos',
                      style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: pos <= 3 ? Colors.black87 : TemaApp.texto)),
                ),
                title: Text('${c['nombre'] ?? 'Jugador'}${yo ? ' (tú)' : ''}'),
                subtitle: Text('${valorDe(c)} · ${c['victorias'] ?? 0} V'),
                trailing: ChipDato(Icons.military_tech_rounded,
                    '${c['elo'] ?? 1200}', TemaApp.acentoClaro),
              ),
            ),
          );
        }),
      const SizedBox(height: 16),
    ]);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([progreso, servicio]),
        builder: (context, _) => Scaffold(
          appBar: AppBar(
            title: const Text('Tienda y comunidad'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: ChipDato(Icons.monetization_on_rounded,
                    '🪙 ${progreso.monedas}', TemaApp.oro),
              ),
            ],
          ),
          body: ListView(padding: const EdgeInsets.all(16), children: [
            _bannerAnuncio(),
            const SizedBox(height: 22),
            _desbloqueos(),
            _seccion(context, 'Avatares', avatares),
            const Text(
              'Personaliza cada juego por separado. Un tablero comprado '
              'sirve para todos los tableros.',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 14),
            _seccion(context, 'Tablero global', tableros),
            _seccion(context, 'Tablero de Ajedrez', tableros,
                juego: 'Ajedrez'),
            _seccion(context, 'Tablero de Sudoku', tableros,
                juego: 'Sudoku'),
            _seccion(context, 'Marcos de perfil', marcos),
            _tablaPosiciones(),
          ]),
        ),
      );
}
