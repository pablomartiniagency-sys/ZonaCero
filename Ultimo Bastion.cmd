@echo off
setlocal
cd /d "%~dp0"
if not exist "motor\Godot_v4.8-stable_win64.exe" (
  echo Falta el motor del kit de Zona Cero.
  pause
  exit /b 1
)
if not exist "capturas\bastion204" mkdir "capturas\bastion204"
start "" "motor\Godot_v4.8-stable_win64.exe" --path juego --audio-driver Dummy --max-fps 60 --log-file "%CD%\capturas\bastion204\jugador.log" --script ../pruebas/c204_bastion.gd
