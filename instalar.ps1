# Instalador do Wildventure Online.
# Uso (PowerShell): irm https://raw.githubusercontent.com/KongFx81/ratventure-online/main/instalar.ps1 | iex
# So usa comandos do Windows e o Node.js oficial (assinado). Funciona com o Controlo Inteligente de Aplicacoes ligado.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$repo = 'KongFx81/ratventure-online'
$nv = 'v22.12.0'
$arch = 'x64'
if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { $arch = 'arm64' }
$d = Join-Path $env:TEMP 'ratventure-instalar'
Write-Host ''
Write-Host '  Wildventure Online - instalador' -ForegroundColor Yellow
Write-Host ''
if (Test-Path $d) { Remove-Item $d -Recurse -Force }
New-Item -ItemType Directory -Path $d | Out-Null
$z = Join-Path $d 'jogo.zip'
Write-Host '  [1/3] A descarregar o jogo...'
Invoke-WebRequest -Uri "https://github.com/$repo/releases/latest/download/Ratventure-Online.zip" -OutFile $z -UseBasicParsing
$j = Join-Path $d 'jogo'
New-Item -ItemType Directory -Path $j | Out-Null
tar.exe -xf $z -C $j
if ($LASTEXITCODE -ne 0) { Expand-Archive -Path $z -DestinationPath $j -Force }
$f = Get-ChildItem -Path $j -Recurse -Filter 'servidor.js' | Select-Object -First 1
if (-not $f) { throw 'O pacote do jogo nao tem o servidor.js.' }
$p = $f.DirectoryName
$ne = Join-Path $p 'node\node.exe'
if (-not (Test-Path $ne)) {
  Write-Host '  [2/3] A descarregar o Node.js (so na primeira vez, cerca de 30 MB)...'
  $nz = Join-Path $d 'node.zip'
  Invoke-WebRequest -Uri "https://nodejs.org/dist/$nv/node-$nv-win-$arch.zip" -OutFile $nz -UseBasicParsing
  $nt = Join-Path $d 'node-tmp'
  New-Item -ItemType Directory -Path $nt | Out-Null
  tar.exe -xf $nz -C $nt
  if ($LASTEXITCODE -ne 0) { Expand-Archive -Path $nz -DestinationPath $nt -Force }
  $in = Get-ChildItem -Path $nt -Directory | Select-Object -First 1
  Move-Item -Path $in.FullName -Destination (Join-Path $p 'node')
}
Write-Host '  [3/3] A abrir o instalador...'
Start-Process -FilePath $ne -ArgumentList 'servidor.js', '--instalador' -WorkingDirectory $p
Write-Host ''
Write-Host '  Pronto! Na janela que abriu, carrega em INSTALAR.' -ForegroundColor Green
Write-Host ''
