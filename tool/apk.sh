#!/bin/sh
# Genera el APK de Númina para Android. Uso: sh tool/apk.sh
#
# Usa una carpeta de Gradle propia: así no le afecta la configuración global
# del equipo (~/.gradle/init.d), que puede añadir repositorios de otros trabajos.
cd "$(dirname "$0")/.." || exit 1
export GRADLE_USER_HOME="${NUMINA_GRADLE:-$HOME/.gradle-numina}"
flutter build apk --release "$@" || exit 1
echo "APK: build/app/outputs/flutter-apk/app-release.apk"
