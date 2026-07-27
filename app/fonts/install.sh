#!/usr/bin/env bash
set -euo pipefail

# install.sh модуля fonts — установка системных шрифтов
#
# Идемпотентен и безопасен. Устанавливает базовые шрифты,
# конфигурация через resources не требуется.

MODULE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$MODULE_DIR/../.." && pwd)"

source "$REPO_ROOT/lib/module.sh"
module_init "$@"

module_packages
module_render
module_units
module_reload
