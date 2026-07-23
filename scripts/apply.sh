#!/usr/bin/env bash
set -euo pipefail

echo "==> Применение конфигураций chezmoi..."
chezmoi apply -v
echo "==> Конфигурации успешно применены!"
echo ""
echo "==> [Опционально] Для установки/обновления темы SDDM (Gruvbox):"
echo "    sudo ./scripts/setup-sddm.sh"
