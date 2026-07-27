#!/usr/bin/env bash
set -euo pipefail

# install.sh модуля gtk — адаптер темы и настроек для GTK 3/4.
# Рендерит settings.ini и gtk.css, а также прописывает значения в dconf через gsettings.

MODULE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$MODULE_DIR/../.." && pwd)"

source "$REPO_ROOT/lib/module.sh"
module_init "$@"

echo "==> Установка модуля gtk..."

module_packages
module_render
module_units

# Применяем настройки через gsettings для Wayland (эти настройки имеют приоритет над settings.ini)
gtk_theme="adw-gtk3"

echo "gtk: применение настроек gsettings..."
gsettings set org.gnome.desktop.interface gtk-theme "$gtk_theme"
gsettings set org.gnome.desktop.interface icon-theme 'Adwaita'
gsettings set org.gnome.desktop.interface font-name \
    "$settings_font ${settings_interfaceFontSizePt}pt"
gsettings set org.gnome.desktop.interface document-font-name \
    "$settings_font ${settings_interfaceFontSizePt}pt"
gsettings set org.gnome.desktop.interface monospace-font-name \
    "$settings_font ${settings_interfaceFontSizePt}pt"
gsettings set org.gnome.desktop.interface cursor-theme 'Bibata-Modern-Classic'
gsettings set org.gnome.desktop.interface cursor-size 24
# Значение экспортирует render_load_settings через module_init.
# shellcheck disable=SC2154
gsettings set org.gnome.desktop.interface color-scheme "prefer-${theme_polarity}"

echo "gtk: установка завершена."
