#!/usr/bin/env bash
set -euo pipefail

# install.sh модуля rust

MODULE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$MODULE_DIR/../.." && pwd)"

source "$REPO_ROOT/lib/module.sh"
module_init "$@"

echo "==> Установка модуля rust..."

module_packages
module_render
module_units

if ! module_config_only; then
    # Инициализация rustup: установка стабильного тулчейна по умолчанию, если не установлен
    if command -v rustup &>/dev/null; then
        if ! rustup toolchain list 2>/dev/null | grep -q "stable"; then
            echo "rust: установка стабильного toolchain через rustup..."
            rustup default stable
        fi
    fi
fi

echo "rust: установка завершена."
