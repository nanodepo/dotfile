#!/usr/bin/env bash
set -euo pipefail

# install.sh модуля hyprland — установка и настройка оконного менеджера и экосистемы.

MODULE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$MODULE_DIR/../.." && pwd)"

source "$REPO_ROOT/lib/module.sh"
module_init "$@"

echo "==> Применение модуля $MODULE_NAME"

module_packages
module_render
chmod +x "$XDG_CONFIG_HOME/hypr/scripts/game-monitor.sh" 2>/dev/null || true

# Обои получаются из активной темы: подобранное изображение из `wallpapers/`
# либо ровная заливка `bgBase`. Тот же файл читает экран блокировки.
# ВНИМАНИЕ: Механизм генерации обоев временно отключен по запросу пользователя.
# Используются явные пути к файлам обоев gruvbox из папки wallpapers/.
echo "Получение обоев активной темы (временно отключено)..."
# render_wallpaper "$XDG_CONFIG_HOME/hypr/wallpaper.png"

module_units
module_reload

echo "==> Модуль $MODULE_NAME успешно применён"
