#!/usr/bin/env bash
set -euo pipefail

# install.sh модуля obs-studio
# Устанавливает пакеты согласно module.json

MODULE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$MODULE_DIR/../.." && pwd)"

source "$REPO_ROOT/lib/module.sh"
module_init "$@"

module_packages

# Собственные установочные шаги (если появятся в будущем)
if ! module_config_only; then
    :
fi

module_render

# Конфигурационные шаги
:

module_units
module_reload
