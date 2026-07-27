#!/usr/bin/env bash
set -euo pipefail

# install.sh модуля sddm — менеджер дисплеев и тема station
#
# Устанавливает пакеты, рендерит системный конфиг в ~/.config, собирает тему
# station во временном каталоге и переносит собранное в системные каталоги
# (/usr/share/sddm/themes/ и /etc/sddm.conf.d/) с правами суперпользователя.

MODULE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$MODULE_DIR/../.." && pwd)"

source "$REPO_ROOT/lib/module.sh"
module_init "$@"

echo "==> Применение модуля $MODULE_NAME"

module_packages
module_render

# 3. Сборка темы station во временном каталоге
THEME_SRC="$MODULE_DIR/resources/station"
THEME_DEST=/usr/share/sddm/themes/station

staging="$(mktemp -d)"
trap 'rm -rf "$staging"' EXIT

while IFS= read -r -d '' src; do
    rel="${src#"$THEME_SRC/"}"
    render_file "$src" "$staging/${rel%.in}"
done < <(find "$THEME_SRC" -type f -print0)

render_wallpaper "$staging/backgrounds/wall.png"

# 4. Перенос собранной темы в системный каталог
sudo rm -rf "$THEME_DEST"
sudo mkdir -p "$(dirname "$THEME_DEST")"
sudo cp -r "$staging" "$THEME_DEST"
sudo chmod -R a+rX "$THEME_DEST"

# 5. Системный конфиг SDDM
sudo rm -rf /etc/sddm.conf.d
sudo mkdir -p /etc/sddm.conf.d
sudo cp "$XDG_CONFIG_HOME/sddm/sddm.conf" /etc/sddm.conf.d/station.conf

module_units
module_reload

echo "==> Модуль $MODULE_NAME успешно применён"
