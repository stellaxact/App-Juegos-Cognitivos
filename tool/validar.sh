#!/bin/sh
# Valida el proyecto: análisis estático y pruebas, en paralelo.
# Lo usa el hook .githooks/pre-push. Uso: sh tool/validar.sh
cd "$(dirname "$0")/.." || exit 1
tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT

flutter pub get >"$tmp/deps" 2>&1 || { cat "$tmp/deps"; exit 1; }

flutter analyze --no-pub --no-fatal-infos >"$tmp/analisis" 2>&1 &
p_analisis=$!
flutter test --no-pub -r failures-only >"$tmp/pruebas" 2>&1 &
p_pruebas=$!

fallo=0
wait $p_analisis || { fallo=1; echo "FALLA el análisis"; cat "$tmp/analisis"; }
wait $p_pruebas || { fallo=1; echo "FALLAN las pruebas"; cat "$tmp/pruebas"; }

if [ -s server/test/servidor_test.dart ]; then
  (cd server && dart pub get && dart analyze && dart test) >"$tmp/servidor" 2>&1 ||
    { fallo=1; echo "FALLA el servidor"; cat "$tmp/servidor"; }
else
  echo "AVISO: el servidor está vacío; no hay nada que probar en server/."
fi

[ $fallo -eq 0 ] && echo "Validación correcta: análisis y pruebas pasan."
exit $fallo
