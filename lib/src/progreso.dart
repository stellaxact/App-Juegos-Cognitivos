import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'fusion.dart';
import 'retos.dart';

/// Progreso del jugador: XP, niveles por juego, monedas y retos superados.
class Progreso extends ChangeNotifier {
  static const int maxNivel = 20;
  SharedPreferences? _p;
  final _retos = <String>{};

  Future<void> cargar() async {
    _p = await SharedPreferences.getInstance();
    _retos
      ..clear()
      ..addAll(_p?.getStringList('retos_completados') ?? const <String>[]);
  }

  static const _enteros = [
    'xp',
    'monedas',
    'rapidas',
    'relampago',
    'ultimoDia',
    'racha',
    'diaGanado',
    'ganadoHoy',
    'diaAnuncio',
    'anunciosHoy',
    'diaAzar',
  ];

  Map<String, String> get _equipado => {
        for (final k in _p?.getKeys() ?? const <String>{})
          if (k.startsWith('equipado_')) k.substring(9): _p!.getString(k)!,
      };

  /// Copia de todo el progreso, para guardarla en la nube.
  Datos exportar() => normalizar({
        for (final k in _enteros) k: _p?.getInt(k),
        'retos': _retos.toList(),
        'compras': _p?.getStringList('compras'),
        'niveles': nivelesPorJuego,
        'equipado': _equipado,
        'movimientos': _p?.getStringList('movimientos'),
        'nombre': _p?.getString('nombreJugador'),
      });

  /// Sustituye todo el progreso por [datos].
  Future<void> importar(Datos datos) async {
    final p = _p;
    if (p == null) return;
    final d = normalizar(datos);
    final niveles = d['niveles']! as Map<String, int>;
    final puesto = d['equipado']! as Map<String, String>;
    final retos = d['retos']! as List<String>;
    final nombre = d['nombre'] as String?;
    // Sin esperar entre escrituras: la memoria cambia de una vez y ninguna
    // partida ve un estado a medias.
    final escrituras = [
      for (final k in nivelesPorJuego.keys)
        if (!niveles.containsKey(k)) p.remove('nivel_$k'),
      for (final k in _equipado.keys)
        if (!puesto.containsKey(k)) p.remove('equipado_$k'),
      for (final k in _enteros) p.setInt(k, d[k]! as int),
      for (final e in niveles.entries) p.setInt('nivel_${e.key}', e.value),
      for (final e in puesto.entries) p.setString('equipado_${e.key}', e.value),
      p.setStringList('retos_completados', retos),
      p.setStringList('compras', d['compras']! as List<String>),
      p.setStringList('movimientos', d['movimientos']! as List<String>),
      nombre == null
          ? p.remove('nombreJugador')
          : p.setString('nombreJugador', nombre),
    ];
    _retos
      ..clear()
      ..addAll(retos);
    notifyListeners();
    await Future.wait(escrituras);
  }

  int get xp => _p?.getInt('xp') ?? 0;

  int get monedas => _p?.getInt('monedas') ?? 0;

  String get nombreJugador => _p?.getString('nombreJugador') ?? 'Jugador';

  Future<void> ponerNombre(String nombre) async {
    final limpio = nombre.trim();
    if (limpio.isEmpty) return;
    await _p?.setString('nombreJugador', limpio.substring(0, limpio.length.clamp(0, 24)));
    notifyListeners();
  }

  String get avatar => equipado('avatar') ?? 'persona';

  /// Fija el saldo desde el servidor (cuenta anónima) sin generar un asiento local.
  Future<void> fijarMonedasSinAsiento(int saldo, [String? nota]) async {
    final nuevo = saldo.clamp(0, 1 << 30);
    _pendientes.clear();
    if (nuevo != monedas) {
      await _p?.setInt('monedas', nuevo);
      if (nota != null) {
        await _p?.setStringList('movimientos',
            [nota, ...movimientos.take(49)]);
      }
      notifyListeners();
    }
  }

  Map<String, int> get nivelesPorJuego {
    final mapa = <String, int>{};
    for (final k in _p?.getKeys() ?? const <String>[]) {
      if (k.startsWith('nivel_')) {
        mapa[k.substring(6)] = (_p?.getInt(k) ?? 1).clamp(1, maxNivel);
      }
    }
    return mapa;
  }

  /// Asientos locales de monedas aún no confirmados por el servidor.
  final List<(int, String)> _pendientes = [];

  List<(int, String)> consumirPendientes() {
    final copia = List<(int, String)>.from(_pendientes);
    _pendientes.clear();
    return copia;
  }

  /// Revisión de los cambios locales de monedas: permite reenviarlos al servidor.
  int revisionLocal = 0;
  int ultimoImporte = 0;
  String ultimoMotivo = '';

  int nivel(String juego) {
    // El catálogo pide 'Sudoku': se muestra la dificultad más avanzada.
    final claves = juego == 'Sudoku'
        ? ['Sudoku-facil', 'Sudoku-media', 'Sudoku-dificil']
        : [juego];
    return claves
        .map((k) => _p?.getInt('nivel_$k') ?? 1)
        .reduce((a, b) => a > b ? a : b)
        .clamp(1, maxNivel);
  }

  /// Porcentaje de avance dentro de los 20 niveles de un juego.
  double progresoNivel(String juego) => (nivel(juego) - 1) / (maxNivel - 1);

  /// Rango descriptivo según el nivel alcanzado en un juego.
  String rango(String juego) {
    final n = nivel(juego);
    if (n >= 17) return 'Maestro';
    if (n >= 13) return 'Experto';
    if (n >= 9) return 'Avanzado';
    if (n >= 5) return 'Intermedio';
    return 'Aprendiz';
  }

  List<String> get retosCompletados => _retos.toList();

  bool retoCompletado(String id) => _retos.contains(id);

  DateTime? inicio; // lo fija la pantalla común al empezar
  int get rapidas => _p?.getInt('rapidas') ?? 0;
  int get relampago => _p?.getInt('relampago') ?? 0;

  Future<void> _registrarTiempo() async {
    final desde = inicio;
    if (desde == null) return;
    inicio = null;
    final s = DateTime.now().difference(desde).inSeconds;
    if (s < 60) await _p?.setInt('rapidas', rapidas + 1);
    if (s < 20) await _p?.setInt('relampago', relampago + 1);
  }

  int get racha {
    final ultimo = _p?.getInt('ultimoDia') ?? 0;
    return _hoy - ultimo <= 1 ? (_p?.getInt('racha') ?? 0) : 0;
  }

  int get _hoy {
    final a = DateTime.now();
    return DateTime.utc(a.year, a.month, a.day).millisecondsSinceEpoch ~/
        86400000;
  }

  Future<void> _sumarRacha() async {
    if (_p?.getInt('ultimoDia') == _hoy) return;
    await _p?.setInt('racha', racha + 1);
    await _p?.setInt('ultimoDia', _hoy);
  }

  String? retoPendiente; // reto que se anota con la próxima victoria

  Future<void> completar(String juego, int n) async {
    ultimaXp = 0;
    ultimasMonedas = 0;
    await _sumarRacha();
    await _registrarTiempo();
    final reto = retoPendiente;
    if (reto != null) {
      retoPendiente = null;
      // Un reto abandonado no se cobra ganando en otro juego.
      if (todosLosRetos.any((r) => r.id == reto && r.juego == juego)) {
        await completarReto(reto);
        return;
      }
    }
    if (n != nivel(juego)) return;
    final actual = nivel(juego);
    final avanza = actual < maxNivel;
    if (avanza) await _p?.setInt('nivel_$juego', actual + 1);
    await _p?.setInt('xp', xp + (avanza ? 50 : 20));
    ultimaXp = avanza ? 50 : 20;
    // Repetir el nivel máximo no da monedas (evita acumularlas sin esfuerzo).
    ultimasMonedas = avanza
        ? await ganarMonedas(2 + (actual - 1) ~/ 5, 'Nivel $actual de $juego')
        : 0;
    notifyListeners();
  }

  /// Registra un reto concreto; devuelve true si era la primera vez.
  Future<bool> completarReto(String id) async {
    ultimasMonedas = 0;
    ultimaXp = 0;
    if (!_retos.add(id)) return false;
    notifyListeners();
    await _p?.setStringList('retos_completados', _retos.toList());
    await _p?.setInt('xp', xp + 60);
    ultimaXp = 60;
    final premio = todosLosRetos
        .where((r) => r.id == id)
        .map((r) => r.dificultad == 'Fácil' ? 3 : (r.dificultad == 'Medio' ? 5 : 8));
    ultimasMonedas =
        await ganarMonedas(premio.isEmpty ? 3 : premio.first, 'Reto superado');
    return true;
  }

  static const topeDiario = 50;
  static const precioAzar = 3;
  static const adPremio = 2;

  /// Los tres juegos siempre disponibles sin desbloqueo.
  static const juegosBase = {'Ajedrez', 'Sudoku', 'Torres de Hanoi'};

  /// Precio en monedas de cada juego no base (también desbloqueable con anuncio).
  static const preciosDesbloqueo = {
    'Ecuación': 20,
    '2048': 20,
    'Cálculo mental': 20,
    'Mastermind': 25,
    'Memoria numérica': 25,
    'Secuencias y patrones': 25,
    'Acertijos matemáticos': 25,
    'Kakuro': 30,
    'Nonogram': 30,
    'KenKen': 30,
    'Crucigramas matemáticos': 30,
  };

  /// Precio único para desbloquear el 1 vs 1 online (solo con monedas).
  static const precioDesbloqueoOnline = 20;

  int precioJuego(String juego) => preciosDesbloqueo[juego] ?? 0;

  bool juegoDesbloqueado(String juego) =>
      juegosBase.contains(juego) || tiene('desbloqueo_$juego');

  List<String> bloqueadosDe(Iterable<String> nombres) =>
      nombres.where((n) => !juegoDesbloqueado(n)).toList();

  /// Compra definitiva de un juego con monedas ganadas jugando.
  Future<bool> desbloquearJuego(String juego) {
    final precio = precioJuego(juego);
    if (precio == 0) return Future.value(true);
    return comprar('desbloqueo_$juego', precio, 'desbloqueo', juego,
        equiparCompra: false);
  }

  /// Desbloquea un juego tras ver un anuncio recompensado completo.
  Future<void> desbloquearJuegoPorAnuncio(String juego) async {
    if (precioJuego(juego) == 0) return;
    await _guardarCompra('desbloqueo_$juego');
  }

  /// El modo aleatorio SOLO se desbloquea viendo un anuncio.
  bool get aleatorioDesbloqueado => tiene('desbloqueo_aleatorio');

  Future<void> desbloquearAleatorioPorAnuncio() async =>
      _guardarCompra('desbloqueo_aleatorio');

  /// El 1 vs 1 SOLO se desbloquea con monedas.
  bool get onlineDesbloqueado => tiene('desbloqueo_1vs1');

  Future<bool> desbloquearOnline() => comprar(
      'desbloqueo_1vs1', precioDesbloqueoOnline, 'desbloqueo', 'Ajedrez 1 vs 1',
      equiparCompra: false);

  Future<void> _guardarCompra(String id) async {
    if (tiene(id)) return;
    await _p?.setStringList('compras', [...?_p?.getStringList('compras'), id]);
    notifyListeners();
  }

  int ultimaXp = 0, ultimasMonedas = 0;

  int get anunciosHoy =>
      _p?.getInt('diaAnuncio') == _hoy ? (_p?.getInt('anunciosHoy') ?? 0) : 0;

  /// Sin límite diario de anuncios.
  bool get puedeVerAnuncio => true;

  /// Los anuncios no cuentan para el tope diario de las partidas.
  Future<int> reclamarAnuncio([String motivo = 'Anuncio recompensado']) async {
    await _p?.setInt('anunciosHoy', anunciosHoy + 1);
    await _p?.setInt('diaAnuncio', _hoy);
    await _asentar(adPremio, motivo, sincronizar: false);
    return adPremio;
  }

  int get ganadoHoy =>
      _p?.getInt('diaGanado') == _hoy ? (_p?.getInt('ganadoHoy') ?? 0) : 0;

  /// Historial reciente, lo más nuevo primero.
  List<String> get movimientos => _p?.getStringList('movimientos') ?? const [];

  bool get azarGratis => _p?.getInt('diaAzar') != _hoy;

  /// Suma hasta el tope diario y devuelve lo que se sumó de verdad.
  Future<int> ganarMonedas(int n,
      [String motivo = 'Partida', bool sincronizar = true]) async {
    final hoy = ganadoHoy;
    final suma = n.clamp(0, (topeDiario - hoy).clamp(0, topeDiario));
    if (suma == 0) return 0;
    await _p?.setInt('diaGanado', _hoy);
    await _p?.setInt('ganadoHoy', hoy + suma);
    await _asentar(suma, motivo, sincronizar: sincronizar);
    return suma;
  }

  /// Descuenta solo si alcanza el saldo.
  Future<bool> gastarMonedas(int n, String motivo,
      {bool sincronizar = true}) async {
    if (n <= 0 || monedas < n) return false;
    await _asentar(-n, motivo, sincronizar: sincronizar);
    return true;
  }

  /// Cobra un juego al azar; el primero de cada día es gratis.
  Future<bool> pagarAzar() async {
    if (!azarGratis) return gastarMonedas(precioAzar, 'Juego al azar');
    await _p?.setInt('diaAzar', _hoy);
    notifyListeners();
    return true;
  }

  bool tiene(String id) =>
      (_p?.getStringList('compras') ?? const []).contains(id);
  String? equipado(String tipo) => _p?.getString('equipado_$tipo');

  Future<void> equipar(String tipo, String id) async {
    await _p?.setString('equipado_$tipo', id);
    notifyListeners();
  }

  final _comprando = <String>{}; // compras en curso: evita cobrar dos veces

  /// Cobra una sola vez y deja puesto lo comprado.
  Future<bool> comprar(String id, int precio, String tipo, String nombre,
      {bool equiparCompra = true}) async {
    if (tiene(id) || !_comprando.add(id)) return false;
    try {
      if (!await gastarMonedas(precio, 'Tienda: $nombre')) return false;
      await _guardarCompra(id);
    } finally {
      _comprando.remove(id);
    }
    if (equiparCompra) {
      await equipar(tipo, id);
    }
    return true;
  }

  Future<void> _asentar(int importe, String motivo,
      {bool sincronizar = true}) async {
    final saldo = monedas + importe;
    await _p?.setInt('monedas', saldo);
    final signo = importe > 0 ? '+' : '';
    await _p?.setStringList('movimientos',
        ['$signo$importe · $motivo · saldo $saldo', ...movimientos.take(49)]);
    if (sincronizar) _pendientes.add((importe, motivo));
    revisionLocal++;
    ultimoImporte = importe;
    ultimoMotivo = motivo;
    notifyListeners();
  }
}

final progreso = Progreso();
