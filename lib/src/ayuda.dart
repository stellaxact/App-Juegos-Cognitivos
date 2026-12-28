import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _reglas = {
  '2048': 'Desliza el tablero. Las fichas iguales se unen; llega a la meta.',
  'Torres de Hanoi': 'Pasa todos los discos a la torre derecha, de uno en uno y nunca uno grande sobre uno pequeño.',
  'Cálculo mental': 'Elige el resultado correcto sin pasar el máximo de errores.',
  'Mastermind': 'Adivina el código. Las marcas indican cifras en su sitio o en otro sitio.',
  'Memoria numérica': 'Memoriza el número y escríbelo cuando desaparezca.',
  'Secuencias y patrones': 'Descubre la regla y elige lo que va en la casilla «?». En niveles altos, decide si la serie converge.',
  'Acertijos matemáticos': 'Lee el acertijo y elige la respuesta.',
  'KenKen': 'Usa los números sin repetirlos en filas ni columnas; cada bloque debe dar su resultado con la operación indicada.',
  'Kakuro': 'Llena las casillas con dígitos del 1 al 9. Cada grupo debe sumar lo indicado (↓ columna, → fila) sin repetir dígitos.',
  'Nonogram': 'Pinta casillas según los números de cada fila y columna: indican bloques seguidos. Toca dos veces para marcar ×.',
  'Crucigramas matemáticos': 'Rellena los huecos para que cada fila y columna dé el resultado indicado.',
  'Sudoku': 'Completa cada fila, columna y bloque de 3×3 con los números del 1 al 9 sin repetir.',
  'Ajedrez': 'Toca una pieza y luego la casilla de destino. Gana quien da jaque mate.',
  'Ecuación': 'Adivina la igualdad. Los colores indican si cada símbolo está en su sitio, en otro o no aparece.',
};

/// Botón «cómo se juega»; se abre solo la primera vez de cada juego.
class Ayuda extends StatefulWidget {
  const Ayuda(this.juego, {super.key});
  final String juego;
  @override
  State<Ayuda> createState() => _AyudaE();
}

class _AyudaE extends State<Ayuda> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final p = await SharedPreferences.getInstance();
      final clave = 'ayuda_${widget.juego}';
      if (!mounted || (p.getBool(clave) ?? false)) return;
      await p.setBool(clave, true);
      if (mounted) _abrir();
    });
  }

  void _abrir() => showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          icon: const Icon(Icons.school_rounded, size: 36),
          title: Text('Cómo jugar: ${widget.juego}'),
          content: Text(_reglas[widget.juego] ?? ''),
          actions: [
            FilledButton(
                onPressed: () => Navigator.pop(c),
                child: const Text('¡Entendido!'))
          ],
        ),
      );

  @override
  Widget build(BuildContext context) => IconButton(
      tooltip: '¿Cómo se juega?',
      icon: const Icon(Icons.help_rounded),
      onPressed: _abrir);
}
