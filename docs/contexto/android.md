# Android

## Generar el APK

```
sh tool/apk.sh
```

Queda en `build/app/outputs/flutter-apk/app-release.apk` y sirve para cualquier
móvil con Android 7 o posterior. Al instalarlo, Android pide permiso para
aceptar apps de fuera de la tienda.

El script usa `~/.gradle-numina` en vez de `~/.gradle`, para que no le afecte la
configuración global del equipo. Si se compila desde un editor y falla con
«prefer settings repositories», es por esa configuración: definir
`GRADLE_USER_HOME` con la misma carpeta.

## Publicar una versión para descargar

El APK no se guarda en git: se adjunta a una *Release* de GitHub, enlazada desde
el README. Hace falta haber iniciado sesión una vez con `gh auth login`.

1. Subir `version` en `pubspec.yaml` (también el número tras el `+`).
2. `sh tool/apk.sh` y probar el APK.
3. Publicar, cambiando el número de versión:

```
cp build/app/outputs/flutter-apk/app-release.apk build/numina-0.1.0.apk
gh release create v0.1.0 build/numina-0.1.0.apk --prerelease --title "Númina 0.1.0" --notes "Versión de pruebas"
```

Todas las versiones deben generarse en el mismo equipo mientras se use la firma
de pruebas; si no, Android no deja actualizar.

## Datos

- Identificador: `com.stellaxact.numina`. No se puede cambiar tras publicar.
- Firebase: app **Numina Android**. `lib/src/firebase_config.dart` elige sus
  datos según la plataforma; no hace falta `google-services.json`.
- Login con Google: abre el navegador y vuelve a la app. Firebase solo lo acepta
  si conoce la huella SHA-1 de la firma.
- Icono provisional: `python tool/icono_android.py`.

## Firma

El APK va firmado con la clave de pruebas del equipo donde se compila. En otro
equipo la firma cambia: hay que añadir su huella en Firebase (*Configuración del
proyecto → Tus apps → Numina Android*) y desinstalar la app antes de actualizar.

```
keytool -list -v -keystore ~/.android/debug.keystore -storepass android
```

## Antes de publicar en Google Play

- Clave de firma propia, guardada fuera del repositorio, y su huella en Firebase.
- Formato AAB (`flutter build appbundle`).
- Política de privacidad y página para pedir el borrado de la cuenta.
- Ocultar 1 vs 1 y Top mundial, o escribir el servidor.
