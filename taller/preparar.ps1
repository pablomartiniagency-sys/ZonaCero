$ErrorActionPreference = 'Stop'
Push-Location -LiteralPath $PSScriptRoot
try {
    New-Item -ItemType Directory -Force -Path recursos | Out-Null
    Copy-Item ../juego/fuentes/*.ttf,../juego/arte/aldeas.png,../juego/inicio/atardecer.gdshader -Destination recursos
    $motor = Join-Path $PSScriptRoot '../motor/Godot_v4.8-stable_win64_console.exe'
    if ($env:GODOT4) { $motor = $env:GODOT4 }
    & $motor --headless --path . --import
    if ($LASTEXITCODE) {throw 'No se pudieron importar los recursos'}
    $salida = Join-Path (Split-Path $PSScriptRoot) 'exportaciones/Taller-B06.6'
    New-Item -ItemType Directory -Force -Path "$salida/Sprites","$salida/licencias","$salida/Atlas" | Out-Null
    Copy-Item ../juego/fuentes/*-LICENSE.txt,../licencias/Godot-*.txt -Destination "$salida/licencias"
    Copy-Item atlas/*.png -Destination "$salida/Atlas"
    Copy-Item README.md,prompts.md -Destination $salida
    & $motor --headless --path . --script recortar.gd -- "$salida/Sprites"
    if ($LASTEXITCODE) {throw 'Fallo al separar los sprites'}
    & $motor --headless --path . --export-release Windows
    if ($LASTEXITCODE) {throw 'Fallo al exportar el taller'}
    $log=Join-Path $env:TEMP ('taller-'+[guid]::NewGuid().ToString('N')+'.log')
    $p=Start-Process -FilePath "$salida/Taller.exe" -WindowStyle Hidden -ArgumentList ('--audio-driver Dummy --position 32000,32000 --resolution 1280x720 --disable-vsync --quit-after 800 --log-file "'+$log+'" -- --combinaciones --capturas "'+$salida+'"') -Wait -PassThru
    Get-Content $log
    if($p.ExitCode -or (Select-String -Quiet -Path $log -Pattern 'ERROR:') -or !(Select-String -Quiet -Path $log -Pattern '15 vistas')) {throw 'Fallo al probar el taller'}
    if ((Get-ChildItem "$salida/Combinaciones" -Recurse -Filter *.png).Count -ne 96) {throw 'Faltan montajes'}
    if ((Get-ChildItem "$salida/Sprites" -Recurse -Filter *.png).Count -ne 33) {throw 'Faltan sprites'}
    Compress-Archive -Path "$salida/*" -DestinationPath "$salida.zip" -Force
} finally {
    Pop-Location
}
