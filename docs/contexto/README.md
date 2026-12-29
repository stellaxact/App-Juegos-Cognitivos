# Contexto de Númina

Punto de entrada para personas y asistentes. Leer esto antes de cambiar nada.

| Documento | Contenido |
| --- | --- |
| [arquitectura.md](arquitectura.md) | Capas, archivos, flujos y puntos delicados |
| [modelos.md](modelos.md) | Clases, claves guardadas, economía y mensajes de red |
| [login.md](login.md) | Login, progreso en la nube, eliminar la cuenta y cómo configurar Firebase |
| [android.md](android.md) | Generar el APK, firma y requisitos para publicar |
| [pruebas-y-ci.md](pruebas-y-ci.md) | Qué se prueba, cómo y qué se valida al subir cambios |
| [auditoria-2026-12-28.md](auditoria-2026-12-28.md) | Fallos corregidos y pendientes |
| [../ESPEC.md](../ESPEC.md) | Especificación del producto |

## En breve

- App Flutter (web, Windows y Android): 14 juegos de lógica, 20 niveles cada uno, 51 retos.
- Funciona sin conexión; el progreso vive en `SharedPreferences` y, con
  sesión iniciada, se copia a Firestore ([login](login.md)).
- El motor de ajedrez está en `shared/`, separado de la interfaz.
- **El servidor no existe todavía**: los archivos `.dart` de `server/` están
  vacíos desde el primer commit. Top mundial y 1 vs 1 no pueden funcionar.
- Los anuncios son simulados: no hay SDK ni ingresos.

## Reglas al cambiar código

1. `sh tool/validar.sh` debe pasar. El hook `pre-push` lo exige.
2. Un fallo corregido lleva una prueba que lo reproduce.
3. Si cambia una regla, un precio o un texto documentado, se actualiza aquí.
4. Quien da monedas o XP es `Progreso`; las pantallas solo lo llaman.
