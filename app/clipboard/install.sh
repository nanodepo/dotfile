#!/usr/bin/env bash
set -euo pipefail

# install.sh модуля clipboard — установка и запуск wl-clipboard и cliphist.

MODULE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$MODULE_DIR/../.." && pwd)"

source "$REPO_ROOT/lib/module.sh"
module_init "$@"

echo "==> Установка модуля clipboard..."

module_packages
module_render
module_units

echo "==> Модуль clipboard успешно применён."
