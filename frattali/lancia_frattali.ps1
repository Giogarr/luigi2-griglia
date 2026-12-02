# Uso: cd C:\luigi2-griglia\frattali; powershell -ExecutionPolicy Bypass -File .\lancia_frattali.ps1 [-Mat file.mat] [-Tutto]
#   -Tutto: figure della mappa intera + figure dello zoom W1 + confronto_zoom (F11), in un'unica sessione MATLAB
param([string]$Mat = "MDFMD_400x400_w2p8_l1p25.mat", [switch]$Tutto)
Set-Location $PSScriptRoot
$m = Get-Command matlab -ErrorAction SilentlyContinue
$exe = if ($m) { $m.Source } else { (Get-ChildItem "C:\Program Files\MATLAB\*\bin\matlab.exe" | Sort-Object FullName | Select-Object -Last 1).FullName }
if (-not $exe) { throw "MATLAB non trovato" }
Write-Host "MATLAB: $exe"
$cmd = if ($Tutto) { "frattali('MDFMD_400x400_w2p8_l1p25.mat'); frattali('MDFMD_400x400_w2p8_l1p25_z2_0p5_0p1_0p05.mat'); confronto_zoom" } else { "frattali('$Mat')" }
& $exe -batch $cmd 2>&1 | Tee-Object -FilePath log_frattali.txt
Write-Host "FINE - figure nelle cartelle out_* di $PSScriptRoot"
