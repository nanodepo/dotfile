#!/usr/bin/env bash
set -euo pipefail

# install.sh модуля waybar — установка Waybar и развёртывание конфигурации.
#
# Идемпотентен. Устанавливает waybar, рендерит конфигурацию и стили,
# настраивает systemd юнит для управления панелью.

MODULE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$MODULE_DIR/../.." && pwd)"

source "$REPO_ROOT/lib/module.sh"
module_init "$@"

echo "==> Установка модуля waybar"

module_packages
module_render

# Даём права на исполнение скрипту переключения
chmod +x "$XDG_CONFIG_HOME/waybar/scripts/waybar-toggle.sh"
chmod +x "$XDG_CONFIG_HOME/waybar/scripts/claude-limits.sh"
chmod +x "$XDG_CONFIG_HOME/waybar/scripts/codex-limits.sh"
chmod +x "$XDG_CONFIG_HOME/waybar/scripts/gemini-limits.sh"

module_units

echo "==> Модуль waybar успешно применён"
