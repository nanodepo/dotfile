#!/usr/bin/env bash
set -euo pipefail

# install.sh модуля audio — установка PipeWire, WirePlumber и pavucontrol.

MODULE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$MODULE_DIR/../.." && pwd)"

source "$REPO_ROOT/lib/module.sh"
module_init "$@"

echo "==> Установка модуля audio"

module_packages
module_render

chmod +x "$XDG_CONFIG_HOME/audio/scripts/volume.sh"

module_units

echo "==> Модуль audio успешно применён"
