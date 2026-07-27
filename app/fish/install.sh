#!/usr/bin/env bash
set -euo pipefail

# install.sh модуля fish — установка оболочки, утилит и плагинов
#
# Идемпотентен и безопасен. Устанавливает fish, fisher и полезные утилиты,
# разворачивает конфигурацию и обновляет плагины через fisher.

MODULE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$MODULE_DIR/../.." && pwd)"

source "$REPO_ROOT/lib/module.sh"
module_init "$@"

echo "==> Установка модуля fish..."

module_packages
module_render
module_units

chmod +x "$XDG_CONFIG_HOME/fastfetch/scripts/claude-limits.sh"
chmod +x "$XDG_CONFIG_HOME/fastfetch/scripts/codex-limits.sh"

if ! module_config_only; then
    # Обновление плагинов fisher
    echo "==> Установка/обновление плагинов fisher..."
    if command -v fish >/dev/null 2>&1; then
        fish -c "fisher update"
    fi
fi

echo "fish: установка завершена."
