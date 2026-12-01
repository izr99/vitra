# ============================================================
#  PDF Pro — Build del instalador (Inno Setup)
#  Uso:  powershell -ExecutionPolicy Bypass -File scripts\build_installer.ps1
# ============================================================
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$version = "1.0.0"

Set-Location $root

# 0. Localizar Flutter si no está en PATH
if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
  $flutterCandidates = @(
    "$env:USERPROFILE\flutter\bin",
    "$env:LOCALAPPDATA\flutter\bin",
    "C:\flutter\bin",
    "C:\src\flutter\bin"
  )
  $flutterBin = $flutterCandidates |
    Where-Object { Test-Path (Join-Path $_ "flutter.bat") } |
    Select-Object -First 1
  if ($flutterBin) {
    $env:Path += ";$flutterBin"
  } else {
    throw "Flutter no encontrado en PATH ni en las rutas habituales."
  }
}

# 1. Compilar en Release
Write-Host ">> flutter build windows --release ..." -ForegroundColor Cyan
flutter build windows --release
if ($LASTEXITCODE -ne 0) { throw "flutter build windows fallo" }

# 2. Localizar Inno Setup (ISCC.exe)
$isccCandidates = @(
  "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe",
  "$env:ProgramFiles\Inno Setup 6\ISCC.exe",
  "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe"
)
$iscc = $isccCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $iscc) {
  throw @"
No se encontro Inno Setup 6 (ISCC.exe).
Instalalo desde https://jrsoftware.org/isdl.php y vuelve a ejecutar.
"@
}

# 3. (Opcional) Incluir el redistribuible de VC++ si esta descargado
$redistDir = Join-Path $root "packaging\windows\redist"
New-Item -ItemType Directory -Force $redistDir | Out-Null
$redistTarget = Join-Path $redistDir "vc_redist.x64.exe"
if (-not (Test-Path $redistTarget)) {
  try {
    Write-Host ">> Descargando vc_redist.x64.exe ..." -ForegroundColor Cyan
    Invoke-WebRequest -UseBasicParsing `
      -Uri "https://aka.ms/vs/17/release/vc_redist.x64.exe" `
      -OutFile $redistTarget
  } catch {
    Write-Warning "No se pudo descargar vc_redist.x64.exe; el instalador lo comprobara y lo omitira si ya existe en el sistema."
  }
}

# 4. Generar instalador
Write-Host ">> ISCC packaging\windows\installer.iss ..." -ForegroundColor Cyan
& $iscc "/DAppVersion=$version" (Join-Path $root "packaging\windows\installer.iss")
if ($LASTEXITCODE -ne 0) { throw "ISCC fallo" }

$out = Join-Path $root "dist\installer\vitra-setup-$version.exe"
Write-Host ""
Write-Host "INSTALADOR OK: $out" -ForegroundColor Green
