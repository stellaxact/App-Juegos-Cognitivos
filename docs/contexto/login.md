# Login

Opcional: sin cuenta se puede jugar a todo. Usa Firebase Authentication, así que
la app nunca guarda contraseñas.

| | Web | Windows |
| --- | --- | --- |
| Google | Sí | No: Firebase no lo ofrece ahí |
| Correo y contraseña | Sí | Sí, aunque Google solo da soporte a Windows para desarrollo |

## Código

- `lib/src/cuenta.dart`: `cuenta` (global, `ChangeNotifier`) y la interfaz
  `ProveedorCuenta`. No conoce Firebase.
- `lib/src/cuenta_firebase.dart`: proveedor real y mensajes de error.
- `lib/src/firebase_config.dart`: datos del proyecto. **Vacíos = sin login**: el
  botón no aparece en el perfil.
- `lib/src/pantalla_cuenta.dart`: entrar, crear cuenta, recuperar contraseña y
  cerrar sesión.

Firebase se inicia después de abrir la app, de modo que un fallo suyo o la falta
de internet no impiden jugar.

## Configurar Firebase

1. Crear un proyecto en <https://console.firebase.google.com>.
2. **Authentication → Comenzar → Sign-in method**: activar **Google** y
   **Correo electrónico/contraseña**.
3. **Configuración del proyecto → Tus apps → Web (`</>`)**: registrar la app.
4. Copiar `apiKey`, `authDomain`, `projectId`, `appId` y `messagingSenderId` en
   `lib/src/firebase_config.dart`. Son datos públicos. Una clave de *cuenta de
   servicio* sí es secreta y no debe entrar nunca en el repositorio.
5. **Authentication → Settings → Authorized domains**: comprobar que está
   `localhost` y añadir el dominio donde se publique la web.
6. En **Settings**, dejar activa la protección contra enumeración de correos.
7. Probar con `flutter run -d chrome`.

## Pendiente

- El progreso sigue solo en el dispositivo: iniciar sesión **no** lo sincroniza.
- `servicio.dart` aún usa la cuenta anónima. El servidor deberá verificar el
  token de Firebase y no fiarse del identificador que envíe la app.
- Borrar la cuenta desde la app, necesario antes de publicarla.

## Estado (2026-12-28)

- Proyecto de Firebase: **Numina**, con el identificador `testeo-77037`, que no
  se puede cambiar.
- Correo y contraseña, y Google: activados. Nombre público: Númina. El correo de
  asistencia, visible para los jugadores, se cambia en la configuración del
  proyecto.
- Si tras añadir un paquete la web avisa de `channel-error`, es caché antigua:
  ejecutar `flutter clean` y volver a compilar.
