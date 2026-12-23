# Genera el paquete portable de Zona Cero para Windows x64.
$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot
$motor = if ($env:GODOT4) { $env:GODOT4 } else { Join-Path $PSScriptRoot 'motor/Godot_v4.8-stable_win64_console.exe' }
$salida = Join-Path $PSScriptRoot 'exportaciones/Zona-Cero-0.7-Windows-x64'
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
    foreach ($modo in 'minuto','guardado','paneles','arte','pinar','expedicion','clases','formacion','flujo07') {
        $fps = if ($modo -eq 'flujo07') { 60 } else { 15 }
        $opciones = '--headless --audio-driver Dummy --fixed-fps ' + $fps + ' --log-file "' + $log + '" -- --prueba-' + $modo
        $proceso = Start-Process -FilePath "$prueba/Zona Cero.exe" -WorkingDirectory $prueba -ArgumentList $opciones -WindowStyle Hidden -PassThru
        if (-not $proceso.WaitForExit(120000)) {
            $proceso.Kill()
            throw "El ejecutable no terminó la prueba de $modo"
        }
        $texto = Get-Content -Raw -LiteralPath $log
        Write-Output $texto
        $codigo = @{minuto='B02'; guardado='B03'; paneles='B04'; arte='B05'; pinar='B06'; expedicion='C06'; clases='D01'; formacion='D01.3'}[$modo]
        $resultado = if ($modo -eq 'flujo07') { 'J01 .* 0 fallos' } else { "Prueba $codigo .* 0 fallos" }
        if ($proceso.ExitCode -ne 0 -or $texto -notmatch $resultado -or $texto -match 'ERROR:') {
            throw "Falló la prueba de $modo del ejecutable aislado"
        }
    }
} finally {
    Remove-Item -LiteralPath "$prueba/Zona Cero.exe","$prueba/prueba.log" -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $prueba -ErrorAction SilentlyContinue
}
# Este preset incluye la característica prueba_local_07 incluso si se abre directamente el .exe.
$lanzador = Join-Path $salida 'Probar 0.7.cmd'
Set-Content -LiteralPath $lanzador -Encoding ascii -Value '@start "" "%~dp0Zona Cero.exe" --audio-driver Dummy -- --prueba07'
$logInicio = Join-Path $salida 'inicio.log'
$proceso = Start-Process -FilePath $exe -WorkingDirectory $salida -WindowStyle Hidden -PassThru -Wait -ArgumentList '--headless --audio-driver Dummy --log-file inicio.log --quit-after 3'
$inicio = Get-Content -Raw -LiteralPath $logInicio
if ($proceso.ExitCode -ne 0 -or $inicio -notmatch 'Partida independiente' -or $inicio -match 'ERROR:') {
    throw 'La copia de prueba no inicio en la ranura de prueba.'
}
Compress-Archive -LiteralPath $exe,$lanzador,"$salida/licencias" -DestinationPath "$salida.zip" -Force
Get-FileHash -LiteralPath $exe,"$salida.zip"
