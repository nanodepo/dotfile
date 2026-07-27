#!/usr/bin/env bash
set -euo pipefail

# install.sh модуля cursor — настройка темы и размера системного курсора.

MODULE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$MODULE_DIR/../.." && pwd)"

source "$REPO_ROOT/lib/module.sh"
module_init "$@"

echo "==> Установка модуля cursor"

module_packages
module_render
module_units

# Настройки курсора
CURSOR_THEME="Bibata-Modern-Classic"
CURSOR_SIZE=24

echo "Настройка курсора для GTK (gsettings)..."
gsettings set org.gnome.desktop.interface cursor-theme "$CURSOR_THEME"
gsettings set org.gnome.desktop.interface cursor-size "$CURSOR_SIZE"

echo "Настройка курсора для Xwayland/X11 (index.theme)..."
ICONS_DIR="$HOME/.local/share/icons/default"
mkdir -p "$ICONS_DIR"
cat <<EOF > "$ICONS_DIR/index.theme"
[Icon Theme]
Inherits=$CURSOR_THEME
EOF

# Legacy fallback (многие старые приложения проверяют только ~/.icons)
if [[ ! -d "$HOME/.icons" ]]; then
    ln -sf "$HOME/.local/share/icons" "$HOME/.icons"
fi

echo "==> Модуль cursor успешно применён. Тема: $CURSOR_THEME, размер: $CURSOR_SIZE."
