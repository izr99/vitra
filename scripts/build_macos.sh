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
STAGE_DIR="$(mktemp -d)"
trap 'rm -rf "$STAGE_DIR"' EXIT

cp -R "$APP_PATH" "$STAGE_DIR/VITRA.app"
ln -s /Applications "$STAGE_DIR/Applications"

echo ">> Creando $ZIP_OUT ..."
rm -f "$ZIP_OUT"
ditto -c -k --sequesterRsrc --keepParent "$STAGE_DIR/VITRA.app" "$ZIP_OUT"

echo ">> Creando $DMG_OUT ..."
rm -f "$DMG_OUT"
hdiutil create \
  -volname "VITRA $VERSION" \
  -srcfolder "$STAGE_DIR" \
  -ov -format UDZO \
  "$DMG_OUT"

echo ""
echo "MACOS OK:"
echo "  - $DMG_OUT"
echo "  - $ZIP_OUT"
