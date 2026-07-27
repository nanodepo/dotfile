#!/usr/bin/env bash
set -euo pipefail

# reload.sh модуля hyprland
# Перезагружает конфигурацию Hyprland в живой сессии.

if ! command -v hyprctl >/dev/null 2>&1; then
    exit 0
fi

if ! pgrep -x Hyprland >/dev/null 2>&1; then
    exit 0
fi

echo "Перезагрузка конфигурации Hyprland..."
hyprctl reload >/dev/null 2>&1 || true
