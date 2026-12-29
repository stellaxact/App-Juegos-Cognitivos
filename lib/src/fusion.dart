/// Combina el progreso de este dispositivo con el de la nube.
///
/// Los datos son mapas simples con las claves de `Progreso.exportar`.
library;

typedef Datos = Map<String, Object?>;

const _sumas = ['xp', 'monedas', 'rapidas', 'relampago'];
const _uniones = ['retos', 'compras'];

/// Contadores que solo valen para su día: (día, valor).
const _diarios = [
  ('ultimoDia', 'racha'),
  ('diaGanado', 'ganadoHoy'),
  ('diaAnuncio', 'anunciosHoy'),
];
const _tope = 1000000000;

int _entero(Object? v) => v is num && v.isFinite ? v.toInt().clamp(0, _tope) : 0;

List<String> _textos(Object? v) =>
    v is List ? v.whereType<String>().toList() : const [];

Map<String, Object?> _mapa(Object? v) => v is Map
    ? {
        for (final e in v.entries)
          if (e.key is String) e.key as String: e.value
      }
    : const {};

Map<String, T> _ordenado<T>(Map<String, T> m) =>
    {for (final k in m.keys.toList()..sort()) k: m[k] as T};

/// Deja solo claves y tipos conocidos, siempre en el mismo orden. Lo que llega
/// de la nube no es de fiar: puede venir de otra versión o estar incompleto.
Datos normalizar(Datos? d) {
  final o = d ?? const <String, Object?>{};
  final nombre = o['nombre'];
  return {
    for (final k in _sumas) k: _entero(o[k]),
    for (final k in _uniones) k: _textos(o[k]).toSet().toList()..sort(),
    for (final (dia, valor) in _diarios) ...{
      dia: _entero(o[dia]),
      valor: _entero(o[valor]),
    },
    'diaAzar': _entero(o['diaAzar']),
    'niveles': _ordenado<int>({
      for (final e in _mapa(o['niveles']).entries)
        e.key: _entero(e.value).clamp(1, 20),
    }),
    'equipado': _ordenado<String>({
      for (final e in _mapa(o['equipado']).entries)
        if (e.value is String) e.key: e.value! as String,
    }),
    'movimientos': _textos(o['movimientos']).take(50).toList(),
    'nombre': nombre is String && nombre.isNotEmpty ? nombre : null,
  };
}

/// [base] es lo último que ambos lados compartieron; null si este progreso
/// nunca se ha sincronizado (jugaba sin cuenta).
///
/// - Monedas y XP: a lo de la nube se le suma lo ganado o gastado aquí desde
///   [base]. Sin base se toma el mayor, para no duplicar.
/// - Niveles: el mayor. Retos y compras: todos.
/// - Nombre, adornos y movimientos: gana lo que haya cambiado aquí.
Datos fusionar({Datos? base, required Datos local, required Datos? nube}) {
  final l = normalizar(local);
  if (nube == null) return l;
  final n = normalizar(nube);
  final b = base == null ? null : normalizar(base);
  int en(Datos d, String k) => d[k]! as int;
  int mayor(int x, int y) => x > y ? x : y;

  final r = <String, Object?>{};
  for (final k in _sumas) {
    r[k] = b == null
        ? mayor(en(l, k), en(n, k))
        : (en(n, k) + en(l, k) - en(b, k)).clamp(0, _tope);
  }
  for (final k in _uniones) {
    r[k] = [...l[k]! as List<String>, ...n[k]! as List<String>];
  }
  for (final (dia, valor) in _diarios) {
    final dl = en(l, dia), dn = en(n, dia);
    r[dia] = mayor(dl, dn);
    r[valor] = dl == dn
        ? mayor(en(l, valor), en(n, valor))
        : en(dl > dn ? l : n, valor);
  }
  r['diaAzar'] = mayor(en(l, 'diaAzar'), en(n, 'diaAzar'));

  final nl = l['niveles']! as Map<String, int>;
  final nn = n['niveles']! as Map<String, int>;
  r['niveles'] = {
    for (final k in {...nl.keys, ...nn.keys}) k: mayor(nl[k] ?? 1, nn[k] ?? 1),
  };

  final el = l['equipado']! as Map<String, String>;
  final en_ = n['equipado']! as Map<String, String>;
  final eb = b?['equipado'] as Map<String, String>?;
  r['equipado'] = {
    for (final k in {...el.keys, ...en_.keys})
      k: _elegir(eb?[k], el[k], en_[k], hayBase: b != null),
  };
  r['nombre'] = _elegir(b?['nombre'], l['nombre'], n['nombre'],
      hayBase: b != null);
  r['movimientos'] = en(l, 'monedas') != en(b ?? n, 'monedas') && b != null
      ? l['movimientos']
      : n['movimientos'];
  return normalizar(r);
}

Object? _elegir(Object? base, Object? local, Object? nube,
    {required bool hayBase}) {
  if (local == null) return nube;
  if (nube == null) return local;
  return hayBase && local != base ? local : nube;
}
