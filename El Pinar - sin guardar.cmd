@echo off
setlocal
cd /d "%~dp0"
if not exist "motor\Godot_v4.8-stable_win64.exe" (
  echo Falta el motor del kit de Zona Cero.
  pause
  exit /b 1
)
if not exist "capturas\pinar" mkdir "capturas\pinar"
start "" "motor\Godot_v4.8-stable_win64.exe" --path juego --audio-driver Dummy --max-fps 60 --log-file "%CD%\capturas\pinar\sin-guardar.log" --script ../pruebas/c20_pinar.gd -- --sin-guardar
