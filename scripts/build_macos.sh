#!/usr/bin/env bash
# ============================================================
#  VITRA — Build de macOS (.app, .dmg y .zip)
#  Ejecutar en macOS (Xcode + Flutter instalados):
#    bash scripts/build_macos.sh
# ============================================================
set -euo pipefail

VERSION="1.0.0"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

echo ">> flutter pub get ..."
flutter pub get

echo ">> flutter build macos --release ..."
flutter build macos --release

APP_PATH="$ROOT/build/macos/Build/Products/Release/VITRA.app"
if [ ! -d "$APP_PATH" ]; then
  APP_PATH="$ROOT/build/macos/Build/Products/Release/pdf_pro.app"
fi
if [ ! -d "$APP_PATH" ]; then
  echo "ERROR: No se encontro el paquete .app compilado." >&2
  exit 1
fi

OUT_DIR="$ROOT/dist/VITRA-v$VERSION/macOS"
mkdir -p "$OUT_DIR"

ZIP_OUT="$OUT_DIR/VITRA-$VERSION-macOS.zip"
DMG_OUT="$OUT_DIR/VITRA-$VERSION-macOS.dmg"
PKG_OUT="$OUT_DIR/VITRA-$VERSION-macOS.pkg"
STAGE_DIR="$(mktemp -d)"
trap 'rm -rf "$STAGE_DIR"' EXIT

cp -R "$APP_PATH" "$STAGE_DIR/VITRA.app"

# Firma ad-hoc limpia (requerida en Apple Silicon cuando no hay cuenta Apple Developer)
echo ">> Firmando VITRA.app (ad-hoc) ..."
codesign --force --deep --sign - "$STAGE_DIR/VITRA.app"

echo ">> Creando $ZIP_OUT ..."
rm -f "$ZIP_OUT"
ditto -c -k --sequesterRsrc --keepParent "$STAGE_DIR/VITRA.app" "$ZIP_OUT"

echo ">> Creando $DMG_OUT ..."
rm -f "$DMG_OUT"
DMG_SETTINGS="$ROOT/packaging/macos/dmg_settings.py"
if command -v dmgbuild >/dev/null 2>&1 && [ -f "$DMG_SETTINGS" ]; then
  dmgbuild -s "$DMG_SETTINGS" -D "app=$STAGE_DIR/VITRA.app" "VITRA $VERSION" "$DMG_OUT"
else
  echo "   (dmgbuild no encontrado; usando hdiutil basico)"
  ln -s /Applications "$STAGE_DIR/Applications"
  hdiutil create \
    -volname "VITRA $VERSION" \
    -srcfolder "$STAGE_DIR" \
    -ov -format UDZO \
    "$DMG_OUT"
fi

echo ">> Creando $PKG_OUT ..."
rm -f "$PKG_OUT"
xcrun productbuild \
  --component "$STAGE_DIR/VITRA.app" /Applications \
  "$PKG_OUT"

echo ""
echo "MACOS OK:"
echo "  - $DMG_OUT"
echo "  - $PKG_OUT"
echo "  - $ZIP_OUT"
