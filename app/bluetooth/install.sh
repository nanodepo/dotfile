#!/usr/bin/env bash
set -euo pipefail

# install.sh модуля bluetooth — установка стека BlueZ и апплета Blueman.

MODULE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$MODULE_DIR/../.." && pwd)"

source "$REPO_ROOT/lib/module.sh"
module_init "$@"

echo "==> Применение модуля $MODULE_NAME"

module_packages
module_render
module_units
module_reload

echo "==> Модуль $MODULE_NAME успешно применён"
