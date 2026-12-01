# ============================================================
#  VITRA — Generador de .ico multi-tamano desde PNG
#  Uso: powershell -ExecutionPolicy Bypass -File scripts\make_ico.ps1
# ============================================================
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Add-Type -AssemblyName System.Drawing

function Draw-SquareFit {
  param(
    [Parameter(Mandatory=$true)][System.Drawing.Image]$Src,
    [Parameter(Mandatory=$true)][int]$Size
  )
  $bmp = New-Object System.Drawing.Bitmap($Size, $Size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.Clear([System.Drawing.Color]::Transparent)
  $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
  $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
  $g.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality

  $scale = [Math]::Min($Size / [double]$Src.Width, $Size / [double]$Src.Height)
  $drawW = [Math]::Max(1, [int][Math]::Round($Src.Width * $scale))
  $drawH = [Math]::Max(1, [int][Math]::Round($Src.Height * $scale))
  $x = [int][Math]::Floor(($Size - $drawW) / 2.0)
  $y = [int][Math]::Floor(($Size - $drawH) / 2.0)

  $g.DrawImage($Src, $x, $y, $drawW, $drawH)
  $g.Dispose()
  return $bmp
}

function ConvertTo-Ico {
  param(
    [Parameter(Mandatory=$true)][string]$SourcePng,
    [Parameter(Mandatory=$true)][string]$DestIco,
    [int[]]$Sizes = @(16, 24, 32, 48, 64, 128, 256)
  )
  $src = [System.Drawing.Image]::FromFile($SourcePng)
  try {
    $blobs = @()
    foreach ($s in $Sizes) {
      $bmp = Draw-SquareFit -Src $src -Size $s
      $ms = New-Object System.IO.MemoryStream
      $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
      $bmp.Dispose()
      $blobs += ,@{ Size = $s; Bytes = $ms.ToArray() }
      $ms.Dispose()
    }
    # Estructura ICO: cabecera + entradas + datos PNG (Windows Vista+)
    $count = $blobs.Count
    $headerSize = 6 + 16 * $count
    $ms = New-Object System.IO.MemoryStream
    $bw = New-Object System.IO.BinaryWriter($ms)
    $bw.Write([UInt16]0)      # reserved
    $bw.Write([UInt16]1)      # type: icon
    $bw.Write([UInt16]$count)
    $offset = $headerSize
    foreach ($b in $blobs) {
      $dim = if ($b.Size -ge 256) { 0 } else { $b.Size }
      $bw.Write([Byte]$dim)          # width
      $bw.Write([Byte]$dim)          # height
      $bw.Write([Byte]0)             # colors
      $bw.Write([Byte]0)             # reserved
      $bw.Write([UInt16]1)           # planes
      $bw.Write([UInt16]32)          # bit count
      $bw.Write([UInt32]$b.Bytes.Length)
      $bw.Write([UInt32]$offset)
      $offset += $b.Bytes.Length
    }
    foreach ($b in $blobs) { $bw.Write($b.Bytes) }
    $bw.Flush()
    $destDir = Split-Path -Parent $DestIco
    if ($destDir -and -not (Test-Path $destDir)) {
      New-Item -ItemType Directory -Path $destDir -Force | Out-Null
    }
    [System.IO.File]::WriteAllBytes($DestIco, $ms.ToArray())
    $bw.Dispose(); $ms.Dispose()
    Write-Host "OK $DestIco ($((Get-Item $DestIco).Length) bytes, $count tamanos)"
  } finally {
    $src.Dispose()
  }
}

# 1. Icono de la app (exe, Explorer, barra de tareas, instalador)
ConvertTo-Ico -SourcePng (Join-Path $root "windows\runner\resources\app_icon.png") `
  -DestIco (Join-Path $root "windows\runner\resources\app_icon.ico")

# 2. Icono para archivos .pdf en Explorer (asociacion del instalador)
ConvertTo-Ico -SourcePng (Join-Path $root "windows\runner\resources\file_pdf.png") `
  -DestIco (Join-Path $root "packaging\windows\pdf_file.ico") `
  -Sizes @(16, 24, 32, 48, 64, 128, 256)

# 3. macOS: redimensiona el icono de app al iconset (opcional)
try {
  $iconset = Join-Path $root "macos\Runner\Assets.xcassets\AppIcon.appiconset"
  $src = [System.Drawing.Image]::FromFile((Join-Path $root "windows\runner\resources\app_icon.png"))
  foreach ($k in @(16, 32, 64, 128, 256, 512, 1024)) {
    $bmp = Draw-SquareFit -Src $src -Size $k
    $out = Join-Path $iconset ("app_icon_{0}.png" -f $k)
    $bmp.Save($out, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
    Write-Host "OK macOS app_icon_$k.png"
  }
  $src.Dispose()
} catch {
  Write-Warning "macOS iconset omitido: $($_.Exception.Message)"
}
