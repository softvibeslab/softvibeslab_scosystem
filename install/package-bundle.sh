#!/usr/bin/env bash
set -euo pipefail

# Empaqueta el repo como bundle para distribuir el harness: zip + sha256 en dist/.
# Contenido = archivos versionados en git (HEAD), asi el bundle es exactamente el repo
# publicado, sin locales ni generados. Antes de comprimir valida neutralidad y gobierno
# sobre la copia. Equivalente Windows: install/package-bundle.ps1
# Uso: ./install/package-bundle.sh [fecha YYYY-MM-DD]

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DATE_STAMP="${1:-$(date +%Y-%m-%d)}"
BUNDLE_NAME="softlab-bundle-${DATE_STAMP}"
DIST_DIR="$ROOT_DIR/dist"
STAGE_DIR="$DIST_DIR/$BUNDLE_NAME"
ZIP_PATH="$DIST_DIR/${BUNDLE_NAME}.zip"

case "$DATE_STAMP" in
  *[!0-9-]*|"") echo "Fecha invalida: $DATE_STAMP (usa YYYY-MM-DD)" >&2; exit 1 ;;
esac
git -C "$ROOT_DIR" rev-parse --verify HEAD > /dev/null 2>&1 || {
  echo "Se requiere un clon git con al menos un commit: el bundle se arma desde HEAD." >&2
  exit 1
}
if [ -n "$(git -C "$ROOT_DIR" status --porcelain --untracked-files=no)" ]; then
  echo "AVISO: hay cambios sin commit; el bundle usa HEAD y no los incluye." >&2
fi

rm -rf "$STAGE_DIR" "$ZIP_PATH" "$ZIP_PATH.sha256"
mkdir -p "$DIST_DIR"

git -C "$ROOT_DIR" archive --format=zip --prefix="$BUNDLE_NAME/" -o "$ZIP_PATH" HEAD
(cd "$DIST_DIR" && unzip -q "$ZIP_PATH")

bash "$STAGE_DIR/install/verify-neutral-package.sh" "$STAGE_DIR"
bash "$STAGE_DIR/install/verify-governance.sh" "$STAGE_DIR"

if command -v shasum > /dev/null 2>&1; then
  (cd "$DIST_DIR" && shasum -a 256 "${BUNDLE_NAME}.zip" > "${BUNDLE_NAME}.zip.sha256")
else
  (cd "$DIST_DIR" && sha256sum "${BUNDLE_NAME}.zip" > "${BUNDLE_NAME}.zip.sha256")
fi
unzip -tq "$ZIP_PATH" > /dev/null
rm -rf "$STAGE_DIR"

echo
echo "Bundle created:"
echo "  $ZIP_PATH"
echo "  $ZIP_PATH.sha256"
