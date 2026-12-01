# ============================================================
#  PDF Pro — Build de la versión PORTABLE (.zip)
#  Uso:  powershell -ExecutionPolicy Bypass -File scripts\build_portable.ps1
#
#  Compila con --dart-define=PORTABLE=true, añade portable.flag,
#  carpeta data\ vacía y las DLLs de VC++ si están disponibles.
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

# 1. Compilar en Release en modo portable
Write-Host ">> flutter build windows --release --dart-define=PORTABLE=true ..." -ForegroundColor Cyan
flutter build windows --release --dart-define=PORTABLE=true
if ($LASTEXITCODE -ne 0) { throw "flutter build windows fallo" }

$release = Join-Path $root "build\windows\x64\runner\Release"
if (-not (Test-Path $release)) { throw "No existe $release" }

# 2. Cerrar instancias previas de vitra.exe y preparar carpeta portable limpia
Get-Process -Name "vitra" -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Milliseconds 300

$dist = Join-Path $root "dist"
$pkgName = "vitra-portable-v$version"
$pkgDir = Join-Path $dist $pkgName
if (Test-Path $pkgDir) {
  Remove-Item $pkgDir -Recurse -Force
}
New-Item -ItemType Directory -Force $pkgDir | Out-Null

Write-Host ">> Copiando Release limpio ..." -ForegroundColor Cyan
Copy-Item "$release\*" $pkgDir -Recurse -Force

# Verificar que los archivos críticos de Flutter existan
foreach ($req in @("vitra.exe", "flutter_windows.dll", "data\app.so", "data\icudtl.dat", "data\flutter_assets")) {
  if (-not (Test-Path (Join-Path $pkgDir $req))) {
    throw "Falta archivo critico en el paquete portable: $req"
  }
}

# 3. Marcador portable + carpeta de datos vacía
New-Item -ItemType File -Force (Join-Path $pkgDir "portable.flag") | Out-Null
New-Item -ItemType Directory -Force (Join-Path $pkgDir "data") | Out-Null

# 4. DLLs redistribuibles de VC++ (para PCs sin runtime instalado)
Write-Host ">> Copiando DLLs de VC++ (si existen) ..." -ForegroundColor Cyan
$sys = "$env:SystemRoot\System32"
foreach ($dll in @("vcruntime140.dll", "vcruntime140_1.dll", "msvcp140.dll")) {
  $src = Join-Path $sys $dll
  if (Test-Path $src) {
    Copy-Item $src $pkgDir -Force
    Write-Host "   + $dll"
  } else {
    Write-Warning "   - $dll no encontrada en System32"
  }
}

# 5. README portable (UTF-8 limpio sin caracteres rotos)
$readme = @(
  "VITRA (version portable) v$version"
  "====================================="
  ""
  "Ejecuta vitra.exe directamente. No requiere instalacion."
  ""
  "- Todo (ajustes, idioma, recientes, firmas, ultima pagina) se guarda"
  "  en la carpeta data\ junto al ejecutable. Nada se escribe en"
  "  %APPDATA% ni en el Registro de Windows."
  "- IMPORTANTE: dentro de data\ tambien vive el runtime de la app"
  "  (flutter_assets, app.so). NO borres ni muevas esos archivos;"
  "  solo settings.json / recents.json / cache\ / signatures\ son datos"
  "  de usuario."
  "- Puedes copiar esta carpeta a una memoria USB o a cualquier ruta."
  "- Para volver al modo instalado, borra portable.flag e instala la"
  "  version de instalador."
) -join "`r`n"
[System.IO.File]::WriteAllText((Join-Path $pkgDir "LEEME.txt"), $readme, [System.Text.UTF8Encoding]::new($false))

# 6. Comprimir a .zip
$zipPath = Join-Path $dist "$pkgName.zip"
if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
Write-Host ">> Comprimiendo a $pkgName.zip ..." -ForegroundColor Cyan
Compress-Archive -Path $pkgDir -DestinationPath $zipPath -CompressionLevel Optimal

Write-Host ""
Write-Host "PORTABLE OK: $zipPath" -ForegroundColor Green
