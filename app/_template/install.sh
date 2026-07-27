#!/usr/bin/env bash
set -euo pipefail

# install.sh модуля _template — образец контракта установки.
#
# Идемпотентен и безопасен при пустом resources/. Копируется вместе с папкой
# при создании нового модуля; реальный модуль дополняет шаги пакетами и юнитами
# по данным module.json.

MODULE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$MODULE_DIR/../.." && pwd)"

# Движок модуля и переменные темы/настроек (settings_*, theme_*).
source "$REPO_ROOT/lib/module.sh"
module_init "$@"

module_packages

# Собственные установочные шаги выполняются только в полном режиме.
if ! module_config_only; then
    :
fi

# Переменные для шаблонов подготавливаются перед этим вызовом.
module_render

# Собственные конфигурационные шаги выполняются в обоих режимах.
:

module_units
module_reload

echo "_template: образец, разворачивать нечего"
