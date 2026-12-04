# Diagnostica notturna (Luigi4): 3 metodi di stima dell'armonica x 2 griglie (a e a+1e-9), 80x80, omega 2.8, ll 1.25.
# Uso: cd C:\luigi2-griglia; powershell -ExecutionPolicy Bypass -File .\lancia_notte.ps1
# Idempotente: se i run sono gia' stati lanciati (notte_runs.json) li riprende e scarica soltanto. -Nuovo per rilanciare da capo.
param([switch]$Nuovo, [int]$N = 80, [int]$K = 64)
$ErrorActionPreference = "Continue"
Set-Location $PSScriptRoot
Start-Transcript -Path (Join-Path $PSScriptRoot "trascrizione_notte.txt") -Append | Out-Null
$WF = "luigi4.yml"
function Ultimo { gh run list -w $WF -L 1 --json databaseId -q ".[0].databaseId" }
function Lancia($n, $k, $m, $d) {
  $prima = Ultimo
  gh workflow run $WF -f NI=$n -f NJ=$n -f K=$k -f OMEGA=2.8 -f LL=1.25 -f C=0.1 -f METODO=$m -f DELTA=$d
  do { Start-Sleep 5; $id = Ultimo } while ($id -eq $prima)
  Write-Host "metodo $m, delta $d, ${n}x$n -> run $id  https://github.com/Giogarr/luigi2-griglia/actions/runs/$id"; return $id
}
function Aspetta($ids) {
  do {
    $aperti = @($ids | Where-Object { (gh run view $_ --json status -q ".status") -ne "completed" })
    if ($aperti.Count) { Write-Host "$(Get-Date -Format HH:mm:ss) in corso: $($aperti -join ', ')"; Start-Sleep 120 }
  } while ($aperti.Count)
}
function Ok($id) { (gh run view $id --json conclusion -q ".conclusion") -eq "success" }

if ($Nuovo -or -not (Test-Path notte_runs.json)) {
  git rm -r --cached -q --ignore-unmatch M_*.mat M_*.csv MDFMD_* L4_* log*.txt esito*.json | Out-Null
  git add -A; git commit -m "Luigi4 diagnostica" | Out-Null; git push
  # 0. prova rapida 4x4 con il metodo piu' nuovo (2): se fallisce non si lancia altro
  $p = Lancia 4 1 2 0; Aspetta @($p)
  if (-not (Ok $p)) { Write-Host "PROVA 4x4 FALLITA (run $p): non lancio la notte"; Stop-Transcript | Out-Null; exit 1 }
  Write-Host "prova 4x4 OK"
  $runs = [ordered]@{}
  foreach ($m in 0, 1, 2) { foreach ($d in "0", "1e-9") { $runs["$m|$d"] = Lancia $N $K $m $d } }
  @{ N = $N; runs = $runs } | ConvertTo-Json | Out-File -Encoding utf8 notte_runs.json
} else {
  $j = Get-Content notte_runs.json -Raw | ConvertFrom-Json; $N = $j.N
  $runs = [ordered]@{}; $j.runs.PSObject.Properties | ForEach-Object { $runs[$_.Name] = $_.Value }
  Write-Host "riprendo i run: $($runs.Values -join ', ')"
}
Aspetta $runs.Values
$rifare = @($runs.Values | Where-Object { -not (Ok $_) })
if ($rifare.Count) { foreach ($id in $rifare) { gh run rerun $id --failed }; Start-Sleep 20; Aspetta $rifare }
foreach ($key in $runs.Keys) {
  $m, $d = $key.Split("|"); $id = $runs[$key]
  $tmp = Join-Path $env:TEMP ("luigi4_" + [guid]::NewGuid())
  for ($t = 1; $t -le 3; $t++) { gh run download $id -n "L4_${N}x${N}_m${m}_d$d" -D $tmp; if ($LASTEXITCODE -eq 0) { break }; Start-Sleep 30 }
  Get-ChildItem $tmp -Filter "L4_*.mat" -ErrorAction SilentlyContinue | Copy-Item -Destination . -Force
  Write-Host "metodo $m delta $d : run $id $(if (Ok $id) { 'success' } else { 'NON RIUSCITO' })"
}
$m = Get-Command matlab -ErrorAction SilentlyContinue
$exe = if ($m) { $m.Source } else { (Get-ChildItem "C:\Program Files\MATLAB\*\bin\matlab.exe" | Sort-Object FullName | Select-Object -Last 1).FullName }
& $exe -batch "confronto_metodi($N)" 2>&1 | Out-File -Encoding utf8 log_notte_matlab.txt
Get-Content out_notte\report_notte.txt -ErrorAction SilentlyContinue
Write-Host "FINE notte - report in out_notte"
Stop-Transcript | Out-Null
