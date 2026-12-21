# Genera el paquete portable de Zona Cero para Windows x64.
$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot
$motor = if ($env:GODOT4) { $env:GODOT4 } else { Join-Path $PSScriptRoot 'motor/Godot_v4.8-stable_win64_console.exe' }
$salida = Join-Path $PSScriptRoot 'exportaciones/Zona-Cero-D01-4-Windows-x64'
$exe = Join-Path $salida 'Zona Cero.exe'
if (Get-Process -Name 'Zona Cero' -ErrorAction SilentlyContinue | Where-Object Path -eq $exe) {
    throw 'Cierra la copia de Zona Cero que vas a reemplazar.'
}
New-Item -ItemType Directory -Force -Path "$salida/licencias" | Out-Null
function Invoke-GodotBuild([string]$opciones) {
    $proceso = Start-Process -FilePath $motor -WindowStyle Hidden -PassThru -Wait -ArgumentList "--headless --path juego $opciones"
    if ($proceso.ExitCode -ne 0) { throw "Fallo de Godot en $opciones" }
}
Invoke-GodotBuild '--import'
Invoke-GodotBuild '--export-release Windows'
if (-not (Test-Path -LiteralPath $exe)) { throw 'Falta el ejecutable' }
Copy-Item 'licencias/Godot-*.txt','juego/fuentes/*-LICENSE.txt' -Destination "$salida/licencias"
$prueba = Join-Path $env:TEMP ("Zona Cero " + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $prueba | Out-Null
try {
    Copy-Item -LiteralPath $exe -Destination $prueba
    $log = Join-Path $prueba 'prueba.log'
    foreach ($modo in 'minuto','guardado','paneles','arte','pinar','expedicion','clases','formacion') {
        $opciones = '--headless --audio-driver Dummy --fixed-fps 15 --log-file "' + $log + '" -- --prueba-' + $modo
        $proceso = Start-Process -FilePath "$prueba/Zona Cero.exe" -WorkingDirectory $prueba -ArgumentList $opciones -WindowStyle Hidden -PassThru
        if (-not $proceso.WaitForExit(45000)) {
            $proceso.Kill()
            throw "El ejecutable no terminó la prueba de $modo"
        }
        $texto = Get-Content -Raw -LiteralPath $log
        Write-Output $texto
        $codigo = @{minuto='B02'; guardado='B03'; paneles='B04'; arte='B05'; pinar='B06'; expedicion='C06'; clases='D01'; formacion='D01.3'}[$modo]
        $resultado = "Prueba $codigo .* 0 fallos"
        if ($proceso.ExitCode -ne 0 -or $texto -notmatch $resultado -or $texto -match 'ERROR:') {
            throw "Falló la prueba de $modo del ejecutable aislado"
        }
    }
} finally {
    Remove-Item -LiteralPath "$prueba/Zona Cero.exe","$prueba/prueba.log" -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $prueba -ErrorAction SilentlyContinue
}
$lanzador = Join-Path $salida 'Prueba El Pinar.cmd'
Set-Content -LiteralPath $lanzador -Encoding ascii -Value '@start "" "%~dp0Zona Cero.exe" -- --pinar-aislado'
$aspecto = Join-Path $salida 'Probar Centinela.cmd'
Set-Content -LiteralPath $aspecto -Encoding ascii -Value '@start "" "%~dp0Zona Cero.exe" -- --pinar-aislado --centinela'
$equipo = Join-Path $salida 'Ver equipo.cmd'
Set-Content -LiteralPath $equipo -Encoding ascii -Value '@start "" "%~dp0Zona Cero.exe" -- --pinar-aislado --equipo'
$arbol = Join-Path $salida 'Probar arbol.cmd'
Set-Content -LiteralPath $arbol -Encoding ascii -Value '@start "" "%~dp0Zona Cero.exe" -- --pinar-aislado --arbol'
$brigada = Join-Path $salida 'Ver animaciones.cmd'
Set-Content -LiteralPath $brigada -Encoding ascii -Value '@start "" "%~dp0Zona Cero.exe" --audio-driver Dummy -- --animaciones'
$campana = Join-Path $salida 'Probar reclutamiento.cmd'
Set-Content -LiteralPath $campana -Encoding ascii -Value '@start "" "%~dp0Zona Cero.exe" --audio-driver Dummy -- --reclutas'
$eras = Join-Path $salida 'Probar corredores.cmd'
Set-Content -LiteralPath $eras -Encoding ascii -Value '@start "" "%~dp0Zona Cero.exe" --audio-driver Dummy -- --corredores'
$region = Join-Path $salida 'Probar region.cmd'
Set-Content -LiteralPath $region -Encoding ascii -Value '@start "" "%~dp0Zona Cero.exe" --audio-driver Dummy -- --region'
$jefe = Join-Path $salida 'Probar jefe.cmd'
Set-Content -LiteralPath $jefe -Encoding ascii -Value '@start "" "%~dp0Zona Cero.exe" --audio-driver Dummy -- --region --lenador'
$obras = Join-Path $salida 'Visitar El Pinar.cmd'
Set-Content -LiteralPath $obras -Encoding ascii -Value '@start "" "%~dp0Zona Cero.exe" --audio-driver Dummy -- --region --obras'
$campo = Join-Path $salida 'Probar seis clases.cmd'
Set-Content -LiteralPath $campo -Encoding ascii -Value '@start "" "%~dp0Zona Cero.exe" --audio-driver Dummy -- --campo'
$batalla = Join-Path $salida 'Batalla 50 contra 300.cmd'
Set-Content -LiteralPath $batalla -Encoding ascii -Value '@start "" "%~dp0Zona Cero.exe" --audio-driver Dummy -- --formacion'
$detalle = Join-Path $salida 'Ver soldados.cmd'
Set-Content -LiteralPath $detalle -Encoding ascii -Value '@start "" "%~dp0Zona Cero.exe" --audio-driver Dummy -- --formacion --detalle'
$grupo = Join-Path $salida 'Ver escuadra.cmd'
Set-Content -LiteralPath $grupo -Encoding ascii -Value '@start "" "%~dp0Zona Cero.exe" --audio-driver Dummy -- --formacion --detalle --escuadra'
$primera = Join-Path $salida 'Probar primera linea.cmd'
Set-Content -LiteralPath $primera -Encoding ascii -Value '@start "" "%~dp0Zona Cero.exe" --audio-driver Dummy -- --primera-linea'
Compress-Archive -LiteralPath $exe,$primera,$grupo,$detalle,$batalla,$campo,$obras,$jefe,$region,$eras,$campana,$brigada,$lanzador,$aspecto,$equipo,$arbol,"$salida/licencias" -DestinationPath "$salida.zip" -Force
# Un único acceso para la prueba sin pistas, perfil persistente independiente y sin sonido.
$externa = Join-Path "$salida-Prueba" 'Jugar Aldeas.exe'
New-Item -ItemType Directory -Force -Path "$salida-Prueba" | Out-Null
Copy-Item -LiteralPath $exe -Destination $externa
Compress-Archive -LiteralPath $externa,"$salida/licencias" -DestinationPath "$salida-Prueba.zip" -Force
Get-FileHash -LiteralPath $exe,"$salida.zip","$salida-Prueba.zip"
