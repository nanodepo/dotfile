#!/usr/bin/env bash
set -euo pipefail

# install.sh модуля menu — меню сессии.

MODULE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$MODULE_DIR/../.." && pwd)"

source "$REPO_ROOT/lib/module.sh"
module_init "$@"

echo "==> Установка модуля menu..."

module_packages
module_render

# Делаем скрипты исполняемыми
chmod +x ~/.config/menu/*.sh 2>/dev/null || true

module_units

echo "menu: установка завершена."
