#!/usr/bin/env bash
set -euo pipefail

# install.sh модуля ditto — установка и настройка ASCII-визуализатора клавиатуры

MODULE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$MODULE_DIR/../.." && pwd)"

source "$REPO_ROOT/lib/module.sh"
module_init "$@"

echo "==> Установка модуля ditto..."

module_packages
module_render
module_units

if ! module_config_only; then
    # Настройка доступа к /dev/input/event* для захвата клавиш на Wayland
    echo "==> Настройка прав доступа ditto к устройствам ввода..."
    ditto_bin="$(command -v ditto 2>/dev/null || true)"
    if [[ -n "$ditto_bin" ]]; then
        sudo setcap cap_dac_read_search=ep "$ditto_bin"
        echo "ditto: права cap_dac_read_search установлены для $ditto_bin"
    else
        echo "ditto: бинарник не найден в PATH, пропускаем setcap (выполните после первого запуска)"
    fi
fi

echo "ditto: установка завершена."
