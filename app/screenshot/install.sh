#!/usr/bin/env bash
set -euo pipefail

# install.sh модуля screenshot

MODULE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$MODULE_DIR/../.." && pwd)"

source "$REPO_ROOT/lib/module.sh"
module_init "$@"

echo "==> Установка модуля screenshot..."

module_packages
module_render

# Создаём папку для скриншотов
mkdir -p "$HOME/Pictures/Screenshots"

module_units

echo "screenshot: установка завершена."
