import 'dart:async';

import 'package:flutter/material.dart';
import 'package:numina_ajedrez/ajedrez_motor.dart';

import 'package:app_juego_cognitivo/theme.dart';
import 'desbloqueos.dart';
import 'piezas.dart';
import 'progreso.dart';
import 'servicio.dart';
import 'tienda.dart';
import 'widgets.dart';

const _ordenes = <(String clave, String etiqueta, IconData icono)>[
  ('niveles', 'Niveles', Icons.military_tech_rounded),
  ('xp', 'XP', Icons.bolt_rounded),
  ('retos', 'Retos', Icons.emoji_events_rounded),
  ('racha', 'Racha', Icons.local_fire_department_rounded),
  ('elo', 'ELO 1 vs 1', Icons.sports_esports_rounded),
  ('victorias', 'Victorias', Icons.emoji_events_rounded),
];

/// Comunidad: Top mundial y 1 vs 1 online de ajedrez (sin apuestas).
class Comunidad extends StatefulWidget {
  const Comunidad({super.key});

  @override
  State<Comunidad> createState() => _ComunidadEstado();
}

class _ComunidadEstado extends State<Comunidad> {
  String _orden = 'xp';
  List<Map<String, dynamic>> _lista = [];
  bool _cargando = false;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() => _cargando = true);
    final lista = await servicio.top(_orden);
    if (!mounted) return;
    setState(() {
      _lista = lista;
      _cargando = false;
    });
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([servicio, progreso]),
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('Comunidad',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 6),
            const Text('Clasificaciones mundiales y ajedrez 1 vs 1.'),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: TemaApp.degradadoHero,
                borderRadius: BorderRadius.circular(20),
                border:
                    Border.all(color: TemaApp.acentoClaro.withValues(alpha: .4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: .2),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(Icons.sports_esports_rounded,
                          color: TemaApp.acentoClaro, size: 28),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Ajedrez 1 vs 1',
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: TemaApp.texto)),
                          Text('No es una apuesta · entrada fija 2 🪙',
                              style: TextStyle(
                                  fontSize: 12.5,
                                  color: TemaApp.textoSec)),
                        ],
                      ),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  const Text(
                    'Victoria +8 🪙 (neto +6) · derrota −3 🪙 (neto −5) · '
                    'tablas devuelven la entrada · abandono −5 🪙 y bloqueo '
                    'temporal. Entrada condonada si tienes menos de 2 🪙.',
                    style: TextStyle(fontSize: 13, color: TemaApp.textoSec),
                  ),
                  const SizedBox(height: 14),
                  Boton(
                      progreso.onlineDesbloqueado
                          ? 'Entrar al 1 vs 1'
                          : 'Desbloquear 1 vs 1 · 🪙 ${Progreso.precioDesbloqueoOnline}',
                      () {
                        if (!progreso.onlineDesbloqueado) {
                          mostrarDesbloqueoOnline(context);
                          return;
                        }
                        Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                              builder: (_) => const OnlineAjedrez()),
                        );
                      },
                      icono: progreso.onlineDesbloqueado
                          ? Icons.play_arrow_rounded
                          : Icons.lock_open_rounded,
                      estilo: EstiloBoton.primario,
                      expandido: true),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(children: [
              Expanded(
                child: Text('Top mundial',
                    style: Theme.of(context).textTheme.titleLarge),
              ),
              IconButton(
                tooltip: 'Actualizar',
                onPressed: _cargar,
                icon: const Icon(Icons.refresh_rounded)),
            ]),
            const SizedBox(height: 4),
            const Text('Jugadores anónimos de todo el mundo.'),
            const SizedBox(height: 12),
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _ordenes.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final (clave, etiqueta, icono) = _ordenes[i];
                  final activo = _orden == clave;
                  return ChoiceChip(
                    avatar: Icon(icono,
                        size: 16,
                        color: activo ? TemaApp.acentoClaro : TemaApp.textoSec),
                    label: Text(etiqueta),
                    selected: activo,
                    onSelected: (_) {
                      setState(() => _orden = clave);
                      _cargar();
                    },
                    labelStyle: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color:
                            activo ? TemaApp.acentoClaro : TemaApp.textoSec),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            if (_cargando)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_lista.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(children: [
                    const Icon(Icons.public_rounded,
                        size: 42, color: TemaApp.acentoClaro),
                    const SizedBox(height: 10),
                    Text(
                      servicio.enLinea
                          ? 'Aún no hay jugadores en esta clasificación'
                          : 'Conéctate al servidor para ver el Top mundial',
                      textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    Boton('Reintentar', _cargar, compacto: true),
                  ]),
                ),
              )
            else
              ..._lista.map((c) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _fila(c),
                  )),
          ],
        ),
      );

  Widget _fila(Map<String, dynamic> c) {
    final yo = c['id'] == servicio.idCuenta;
    final pos = (c['posicion'] as int?) ?? 0;
    final valor = switch (_orden) {
      'niveles' => '${c['niveles'] ?? 0} niveles',
      'retos' => '${c['retos'] ?? 0} retos',
      'racha' => '${c['racha'] ?? 0} días',
      'elo' => 'ELO ${c['elo'] ?? 1200}',
      'victorias' => '${c['victorias'] ?? 0} victorias',
      _ => '${c['xp'] ?? 0} XP',
    };
    return Card(
      color: yo ? TemaApp.acento.withValues(alpha: .18) : null,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: pos == 1 ? TemaApp.oro : TemaApp.superficie3,
          child: Text('$pos',
              style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: pos == 1 ? Colors.black87 : TemaApp.texto)),
        ),
        title: Text('${c['nombre'] ?? 'Jugador'}${yo ? ' (tú)' : ''}'),
        subtitle: Text('Nivel ${((c['xp'] as int?) ?? 0) ~/ 100 + 1} · $valor'),
        trailing: ChipDato(Icons.military_tech_rounded,
            '${c['victorias'] ?? 0} V', TemaApp.acentoClaro),
      ),
    );
  }
}

/// Partida online 1 vs 1 validada por el servidor.
class OnlineAjedrez extends StatefulWidget {
  const OnlineAjedrez({super.key});

  @override
  State<OnlineAjedrez> createState() => _OnlineAjedrezEstado();
}

class _OnlineAjedrezEstado extends State<OnlineAjedrez> {
  StreamSubscription<Map<String, dynamic>>? _sub;
  EstadoAjedrez _estado = EstadoAjedrez.inicial();
  String? _partidaId, _color, _rival;
  int _eloRival = 1200;
  bool _buscando = false;
  String? _aviso;
  Map<String, int> _reloj = {'blancas': 600, 'negras': 600};
  final List<String> _notacion = [];
  int? _seleccion;

  @override
  void initState() {
    super.initState();
    _sub = servicio.eventos.listen(_manejar);
    if (!servicio.enLinea) {
      _aviso = 'Sin conexión al servidor. Pulsa «Conectar» para jugar.';
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    if (_partidaId != null) servicio.enviar({'tipo': 'abandonar'});
    if (_buscando) servicio.enviar({'tipo': 'cancelar'});
    super.dispose();
  }

  void _manejar(Map<String, dynamic> m) {
    if (!mounted) return;
    Map<String, dynamic>? resultado;
    setState(() {
      switch (m['tipo']) {
        case 'bienvenida':
        case 'cuenta':
          _aviso = null;
        case 'buscando':
          _buscando = true;
          _aviso = 'Buscando rival...';
        case 'cancelado':
          _buscando = false;
          _aviso = null;
        case 'partida':
          _partidaId = m['partidaId'] as String?;
          _color = m['color'] as String?;
          _estado = EstadoAjedrez.desdeFen(m['fen'] as String);
          _reloj = (m['reloj'] as Map?)?.cast<String, int>() ?? _reloj;
          _notacion
            ..clear()
            ..addAll(((m['notacion'] as List?) ?? const []).cast<String>());
          _rival = (m['rival'] as Map?)?['nombre'] as String?;
          _eloRival = ((m['rival'] as Map?)?['elo'] as int?) ?? 1200;
          _buscando = false;
          _aviso = (m['entradaCondonada'] as bool?) == true
              ? 'Entrada condonada por saldo bajo.'
              : null;
        case 'jugada':
          if (m['partidaId'] != _partidaId) break;
          _estado = EstadoAjedrez.desdeFen(m['fen'] as String);
          _seleccion = null;
          if (m['reloj'] is Map) {
            _reloj = (m['reloj'] as Map).cast<String, int>();
          }
          if (m['notacion'] is String) _notacion.add(m['notacion'] as String);
        case 'reloj':
          if (m['partidaId'] == _partidaId && m['reloj'] is Map) {
            _reloj = (m['reloj'] as Map).cast<String, int>();
          }
        case 'rivalDesconectado':
          _aviso = 'Tu rival se ha desconectado. Tienes '
              '${m['segundos'] ?? 60} s de gracia.';
        case 'rivalReconectado':
          _aviso = 'Tu rival se ha reconectado.';
        case 'resultado':
          _partidaId = null;
          _seleccion = null;
          _buscando = false;
          resultado = m;
        case 'error':
          _aviso = '${m['mensaje']}';
          _buscando = false;
      }
    });
    if (resultado != null) _mostrarResultado(resultado!);
  }

  Future<void> _mostrarResultado(Map<String, dynamic> m) async {
    final gane = m['ganador'] == _color;
    final tablas = m['ganador'] == 'tablas';
    final cambio = (m['cambioMonedas'] as int?) ?? 0;
    final signo = cambio > 0 ? '+' : '';
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (c) => AlertDialog(
        title: Text(tablas
            ? 'Tablas'
            : gane
                ? '¡Victoria!'
                : 'Derrota'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          MedallaResultado(gane || tablas),
          const SizedBox(height: 14),
          Text('Motivo: ${m['motivo']}'),
          const SizedBox(height: 6),
          Text('Monedas: $signo$cambio 🪙 · saldo ${m['saldo']} 🪙',
              style: const TextStyle(fontWeight: FontWeight.w800)),
          Text('ELO: ${m['elo']}'),
        ]),
        actions: [
          FilledButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('Volver')),
        ],
      ),
    );
  }

  bool get _miTurno =>
      _partidaId != null &&
      ((_color == 'blancas' && _estado.blancas) ||
          (_color == 'negras' && !_estado.blancas));

  void _tocar(int i) {
    if (!_miTurno) return;
    final pieza = _estado.t[i];
    final blanca = pieza != null && pieza.startsWith('w');
    final mia = _color == 'blancas' ? blanca : pieza != null && !blanca;
    if (_seleccion != null && _seleccion != i) {
      final legales = _estado.jugadasLegales().where(
          (j) => j.desde == _seleccion && j.hasta == i);
      if (legales.isNotEmpty) {
        final jugada = legales.firstWhere((j) => j.promo?.endsWith('Q') ?? false,
            orElse: () => legales.first);
        servicio.enviar({
          'tipo': 'jugada',
          'partidaId': _partidaId,
          'desde': jugada.desde,
          'hasta': jugada.hasta,
          'promo': jugada.promo,
        });
        setState(() => _seleccion = null);
        return;
      }
    }
    setState(() => _seleccion = mia ? i : null);
  }

  Future<void> _abandonar() async {
    final si = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('¿Abandonar la partida?'),
        content: const Text(
            'El abandono cuesta hasta 5 🪙 (nunca deja saldo negativo) '
            'y bloquea el emparejamiento durante 2 minutos.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('Seguir jugando')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Abandonar')),
        ],
      ),
    );
    if (si == true) {
      servicio.enviar({'tipo': 'abandonar'});
      _partidaId = null; // dispose no debe enviar un segundo abandono
      if (mounted) Navigator.pop(context);
    }
  }

  String _relojTexto(String color) {
    final s = (_reloj[color] ?? 600).clamp(0, 9999);
    return '${(s ~/ 60).toString().padLeft(2, '0')}:'
        '${(s % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([progreso, servicio]),
        builder: (context, _) {
          final miColor = _color ?? 'blancas';
          final negroAbajo = miColor == 'negras';
          final destinos = _seleccion == null
              ? const <int>{}
              : _estado
                  .jugadasLegales()
                  .where((j) => j.desde == _seleccion)
                  .map((j) => j.hasta)
                  .toSet();
          if (!progreso.onlineDesbloqueado) {
            return Scaffold(
              appBar: AppBar(title: const Text('Ajedrez 1 vs 1')),
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.lock_rounded,
                        size: 56, color: TemaApp.oro),
                    const SizedBox(height: 14),
                    const Text('Desbloquea el 1 vs 1 con monedas',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    const Text(
                        'No es una apuesta. Acceso permanente por 🪙 '
                        '${Progreso.precioDesbloqueoOnline}.',
                        textAlign: TextAlign.center),
                    const SizedBox(height: 18),
                    Boton('Desbloquear ahora',
                        () => mostrarDesbloqueoOnline(context),
                        icono: Icons.monetization_on_rounded,
                        estilo: EstiloBoton.primario),
                  ]),
                ),
              ),
            );
          }
          final (claro, oscuro) = coloresTableroPara('Ajedrez');
          return Scaffold(
            appBar: AppBar(
              title: const Text('Ajedrez 1 vs 1'),
              actions: [
                if (_partidaId != null)
                  IconButton(
                    tooltip: 'Abandonar',
                    onPressed: _abandonar,
                    icon: const Icon(Icons.exit_to_app_rounded)),
              ],
            ),
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_aviso != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: TemaApp.oro.withValues(alpha: .16),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(_aviso!,
                        style: const TextStyle(fontWeight: FontWeight.w700))),
                Row(children: [
                  Expanded(
                    child: Text(_rival == null
                        ? 'Sin rival'
                        : '$_rival · ELO $_eloRival'),
                  ),
                  ChipDato(Icons.monetization_on_rounded,
                      '🪙 ${progreso.monedas}', TemaApp.oro),
                ]),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(
                    child: _relojCaja(
                        negroAbajo ? 'negras' : 'blancas', 'Tú')),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _relojCaja(
                        negroAbajo ? 'blancas' : 'negras', 'Rival')),
                ]),
                const SizedBox(height: 12),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 8),
                        itemCount: 64,
                        itemBuilder: (_, n) {
                          final fila = negroAbajo ? 7 - n ~/ 8 : n ~/ 8;
                          final col = negroAbajo ? 7 - n % 8 : n % 8;
                          final i = fila * 8 + col;
                          final base = (fila + col) % 2 == 0 ? claro : oscuro;
                          final pieza = _estado.t[i];
                          return GestureDetector(
                            onTap: () => _tocar(i),
                            child: Container(
                              color: _seleccion == i
                                  ? TemaApp.acentoClaro.withValues(alpha: .75)
                                  : base,
                              alignment: Alignment.center,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  if (pieza != null)
                                    Pieza(pieza[1], pieza[0] == 'w'),
                                  if (destinos.contains(i))
                                    Container(
                                      width: 18,
                                      height: 18,
                                      decoration: BoxDecoration(
                                        color: TemaApp.acento
                                            .withValues(alpha: .65),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (_partidaId == null && !_buscando)
                  Boton(
                    servicio.enLinea
                        ? 'Buscar rival · entrada ${ReglasOnline.entrada} 🪙'
                        : servicio.conectando
                            ? 'Conectando…'
                            : 'Conectar con el servidor',
                    () => servicio.enLinea
                        ? servicio.enviar({'tipo': 'emparejar'})
                        : servicio.conectar(),
                    icono: Icons.search_rounded,
                    estilo: EstiloBoton.primario,
                    expandido: true,
                  ),
                if (_buscando)
                  Boton('Cancelar búsqueda',
                      () => servicio.enviar({'tipo': 'cancelar'}),
                      estilo: EstiloBoton.contorno,
                      expandido: true),
                if (_notacion.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text('Jugadas: ${_notacion.join('  ')}',
                      style: const TextStyle(fontSize: 13)),
                ],
                const SizedBox(height: 12),
                const Text(
                  'Partida sin apuestas: entrada fija, recompensa y penalización '
                  'fijas, validadas por el servidor.',
                  style: TextStyle(fontSize: 12, color: TemaApp.textoSec),
                ),
              ],
            ),
          );
        },
      );

  Widget _relojCaja(String color, String etiqueta) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: TemaApp.superficie,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: (_estado.blancas ? 'blancas' : 'negras') == color
                  ? TemaApp.acentoClaro
                  : TemaApp.borde),
        ),
        child: Row(children: [
          Icon(color == 'blancas' ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              size: 18),
          const SizedBox(width: 8),
          Text(etiqueta, style: const TextStyle(fontSize: 13)),
          const Spacer(),
          Text(_relojTexto(color),
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w800)),
        ]),
      );
}

/// Valores fijos de la economía online (espejo de `server/lib/reglas.dart`).
abstract final class ReglasOnline {
  static const int entrada = 2;
  static const int victoria = 8;
  static const int derrota = 3;
  static const int abandono = 5;
}
