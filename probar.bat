@echo off
rem Ejecuta todas las comprobaciones y guarda el resultado en informe_pruebas.txt
cd /d "%~dp0"
(
  echo === flutter pub get ===
  call flutter pub get
  echo === flutter analyze ===
  call flutter analyze
  echo === flutter test ===
  call flutter test
  echo === flutter build web ===
  call flutter build web
) > informe_pruebas.txt 2>&1
echo Listo. Revisa informe_pruebas.txt
pause
