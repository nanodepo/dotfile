#!/usr/bin/env bash
set -euo pipefail

echo "==> Обновление всех пакетов (pacman + AUR)..."
if command -v yay &> /dev/null; then
    yay -Syu
elif command -v paru &> /dev/null; then
    paru -Syu
else
    sudo pacman -Syu
fi
echo "==> Система обновлена."
