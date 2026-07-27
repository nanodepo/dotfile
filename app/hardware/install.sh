#!/usr/bin/env bash
set -euo pipefail

# install.sh модуля hardware — установка ядер, прошивок, микрокода и утилит управления железом.

MODULE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$MODULE_DIR/../.." && pwd)"

source "$REPO_ROOT/lib/module.sh"
module_init "$@"

echo "==> Установка модуля hardware"

module_packages
module_render

chmod +x "$XDG_CONFIG_HOME/hardware/scripts/brightness.sh"

module_units

echo "==> Модуль hardware успешно применён"
