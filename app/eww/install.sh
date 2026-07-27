#!/usr/bin/env bash
set -euo pipefail

# install.sh модуля eww — установка дашборда Elkowar's Wacky Widgets.

MODULE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$MODULE_DIR/../.." && pwd)"

source "$REPO_ROOT/lib/module.sh"
module_init "$@"

echo "==> Применение модуля eww"

module_packages

if command -v hyprctl >/dev/null && hyprctl monitors >/dev/null 2>&1; then
    eww_monitor=$(hyprctl monitors -j | jq -r ".[] | select(.name == \"$settings_internalOutput\") | .model")
    [[ -n "$eww_monitor" && "$eww_monitor" != "null" ]] || eww_monitor="0"
else
    eww_monitor="0"
fi
export eww_monitor

module_render
module_units
module_reload

echo "==> Модуль eww успешно применён"
