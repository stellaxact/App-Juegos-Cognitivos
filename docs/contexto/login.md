# Login

Opcional: sin cuenta se puede jugar a todo. Usa Firebase Authentication, así que
la app nunca guarda contraseñas.

| | Web y Android | Windows |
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

## Progreso en la nube

El juego siempre lee del dispositivo. Con la sesión iniciada, `nube.dart` copia
el progreso a Firestore, en `jugadores/{uid}`, unos segundos después de cada
cambio. Sin conexión se sigue jugando y se reintenta solo.

- `lib/src/fusion.dart`: une dispositivo y nube. Monedas y XP suman lo ganado o
  gastado desde la última vez; niveles, el mayor; retos y compras, todos.
- `lib/src/nube.dart`: cuándo sincronizar, reintentos y cambio de cuenta.
- `lib/src/nube_firestore.dart`: lectura y escritura en una transacción.
- `firestore.rules`: cada jugador solo accede a su documento.

Lo jugado sin cuenta pasa a la primera que entre en ese dispositivo. Al entrar
con otra, el progreso anterior se aparta y vuelve con su dueño.

Las reglas limitan tipos y tamaños, pero **no impiden que alguien edite sus
propias monedas**: eso requiere un servidor.

Publicar las reglas: `firebase deploy --only firestore:rules`.

### Probar las reglas

En `reglas/`, con Node 20 y Java 21 o posterior:

```
npm ci
npm test
```

Usa el emulador con jugadores inventados; no toca los datos reales. El pipeline
lo ejecuta en cada subida; el hook local, no. Al añadir un campo al progreso hay
que ponerlo también en `firestore.rules` y **publicar las reglas**.

## Eliminar la cuenta

**Tu cuenta → Eliminar cuenta.** Pide la contraseña o confirmar con Google, borra
el documento de la nube y después la cuenta. Si algo falla, la cuenta sigue y su
progreso se vuelve a guardar. El progreso del dispositivo se queda, sin cuenta.

Otro equipo con la sesión abierta puede conservarla hasta una hora y volver a
crear el documento; evitarlo requiere un servidor.

## Foto de perfil

`lib/src/avatar.dart` muestra la foto de Google (solo https). Si el jugador se
pone un avatar de la tienda, manda ese; con «Clásico» vuelve la foto.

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

- `servicio.dart` aún usa la cuenta anónima. El servidor deberá verificar el
  token de Firebase y no fiarse del identificador que envíe la app.
- Página web para pedir el borrado de la cuenta sin instalar la app: Google Play
  la exige si se publica ahí.

## Estado (2026-12-28)

- Proyecto de Firebase: **Numina**, con el identificador `testeo-77037`, que no
  se puede cambiar.
- Correo y contraseña, y Google: activados. Nombre público: Númina. El correo de
  asistencia, visible para los jugadores, se cambia en la configuración del
  proyecto.
- Firestore: base `(default)`, edición Standard, en `us-east1`; la región no se
  puede cambiar. Reglas de `firestore.rules` publicadas y guardado comprobado con
  una cuenta real. Sin copias de seguridad: exigen el plan de pago.
- Unas reglas recién publicadas pueden tardar cerca de un minuto en aplicarse.
- Si tras añadir un paquete la web avisa de `channel-error` o
  `Int64 accessor not supported`, es caché antigua:
  ejecutar `flutter clean` y volver a compilar.
