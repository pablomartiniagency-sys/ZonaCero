# Genera el paquete portable de Zona Cero para Windows x64.
$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot
$motor = if ($env:GODOT4) { $env:GODOT4 } else { Join-Path $PSScriptRoot 'motor/Godot_v4.8-stable_win64_console.exe' }
$salida = Join-Path $PSScriptRoot 'exportaciones/Zona-Cero-0.1.1-Windows-x64'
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
    $opciones = '--headless --fixed-fps 15 --log-file "' + $log + '" -- --prueba-minuto'
    $proceso = Start-Process -FilePath "$prueba/Zona Cero.exe" -WorkingDirectory $prueba -ArgumentList $opciones -WindowStyle Hidden -PassThru
    if (-not $proceso.WaitForExit(45000)) {
        $proceso.Kill()
        throw 'El ejecutable no terminó la partida de prueba'
    }
    $texto = Get-Content -Raw -LiteralPath $log
    Write-Output $texto
    if ($proceso.ExitCode -ne 0 -or $texto -notmatch 'Prueba A06 .* 0 fallos' -or $texto -match 'ERROR:') {
        throw 'Falló la prueba del ejecutable aislado'
    }
} finally {
    Remove-Item -LiteralPath "$prueba/Zona Cero.exe","$prueba/prueba.log" -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $prueba -ErrorAction SilentlyContinue
}
Compress-Archive -LiteralPath $exe,"$salida/licencias" -DestinationPath "$salida.zip" -Force
Get-FileHash -LiteralPath $exe,"$salida.zip"
