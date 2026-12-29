import 'package:flutter/material.dart';
import 'package:app_juego_cognitivo/theme.dart';
import 'avatar.dart';
import 'cuenta.dart';
import 'nube.dart';

/// Iniciar sesión, crear cuenta o ver la sesión actual.
class PantallaCuenta extends StatefulWidget {
  const PantallaCuenta({super.key});
  @override
  State<PantallaCuenta> createState() => _PantallaCuentaEstado();
}

class _PantallaCuentaEstado extends State<PantallaCuenta> {
  final _form = GlobalKey<FormState>();
  final _correo = TextEditingController();
  final _clave = TextEditingController();
  bool _creando = false;
  bool _oculta = true;
  String? _aviso;
  bool _esError = false;

  /// Hay un acceso en marcha pedido desde esta pantalla.
  bool _entrando = false;

  @override
  void initState() {
    super.initState();
    cuenta.addListener(_alCambiarCuenta);
  }

  @override
  void dispose() {
    cuenta.removeListener(_alCambiarCuenta);
    _correo.dispose();
    _clave.dispose();
    super.dispose();
  }

  static String? _validarCorreo(String? v) =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch((v ?? '').trim())
          ? null
          : 'Escribe un correo válido';

  String? _validarClave(String? v) {
    if ((v ?? '').isEmpty) return 'Escribe tu contraseña';
    if (_creando && v!.length < 8) return 'Usa al menos 8 caracteres';
    return null;
  }

  /// Tras entrar, saluda y vuelve a la pantalla anterior.
  void _alCambiarCuenta() {
    final u = cuenta.usuario;
    if (!_entrando || u == null) return;
    _entrando = false;
    final saludo = u.nombre == null ? '¡Hola!' : '¡Hola, ${u.nombre}!';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(_creando
            ? '$saludo Revisa tu correo para verificar la cuenta.'
            : saludo)));
    final navegador = Navigator.of(context);
    if (navegador.canPop()) navegador.pop();
  }

  Future<void> _entrar(Future<void> Function() accion) async {
    if (cuenta.ocupada) return;
    _entrando = true;
    await _probar(accion);
  }

  Future<void> _probar(Future<void> Function() accion, [String? exito]) async {
    setState(() => _aviso = null);
    try {
      await accion();
      if (!mounted) return;
      _clave.clear();
      setState(() {
        _aviso = exito;
        _esError = false;
      });
    } on ErrorCuenta catch (e) {
      _entrando = false;
      if (!mounted) return;
      setState(() {
        _aviso = e.mensaje;
        _esError = true;
      });
    }
  }

  void _enviar() {
    if (!_form.currentState!.validate()) return;
    if (_creando) {
      _entrar(() => cuenta.crearConCorreo(_correo.text, _clave.text));
    } else {
      _entrar(() => cuenta.entrarConCorreo(_correo.text, _clave.text));
    }
  }

  void _recuperar() {
    final error = _validarCorreo(_correo.text);
    if (error != null) {
      setState(() {
        _aviso = 'Escribe arriba tu correo para recuperar la contraseña.';
        _esError = true;
      });
      return;
    }
    _probar(() => cuenta.recuperarClave(_correo.text),
        'Si ese correo tiene cuenta, recibirás un enlace para cambiarla.');
  }

  Future<void> _eliminar(Usuario u) async {
    final clave = await showDialog<String>(
        context: context, builder: (_) => _DialogoEliminar(conClave: u.conClave));
    if (clave == null || !mounted) return;
    await _probar(() => cuenta.eliminar(u.conClave ? clave : null),
        'Cuenta eliminada. Tu progreso sigue en este dispositivo.');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Tu cuenta')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: ListenableBuilder(
              listenable: cuenta,
              builder: (context, _) => ListView(
                padding: const EdgeInsets.all(20),
                shrinkWrap: true,
                children: [
                  if (cuenta.ocupada) const LinearProgressIndicator(),
                  if (_aviso != null) _cajaAviso(),
                  if (cuenta.usuario case final u?)
                    ..._sesion(u)
                  else
                    ..._acceso(),
                ],
              ),
            ),
          ),
        ),
      );

  Widget _cajaAviso() => Semantics(
        liveRegion: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            _aviso!,
            style: TextStyle(
                color: _esError
                    ? Theme.of(context).colorScheme.error
                    : TemaApp.acentoClaro),
          ),
        ),
      );

  List<Widget> _sesion(Usuario u) => [
        ListTile(
          leading: const AvatarJugador(soloFoto: true),
          title: Text(u.nombre ?? u.correo ?? 'Sesión iniciada'),
          subtitle: Text([
            if (u.nombre != null && u.correo != null) u.correo!,
            if (!u.correoVerificado) 'Correo sin verificar',
          ].join('\n')),
        ),
        const SizedBox(height: 12),
        ListenableBuilder(
          listenable: nube,
          builder: (_, __) => Text(switch (nube.estado) {
            EstadoNube.guardada => 'Tu progreso está guardado en la nube.',
            EstadoNube.guardando => 'Guardando tu progreso en la nube…',
            EstadoNube.pendiente =>
              'No se pudo guardar en la nube. Tu progreso sigue en este '
                  'dispositivo y se reintentará solo.',
            EstadoNube.inactiva => 'Tu progreso se guarda en este dispositivo.',
          }),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: cuenta.ocupada ? null : () => _probar(cuenta.salir),
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Cerrar sesión'),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: cuenta.ocupada ? null : () => _eliminar(u),
          style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error),
          child: const Text('Eliminar cuenta'),
        ),
      ];

  List<Widget> _acceso() => [
        Text(_creando ? 'Crea tu cuenta' : 'Inicia sesión',
            style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 4),
        const Text('Es opcional: puedes seguir jugando sin cuenta.'),
        const SizedBox(height: 20),
        if (cuenta.admiteGoogle) ...[
          FilledButton.icon(
            onPressed:
                cuenta.ocupada ? null : () => _entrar(cuenta.entrarConGoogle),
            style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF1F1F1F),
                minimumSize: const Size.fromHeight(48)),
            icon: const Text('G',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF4285F4))),
            label: const Text('Continuar con Google'),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text('o con tu correo', textAlign: TextAlign.center),
          ),
        ],
        Form(
          key: _form,
          child: AutofillGroup(
            child: Column(children: [
              TextFormField(
                controller: _correo,
                decoration: const InputDecoration(labelText: 'Correo'),
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                autofillHints: const [AutofillHints.email],
                validator: _validarCorreo,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _clave,
                obscureText: _oculta,
                decoration: InputDecoration(
                  labelText: 'Contraseña',
                  suffixIcon: IconButton(
                    tooltip: _oculta ? 'Mostrar' : 'Ocultar',
                    onPressed: () => setState(() => _oculta = !_oculta),
                    icon: Icon(_oculta
                        ? Icons.visibility_rounded
                        : Icons.visibility_off_rounded),
                  ),
                ),
                autofillHints: [
                  _creando ? AutofillHints.newPassword : AutofillHints.password
                ],
                validator: _validarClave,
                onFieldSubmitted: (_) => _enviar(),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: cuenta.ocupada ? null : _enviar,
          style:
              FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          child: Text(_creando ? 'Crear cuenta' : 'Entrar'),
        ),
        TextButton(
          onPressed: () => setState(() {
            _creando = !_creando;
            _aviso = null;
          }),
          child: Text(_creando ? 'Ya tengo cuenta' : 'Crear una cuenta nueva'),
        ),
        if (!_creando)
          TextButton(
            onPressed: cuenta.ocupada ? null : _recuperar,
            child: const Text('Olvidé mi contraseña'),
          ),
      ];
}

/// Devuelve la contraseña (vacía si se entra con Google) o null si se cancela.
class _DialogoEliminar extends StatefulWidget {
  const _DialogoEliminar({required this.conClave});
  final bool conClave;
  @override
  State<_DialogoEliminar> createState() => _DialogoEliminarEstado();
}

class _DialogoEliminarEstado extends State<_DialogoEliminar> {
  final _clave = TextEditingController();

  @override
  void dispose() {
    _clave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        scrollable: true,
        title: const Text('¿Eliminar tu cuenta?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Se borrarán para siempre tu cuenta y el progreso '
                'guardado en la nube. No se puede deshacer.\n\n'
                'El progreso de este dispositivo se queda aquí.'),
            const SizedBox(height: 16),
            if (widget.conClave)
              TextField(
                controller: _clave,
                obscureText: true,
                autofillHints: const [AutofillHints.password],
                decoration: const InputDecoration(
                    labelText: 'Escribe tu contraseña para confirmar'),
                onChanged: (_) => setState(() {}),
              )
            else
              const Text('Google te pedirá confirmar que eres tú.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: widget.conClave && _clave.text.isEmpty
                ? null
                : () => Navigator.pop(context, _clave.text),
            style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Theme.of(context).colorScheme.onError),
            child: const Text('Eliminar'),
          ),
        ],
      );
}
