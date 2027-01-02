#!/usr/bin/env bash
# Install DEAD ALTITUDE for the current user (Linux x86_64).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PREFIX="${PREFIX:-$HOME/.local}"
APP_DIR="${PREFIX}/share/dead-altitude"
BIN_DIR="${PREFIX}/bin"
APP_MENU="${PREFIX}/share/applications"
ICON_DIR="${PREFIX}/share/icons/hicolor/512x512/apps"

mkdir -p "$APP_DIR" "$BIN_DIR" "$APP_MENU" "$ICON_DIR"
install -m 0755 "$ROOT/DEAD_ALTITUDE.x86_64" "$APP_DIR/DEAD_ALTITUDE.x86_64"
if [[ -f "$ROOT/DEAD_ALTITUDE.pck" ]]; then
  install -m 0644 "$ROOT/DEAD_ALTITUDE.pck" "$APP_DIR/DEAD_ALTITUDE.pck"
fi
if [[ -f "$ROOT/icon.png" ]]; then
  install -m 0644 "$ROOT/icon.png" "$ICON_DIR/dead-altitude.png"
  install -m 0644 "$ROOT/icon.png" "$APP_DIR/icon.png"
fi
if [[ -f "$ROOT/README.md" ]]; then
  install -m 0644 "$ROOT/README.md" "$APP_DIR/README.md"
fi

cat > "$BIN_DIR/dead-altitude" <<EOF
#!/usr/bin/env bash
exec "$APP_DIR/DEAD_ALTITUDE.x86_64" "\$@"
EOF
chmod 0755 "$BIN_DIR/dead-altitude"

cat > "$APP_MENU/dead-altitude.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=DEAD ALTITUDE
Comment=Прототип выживания: ангар, кабина, первый полёт
Exec=$BIN_DIR/dead-altitude
Icon=dead-altitude
Terminal=false
Categories=Game;
StartupNotify=true
EOF

if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database "$APP_MENU" >/dev/null 2>&1 || true
fi

echo "Установлено в $APP_DIR"
echo "Запуск: dead-altitude"
echo "Удаление: $APP_DIR/uninstall.sh"

cat > "$APP_DIR/uninstall.sh" <<EOF
#!/usr/bin/env bash
set -euo pipefail
rm -f "$BIN_DIR/dead-altitude"
rm -f "$APP_MENU/dead-altitude.desktop"
rm -f "$ICON_DIR/dead-altitude.png"
rm -rf "$APP_DIR"
echo "DEAD ALTITUDE удалён."
EOF
chmod 0755 "$APP_DIR/uninstall.sh"
