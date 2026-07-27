#!/usr/bin/env bash
set -euo pipefail

# install.sh модуля xdg-user-dirs — управление стандартными директориями пользователя.

MODULE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$MODULE_DIR/../.." && pwd)"

source "$REPO_ROOT/lib/module.sh"
module_init "$@"

module_packages
module_render
module_units
module_reload
