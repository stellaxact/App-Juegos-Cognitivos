import 'dart:math';

/// Valoración de cada carácter de un intento en el juego de ecuaciones.
enum ValorLetra { exacto, presente, ausente }

/// Evalúa una expresión aritmética entera con precedencia estándar.
/// Devuelve null si la sintaxis no es válida, hay división no exacta o
/// ceros a la izquierda.
int? evaluarExpresion(String s) {
  if (s.isEmpty) return null;
  final tokens =
      RegExp(r'\d+|[+\-*/]').allMatches(s).map((m) => m.group(0)!).toList();
  if (tokens.join() != s) return null;
  final esNumero = RegExp(r'^\d+$');
  if (!esNumero.hasMatch(tokens.first)) return null;
  for (var k = 0; k < tokens.length; k++) {
    final numero = esNumero.hasMatch(tokens[k]);
    if (numero) {
      if (tokens[k].length > 1 && tokens[k].startsWith('0')) return null;
    } else if (k.isEven) {
      return null; // Dos operadores seguidos o un operador al final.
    }
  }

  var pos = 0;
  int? termino() {
    if (pos >= tokens.length || !esNumero.hasMatch(tokens[pos])) return null;
    var valor = int.parse(tokens[pos]);
    pos++;
    while (pos + 1 < tokens.length &&
        (tokens[pos] == '*' || tokens[pos] == '/')) {
      final n = int.tryParse(tokens[pos + 1]);
      if (n == null) return null;
      if (tokens[pos] == '*') {
        valor *= n;
      } else {
        if (n == 0 || valor % n != 0) return null;
        valor ~/= n;
      }
      pos += 2;
    }
    return valor;
  }

  final primero = termino();
  if (primero == null) return null;
  var total = primero;
  while (pos < tokens.length) {
    final op = tokens[pos];
    if (op != '+' && op != '-') return null;
    pos++;
    final t = termino();
    if (t == null) return null;
    total = op == '+' ? total + t : total - t;
  }
  return total < 0 ? null : total;
}

/// Una ecuación válida tiene 8 caracteres, un solo '=' y ambos lados iguales.
bool ecuacionValida(String s) {
  if (s.length != 8) return false;
  final partes = s.split('=');
  if (partes.length != 2 || partes[0].isEmpty || partes[1].isEmpty) return false;
  final a = evaluarExpresion(partes[0]);
  final b = evaluarExpresion(partes[1]);
  return a != null && b != null && a == b;
}

/// Valora un intento de 8 caracteres frente a la ecuación secreta,
/// respetando la cantidad de repeticiones de cada carácter.
List<ValorLetra> valorarIntento(String intento, String secreto) {
  final res = List<ValorLetra>.filled(8, ValorLetra.ausente);
  final disponibles = <String, int>{};
  for (var i = 0; i < 8; i++) {
    if (intento[i] == secreto[i]) {
      res[i] = ValorLetra.exacto;
    } else {
      disponibles[secreto[i]] = (disponibles[secreto[i]] ?? 0) + 1;
    }
  }
  for (var i = 0; i < 8; i++) {
    if (res[i] == ValorLetra.exacto) continue;
    final c = intento[i];
    final n = disponibles[c] ?? 0;
    if (n > 0) {
      res[i] = ValorLetra.presente;
      disponibles[c] = n - 1;
    }
  }
  return res;
}

/// Banco de ecuaciones válidas de 8 caracteres, ordenadas por complejidad.
const ecuacionesFaciles = <String>[
  '9+7+6=22', '8+6+7=21', '5+8+9=22', '4+9+3=16', '6+6+8=20',
  '3+7+5=15', '1+16-8=9', '22+15=37', '13+21=34', '10+5-7=8',
  '23+16=39', '16-6-6=4', '12+4-8=8', '1+9+8=18', '20-8-3=9',
  '8-2+8=14', '4+9+9=22', '15+19=34',
];

const ecuacionesMedias = <String>[
  '3*4+6=18', '8/2+6=10', '12-3*2=6', '6*7-8=34', '18-2*5=8',
  '20-4*3=8', '11-1*3=8', '6+3*4=18', '9/3+7=10', '30-4*6=6',
  '5+16/8=7', '9*7+9=72', '14-3*3=5', '7+3*7=28', '8*8+9=73',
  '6/3+9=11', '4+5*4=24', '9*5-6=39',
];

const ecuacionesDificiles = <String>[
  '2*8*3=48', '6*2*5=60', '5*2*9=90', '8*7+8=64', '6+9*3=33',
  '4+20/4=9', '28-5*4=8', '6*9-1=53', '48/6-7=1', '72/9-7=1',
  '24/3-7=1', '9*7-62=1', '4*9+6=42', '7*8+6=62', '9*8-4=68',
  '6*9+4=58', '2*9*4=72', '3*8*4=96',
];

/// Número de intentos según el nivel (más ajustado en niveles altos).
int intentosPorNivel(int nivel) =>
    nivel >= 15 ? 4 : nivel >= 9 ? 5 : 6;

/// Escoge una ecuación determinista acorde al nivel y a la semilla.
String ecuacionDelNivel(int nivel, {int? semilla}) {
  final pool = nivel <= 3
      ? ecuacionesFaciles
      : nivel <= 8
          ? [...ecuacionesFaciles, ...ecuacionesMedias]
          : [...ecuacionesMedias, ...ecuacionesDificiles];
  final azar = Random(semilla ?? (nivel * 7919 + 31));
  return pool[azar.nextInt(pool.length)];
}

/// Posición acertada todavía no descubierta por los intentos.
/// Prioriza el signo `=` y las posiciones de la derecha para no revelar
/// siempre la primera casilla, y evita [excluir] (pistas ya dadas).
({int indice, String caracter})? pistaDisponible(
    String secreto, List<String> intentos, {Set<int>? excluir}) {
  final descubiertas = <int>{...?excluir};
  for (final intento in intentos) {
    if (intento.length != 8) continue;
    for (var i = 0; i < 8; i++) {
      if (intento[i] == secreto[i]) descubiertas.add(i);
    }
  }
  final pendientes = [
    for (var i = 7; i >= 0; i--)
      if (!descubiertas.contains(i)) i,
  ];
  if (pendientes.isEmpty) return null;
  final eq = secreto.indexOf('=');
  final elegido = pendientes.contains(eq) ? eq : pendientes.first;
  return (indice: elegido, caracter: secreto[elegido]);
}

class RetoEcuacion {
  const RetoEcuacion({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.dificultad,
    required this.ecuacion,
    required this.pista,
  });
  final String id;
  final String titulo;
  final String descripcion;
  final String dificultad;
  final String ecuacion;
  final String pista;
}

/// Retos de ecuaciones fijas con solución verificada.
final retosEcuacion = <RetoEcuacion>[
  const RetoEcuacion(
    id: 'suma-tres',
    titulo: 'Tres sumandos',
    descripcion: 'Descubre la suma de tres cifras que da 22.',
    dificultad: 'Fácil',
    ecuacion: '9+7+6=22',
    pista: 'Son tres números de una cifra.',
  ),
  const RetoEcuacion(
    id: 'producto-simple',
    titulo: 'Producto y suma',
    descripcion: 'Una multiplicación sencilla antes de sumar.',
    dificultad: 'Fácil',
    ecuacion: '3*4+6=18',
    pista: 'La multiplicación va al principio.',
  ),
  const RetoEcuacion(
    id: 'division-exacta',
    titulo: 'División exacta',
    descripcion: 'Divide antes de sumar para llegar a 10.',
    dificultad: 'Medio',
    ecuacion: '8/2+6=10',
    pista: 'El resultado tiene dos cifras.',
  ),
  const RetoEcuacion(
    id: 'precedencia',
    titulo: 'Cuidado con el orden',
    descripcion: 'La multiplicación va antes que la resta.',
    dificultad: 'Medio',
    ecuacion: '12-3*2=6',
    pista: 'El resultado tiene una sola cifra.',
  ),
  const RetoEcuacion(
    id: 'doble-cifra',
    titulo: 'Producto y suma',
    descripcion: 'Una multiplicación y una suma que dan 42.',
    dificultad: 'Difícil',
    ecuacion: '4*9+6=42',
    pista: 'Se usan una multiplicación y una suma.',
  ),
  const RetoEcuacion(
    id: 'gran-producto',
    titulo: 'Producto y resta',
    descripcion: 'Multiplica y luego resta para alcanzar 68.',
    dificultad: 'Difícil',
    ecuacion: '9*8-4=68',
    pista: 'Los operandos son de una sola cifra.',
  ),
];
