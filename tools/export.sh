#!/usr/bin/env bash
# Export DEAD ALTITUDE Windows installer and Linux tarball.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

GODOT="${GODOT:-godot}"
TEMPLATES="${HOME}/.local/share/godot/export_templates/4.8.stable"
VERSION="${VERSION:-0.1.1}"

if ! command -v "$GODOT" >/dev/null 2>&1; then
  echo "godot не найден в PATH" >&2
  exit 1
fi
if [[ ! -f "$TEMPLATES/windows_release_x86_64.exe" || ! -f "$TEMPLATES/linux_release.x86_64" ]]; then
  echo "Нет шаблонов экспорта Godot 4.8 в $TEMPLATES" >&2
  echo "Скачайте Godot_v4.8-stable_export_templates.tpz и распакуйте linux/windows x86_64." >&2
  exit 1
fi

mkdir -p build/windows build/linux dist

echo "== import =="
"$GODOT" --headless --path "$ROOT" --import --quit

echo "== windows =="
"$GODOT" --headless --path "$ROOT" --export-release "Windows Desktop" "$ROOT/build/windows/DEAD_ALTITUDE.exe"
test -f build/windows/DEAD_ALTITUDE.exe
test -f build/windows/DEAD_ALTITUDE.pck

echo "== linux =="
"$GODOT" --headless --path "$ROOT" --export-release "Linux" "$ROOT/build/linux/DEAD_ALTITUDE.x86_64"
chmod +x build/linux/DEAD_ALTITUDE.x86_64
test -f build/linux/DEAD_ALTITUDE.x86_64
test -f build/linux/DEAD_ALTITUDE.pck

echo "== windows installer =="
if command -v makensis >/dev/null 2>&1; then
  makensis -V2 "$ROOT/tools/installer/windows.nsi"
else
  echo "makensis нет, собираю zip вместо Setup.exe"
  zip -j "dist/DEAD_ALTITUDE-windows-x86_64.zip" build/windows/DEAD_ALTITUDE.exe build/windows/DEAD_ALTITUDE.pck README.md assets/branding/icon.ico
fi

echo "== linux tarball =="
STAGE="$(mktemp -d)"
mkdir -p "$STAGE/DEAD_ALTITUDE"
cp -a build/linux/DEAD_ALTITUDE.x86_64 "$STAGE/DEAD_ALTITUDE/"
cp -a build/linux/DEAD_ALTITUDE.pck "$STAGE/DEAD_ALTITUDE/"
cp -a tools/installer/linux-install.sh "$STAGE/DEAD_ALTITUDE/install.sh"
chmod +x "$STAGE/DEAD_ALTITUDE/DEAD_ALTITUDE.x86_64" "$STAGE/DEAD_ALTITUDE/install.sh"
cp -a assets/branding/icon.png README.md "$STAGE/DEAD_ALTITUDE/"
tar -C "$STAGE" -czf "dist/DEAD_ALTITUDE-linux-x86_64.tar.gz" DEAD_ALTITUDE
rm -rf "$STAGE"

ls -lh dist
echo "OK $VERSION"
