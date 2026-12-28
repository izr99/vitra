# ============================================================
#  VITRA - Empaquetado final de publicacion (dist\VITRA-v1.0.0)
#  Uso: powershell -ExecutionPolicy Bypass -File scripts\package_release.ps1
# ============================================================
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$version = "1.0.0"

Set-Location $root

# 1. Compilar Portable + Instalador limpios
Write-Host "=== 1/3 Compilando Windows Portable ===" -ForegroundColor Cyan
powershell -ExecutionPolicy Bypass -File (Join-Path $root "scripts\build_portable.ps1")
if ($LASTEXITCODE -ne 0) { throw "build_portable fallo" }

Write-Host "=== 2/3 Compilando Windows Instalador ===" -ForegroundColor Cyan
powershell -ExecutionPolicy Bypass -File (Join-Path $root "scripts\build_installer.ps1")
if ($LASTEXITCODE -ne 0) { throw "build_installer fallo" }

# 2. Organizar carpeta limpia lista para publicar
Write-Host "=== 3/3 Organizando dist\VITRA-v$version ===" -ForegroundColor Cyan
$dist = Join-Path $root "dist"
$releaseRoot = Join-Path $dist "VITRA-v$version"
$winSetupDir = Join-Path $releaseRoot "Windows-Instalador"
$winPortDir  = Join-Path $releaseRoot "Windows-Portable"
$macDir      = Join-Path $releaseRoot "macOS"

if (Test-Path $releaseRoot) { Remove-Item $releaseRoot -Recurse -Force }
New-Item -ItemType Directory -Force $winSetupDir, $winPortDir, $macDir | Out-Null

# Copiar Windows Instalador
$setupSrc = Join-Path $dist "installer\vitra-setup-$version.exe"
$setupDst = Join-Path $winSetupDir "VITRA-$version-Windows-Setup.exe"
Copy-Item $setupSrc $setupDst -Force

# Copiar Windows Portable (ZIP + carpeta lista y limpia sin cache)
$portSrcDir = Join-Path $dist "vitra-portable-v$version"
$portDstDir = Join-Path $winPortDir "VITRA-Portable"
Copy-Item $portSrcDir $portDstDir -Recurse -Force
$portZipDst = Join-Path $winPortDir "VITRA-$version-Windows-Portable.zip"
Compress-Archive -Path $portDstDir -DestinationPath $portZipDst -CompressionLevel Optimal

# Preparar carpeta macOS (script de compilacion + guia clara)
Copy-Item (Join-Path $root "scripts\build_macos.sh") (Join-Path $macDir "build_macos.sh") -Force
$macReadme = @(
  "VITRA v$version para macOS"
  "=========================="
  ""
  "Nota: Los ejecutables de macOS (.app / .dmg) requieren compilarse en un"
  "entorno macOS con Xcode (no pueden generarse desde Windows)."
  ""
  "Tienes dos formas de generar VITRA-$version-macOS.dmg y .zip:"
  ""
  "Opcion A - Automatico sin Mac (GitHub Actions):"
  "  1. Sube este repositorio a GitHub."
  "  2. Crea y sube el tag v$version (o ejecuta el workflow 'Release VITRA'"
  "     desde la pestana Actions)."
  "  3. GitHub compilara automaticamente Windows (Setup + Portable) y macOS"
  "     (.dmg, .pkg y .zip) usando .github/workflows/release.yml y los publicara."
  ""
  "Opcion B - En un Mac con Flutter y Xcode:"
  "  Desde la raiz del proyecto ejecuta:"
  "    bash scripts/build_macos.sh"
  "  El resultado quedara en:"
  "    dist/VITRA-v$version/macOS/VITRA-$version-macOS.dmg"
  "    dist/VITRA-v$version/macOS/VITRA-$version-macOS.pkg"
  "    dist/VITRA-v$version/macOS/VITRA-$version-macOS.zip"
) -join "`r`n"
[System.IO.File]::WriteAllText((Join-Path $macDir "LEEME-macOS.txt"), $macReadme, [System.Text.UTF8Encoding]::new($false))

# Notas de lanzamiento (listas para GitHub Releases / pagina de descarga)
$notes = @(
  "# VITRA v$version"
  ""
  "Visor y editor ligero de PDF con interfaz flotante **Liquid Glass** para escritorio."
  ""
  "## Descargas"
  ""
  "| Plataforma | Archivo | Descripcion |"
  "|---|---|---|"
  "| **Windows 10 / 11 (Instalador)** | ``Windows-Instalador/VITRA-$version-Windows-Setup.exe`` | Instalacion guiada, accesos directos y asociacion opcional de archivos ``.pdf`` con icono propio. |"
  "| **Windows 10 / 11 (Portable)** | ``Windows-Portable/VITRA-$version-Windows-Portable.zip`` | Descomprimir y ejecutar ``vitra.exe`` sin instalar ni escribir en el Registro. |"
  "| **macOS** | ``macOS/`` | Incluye ``build_macos.sh`` y workflow automatico de GitHub Actions (``.github/workflows/release.yml``) para generar ``VITRA-$version-macOS.dmg``. |"
  ""
  "## Novedades principales"
  "- Interfaz flotante **Liquid Glass** (modo claro y modo oscuro) con tipografia **Kode Mono**."
  "- Vistas **Pagina unica** (predeterminada), **2 paginas** con avance por pagina y **Scroll continuo**."
  "- Zoom en pasos de **10%**, autoajuste inteligente al maximizar (maximo 120%) y navegacion con flechas del teclado."
  "- Herramientas de marcado (resaltador, subrayado, tachado, tinta, firma PNG y borrador) con guardado real en PDF."
  "- Modo lectura nocturna, modo presentacion (``F11``), busqueda, miniaturas reordenables e impresion nativa."
  "- Verificacion de integridad incluida en ``SHA256SUMS.txt``."
) -join "`r`n"
[System.IO.File]::WriteAllText((Join-Path $releaseRoot "RELEASE_NOTES.md"), $notes, [System.Text.UTF8Encoding]::new($false))

# Generar SHA256SUMS.txt para los archivos descargables
$hashLines = @()
foreach ($file in @($setupDst, $portZipDst)) {
  $h = (Get-FileHash -Path $file -Algorithm SHA256).Hash.ToLowerInvariant()
  $rel = $file.Substring($releaseRoot.Length + 1).Replace('\', '/')
  $hashLines += "$h  $rel"
}
[System.IO.File]::WriteAllText((Join-Path $releaseRoot "SHA256SUMS.txt"), ($hashLines -join "`r`n") + "`r`n", [System.Text.UTF8Encoding]::new($false))

# Limpiar carpetas temporales viejas en dist\ para dejar solo dist\VITRA-v1.0.0
foreach ($old in @("installer", "vitra-portable-v$version", "vitra-portable-v$version.zip")) {
  $p = Join-Path $dist $old
  if (Test-Path $p) { Remove-Item $p -Recurse -Force }
}

Write-Host ""
Write-Host "PUBLICACION LISTA EN: $releaseRoot" -ForegroundColor Green
Get-ChildItem $releaseRoot -Recurse -Depth 2 | Select-Object @{N='Archivo';E={$_.FullName.Substring($releaseRoot.Length+1)}}, Length | Format-Table -AutoSize
