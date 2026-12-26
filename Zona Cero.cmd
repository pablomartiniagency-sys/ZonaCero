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
if /i "%~1"=="--comprobar-dibujo" goto comprobar
if /i "%~1"=="--comprobar" goto comprobar
if not exist "juego\.godot\uid_cache.bin" (
    echo Preparando recursos de Zona Cero...
    start "" /wait "%motor%" --headless --path juego --import
    if errorlevel 1 goto fallo
)
if /i "%~1"=="--prueba07" (
    start "" "%motor%" --path juego --audio-driver Dummy -- --prueba07
    exit /b 0
)
if /i "%~1"=="--oro1000" (
    start "" "%motor%" --path juego --audio-driver Dummy -- --oro1000
    exit /b 0
)
if /i "%~1"=="--primera-linea" (
    start "" "%motor%" --path juego --audio-driver Dummy -- --primera-linea
    exit /b 0
)
if /i "%~1"=="--formacion" (
    start "" "%motor%" --path juego --audio-driver Dummy -- --formacion
    exit /b 0
)
if /i "%~1"=="--campo" (
    start "" "%motor%" --path juego --audio-driver Dummy -- --campo
    exit /b
)
if /i "%~1"=="--taller" (
    start "" "%motor%" --path juego --audio-driver Dummy -- --taller
    exit /b 0
)
if /i "%~1"=="--campamento" (
    start "" "%motor%" --path juego --audio-driver Dummy -- --campamento
    exit /b 0
)
if /i "%~1"=="--mapa05" (
    start "" "%motor%" --path juego --audio-driver Dummy -- --mapa05
    exit /b 0
)
if /i "%~1"=="--mando" (
    start "" "%motor%" --path juego --audio-driver Dummy -- --mando
    exit /b 0
)
if /i "%~1"=="--jugar" (
    start "" "%motor%" --path juego -- --jugar
) else (
    start "" "%motor%" --path juego
)
exit /b
:comprobar
start "" /wait "%motor%" --headless --path juego --import
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --headless --path juego --script ../pruebas/inicio.gd
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --headless --path juego --script ../pruebas/determinismo.gd
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --headless --path juego --script ../pruebas/barricada.gd
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --headless --path juego --script ../pruebas/inversion.gd
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --headless --path juego --script ../pruebas/minuto.gd
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --headless --path juego --script ../pruebas/duelo.gd
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --headless --path juego --script ../pruebas/anatomia.gd
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --headless --path juego --script ../pruebas/d02_equipo.gd
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --headless --path juego --script ../pruebas/d03_progresion.gd
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --headless --path juego --script ../pruebas/d04_auto.gd
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --headless --path juego --script ../pruebas/d05_ausente.gd
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --headless --path juego --script ../pruebas/d06_mando.gd
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --headless --path juego --script ../pruebas/r01_r02_revision.gd
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --headless --path juego --script ../pruebas/f02_audio_ajustes.gd
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --headless --path juego --script ../pruebas/f04_blindaje.gd
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --headless --path juego --script ../pruebas/f03_rendimiento.gd
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --headless --path juego --script ../pruebas/campana_d.gd
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --headless --path juego --script ../pruebas/campamento_estrellas.gd
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --headless --path juego --script ../pruebas/campana_v05.gd
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --headless --path juego --fixed-fps 60 --script ../pruebas/flujo07.gd
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --headless --path juego --script ../pruebas/economia_v07.gd
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --headless --path juego --script ../pruebas/economia_v07.gd -- --fortificar
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --headless --path juego --script ../pruebas/economia_v07.gd -- --especializar
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --headless --path juego --script ../pruebas/pasillos.gd
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --headless --path juego --script ../pruebas/habilidades_v07.gd
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --headless --path juego --script ../pruebas/validar_sprites.gd
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --headless --path juego --script ../pruebas/guardado.gd
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --headless --path juego --fixed-fps 30 -- --prueba-guardado
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --headless --path juego --fixed-fps 30 -- --prueba-paneles
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --headless --path juego --script ../pruebas/combate.gd -- --primera-linea
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --headless --path juego --fixed-fps 30 -- --prueba-arte
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --headless --path juego --fixed-fps 30 -- --prueba-pinar
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --headless --path juego --fixed-fps 30 -- --prueba-expedicion
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --headless --path juego --fixed-fps 30 -- --prueba-clases
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --headless --path juego --fixed-fps 30 -- --prueba-formacion
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --headless --path juego --fixed-fps 30 -- --prueba-mando
if errorlevel 1 exit /b 1
if /i not "%~1"=="--comprobar-dibujo" exit /b 0
for %%F in (30 60 120) do (
    start "" /wait "%motor%" --audio-driver Dummy --path juego --resolution 1280x720 --disable-vsync --fixed-fps %%F --script ../pruebas/ensayo.gd -- --fps=%%F
    if errorlevel 1 exit /b 1
)
start "" /wait "%motor%" --audio-driver Dummy --path juego --resolution 1280x720 --disable-vsync --fixed-fps 60 --script ../pruebas/reclutar.gd
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --audio-driver Dummy --path juego --resolution 1280x720 --disable-vsync --fixed-fps 30 --script ../pruebas/compras.gd
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --audio-driver Dummy --path juego --resolution 800x450 --disable-vsync --fixed-fps 30 -- --prueba-minuto
if errorlevel 1 exit /b 1
start "" /wait "%motor%" --audio-driver Dummy --path juego --resolution 1280x720 --disable-vsync --fixed-fps 30 -- --prueba-minuto --breve
exit /b %errorlevel%
:fallo
echo No se pudo importar el proyecto. Revisa la instalacion de Godot 4.8.
pause
exit /b 1
