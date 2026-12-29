import 'dart:math';
import 'package:flutter/material.dart';
import '../widgets.dart';

typedef Acertijo = ({String pregunta, int respuesta, String pista, String porque});

/// Genera un acertijo; [tipo] de 0 a 11, de más fácil a más difícil.
Acertijo generarAcertijo(int tipo, int nivel, Random r) {
  final a = r.nextInt(5 + nivel) + 2, b = r.nextInt(4 + nivel) + 2;
  switch (tipo) {
    case 0:
      final x = r.nextInt(6 + nivel) + 2;
      return (pregunta: 'Pienso un número, lo multiplico por $a, sumo $b y obtengo ${a * x + b}. ¿Cuál es?',
          respuesta: x, pista: 'Deshaz las operaciones en orden inverso.',
          porque: '(${a * x + b} − $b) ÷ $a = $x');
    case 1:
      return (pregunta: 'Un libro y un lápiz cuestan ${2 * b + a * 10}. El libro cuesta ${a * 10} más que el lápiz. ¿Cuánto vale el lápiz?',
          respuesta: b, pista: 'Quita la diferencia: queda el precio de dos lápices.',
          porque: '(${2 * b + a * 10} − ${a * 10}) ÷ 2 = $b');
    case 2:
      final hijo = min(a + 2, 15), veces = r.nextInt(2) + 3;
      final anos = hijo * (veces - 2);
      return (pregunta: 'Una madre tiene ${hijo * veces} años y su hijo $hijo. ¿En cuántos años ella le doblará la edad?',
          respuesta: anos, pista: 'La diferencia de edades no cambia.',
          porque: 'La diferencia es ${hijo * (veces - 1)}: el hijo debe tener esa edad, dentro de $anos años.');
    case 3:
      final d = [10, 20, 25, 50][r.nextInt(4)];
      final precio = (r.nextInt(3 + nivel ~/ 3) + 2) * 100;
      return (pregunta: 'Algo cuesta $precio y tiene $d % de descuento. ¿Cuánto pagas?',
          respuesta: precio - precio * d ~/ 100, pista: 'Calcula primero el $d % de $precio.',
          porque: '$precio − ${precio * d ~/ 100} = ${precio - precio * d ~/ 100}');
    case 4:
      final gallinas = a, conejos = b;
      return (pregunta: 'En un corral hay gallinas y conejos: ${gallinas + conejos} cabezas y ${2 * gallinas + 4 * conejos} patas. ¿Cuántos conejos hay?',
          respuesta: conejos, pista: 'Imagina que todos fueran gallinas.',
          porque: 'Sobran ${2 * conejos} patas y cada conejo aporta 2: $conejos.');
    case 5:
      final k = r.nextInt(3) + 2;
      return (pregunta: '$a máquinas tardan ${b * k} horas en un trabajo. ¿Cuántas horas tardan ${a * k} máquinas?',
          respuesta: b, pista: 'Con más máquinas se tarda menos.',
          porque: '$a × ${b * k} ÷ ${a * k} = $b');
    case 6:
      final m = a + 3, resto = r.nextInt(m - 1) + 1;
      final n = m * (b + nivel) + resto;
      return (pregunta: '¿Cuál es el resto de dividir $n entre $m?',
          respuesta: resto, pista: 'Busca el múltiplo de $m más cercano por debajo.',
          porque: '$m × ${b + nivel} = ${n - resto}; sobran $resto.');
    case 7:
      final n = a + 4;
      return (pregunta: 'En una reunión de $n personas, todas se dan la mano una vez. ¿Cuántos apretones hay?',
          respuesta: n * (n - 1) ~/ 2, pista: 'Cada apretón lo comparten dos personas.',
          porque: '$n × ${n - 1} ÷ 2 = ${n * (n - 1) ~/ 2}');
    case 8:
      final inicio = r.nextInt(4 + nivel) + 2, cuantos = r.nextInt(3) + 3;
      final suma = cuantos * (2 * inicio + cuantos - 1) ~/ 2;
      return (pregunta: 'La suma de $cuantos enteros consecutivos es $suma. ¿Cuál es el menor?',
          respuesta: inicio, pista: 'El promedio es el número central de la serie.',
          porque: '$suma ÷ $cuantos = ${suma ~/ cuantos} de promedio; el primero es $inicio.');
    case 9:
      final x = r.nextInt(5 + nivel) + 3;
      final total = a + b + x;
      return (pregunta: 'Tres notas suman $total. La primera es $a y la segunda $b. ¿Cuál es la tercera?',
          respuesta: x, pista: 'Resta del total las dos notas conocidas.',
          porque: '$total − $a − $b = $x');
    case 10:
      final decenas = r.nextInt(9) + 1;
      final unidades = r.nextInt(9) + 1;
      final numero = decenas * 10 + unidades;
      final diferencia = decenas - unidades;
      return (pregunta: 'Un número de dos cifras tiene ${decenas + unidades} como suma de cifras y $diferencia como decenas menos unidades. ¿Cuál es?',
          respuesta: numero,
          pista: 'Suma y resta las dos ecuaciones para hallar cada cifra.',
          porque: 'Decenas = ${(decenas + unidades + diferencia) ~/ 2}, unidades = $unidades → $numero.');
    default:
      final vueltas = r.nextInt(3 + nivel ~/ 2) + 2;
      final total = (a + b) * vueltas;
      return (pregunta: 'Dos personas juntan $a y $b monedas cada semana. ¿Cuántas semanas tardan en juntar $total entre los dos?',
          respuesta: vueltas,
          pista: 'Suma lo que aportan los dos en una semana.',
          porque: 'Cada semana juntan ${a + b}; $total ÷ ${a + b} = $vueltas.');
  }
}

class Acertijos extends StatefulWidget {
  const Acertijos(this.nivel, {super.key, this.siguiente});
  final int nivel;
  final VoidCallback? siguiente;
  @override
  State<Acertijos> createState() => _Estado();
}

class _Estado extends State<Acertijos> {
  final azar = Random();
  int hechos = 0, errores = 0;
  bool pista = false;
  int? elegida;
  late Acertijo actual;
  late List<int> opciones;
  int? _ultimoTipo;

  @override
  void initState() {
    super.initState();
    nuevo();
  }

  void nuevo() {
    // Los niveles altos desbloquean tipos más difíciles y se evita repetir
    // el mismo tipo de acertijo de forma consecutiva.
    final tope = min(12, 3 + widget.nivel ~/ 2);
    final tipos = [for (var i = 0; i < tope; i++) i]..shuffle(azar);
    final tipo = tipos.firstWhere((t) => t != _ultimoTipo,
        orElse: () => tipos.first);
    _ultimoTipo = tipo;
    actual = generarAcertijo(tipo, widget.nivel, azar);
    final x = actual.respuesta;
    opciones = {x, x + 1, x + 2 + azar.nextInt(4), x > 1 ? x - 1 : x + 7}.toList()
      ..shuffle(azar);
    pista = false;
    elegida = null;
  }

  void seguir() {
    if (hechos >= 3) return;
    hechos++;
    if (hechos < 3) {
      setState(nuevo);
      return;
    }
    terminar(context, 'Acertijos matemáticos', widget.nivel,
        gano: errores <= 1,
        detalle: 'Aciertos: ${3 - errores} de 3',
        onSiguiente: widget.siguiente);
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        BarraNivel('Acertijos matemáticos', widget.nivel),
        const SizedBox(height: 16),
        Text('Acertijo ${min(hechos + 1, 3)} de 3'),
        const SizedBox(height: 12),
        Text(actual.pregunta,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 20),
        if (elegida == null) ...[
          Wrap(alignment: WrapAlignment.center, children: [
            for (final o in opciones)
              Boton('$o', () => setState(() {
                    elegida = o;
                    if (o != actual.respuesta) errores++;
                  })),
          ]),
          if (pista)
            Text('💡 ${actual.pista}', textAlign: TextAlign.center)
          else
            TextButton.icon(
                onPressed: () => setState(() => pista = true),
                icon: const Icon(Icons.lightbulb_rounded),
                label: const Text('Ver pista')),
        ] else ...[
          Text(elegida == actual.respuesta ? '✅ ¡Correcto!' : '❌ Era ${actual.respuesta}',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(actual.porque, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          if (hechos < 3) Boton('Continuar', seguir),
        ],
      ]);
}
