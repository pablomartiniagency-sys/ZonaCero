@echo off
setlocal
cd /d "%~dp0"
set "motor=%~dp0motor\Godot_v4.8-stable_win64.exe"
if defined GODOT4 set "motor=%GODOT4%"
if not exist "%motor%" (
    echo Falta Godot 4.8. Consulta README.md para configurar GODOT4.
    pause
    exit /b 1
)
if /i "%~1"=="--editor" (
    start "" "%motor%" --path juego --editor
    exit /b
)
if /i "%~1"=="--comprobar" goto comprobar
if not exist "juego\.godot\uid_cache.bin" (
    echo Preparando recursos de Zona Cero...
    start "" /wait "%motor%" --headless --path juego --import
    if errorlevel 1 goto fallo
)
start "" "%motor%" --path juego
exit /b
:comprobar
start "" /wait "%motor%" --headless --path juego --import
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --headless --path juego --script ../pruebas/inicio.gd
exit /b %errorlevel%
:fallo
echo No se pudo importar el proyecto. Revisa la instalacion de Godot 4.8.
pause
exit /b 1
