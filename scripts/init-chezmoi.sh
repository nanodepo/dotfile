#!/usr/bin/env bash
set -euo pipefail

echo "==> [Фаза 2] Инициализация Chezmoi"

echo "-> 1. Установка chezmoi..."
if ! command -v chezmoi &> /dev/null; then
    sudo pacman -S --needed --noconfirm chezmoi
else
    echo "   chezmoi уже установлен."
fi

echo "-> 2. Инициализация chezmoi..."
# Указываем chezmoi использовать текущую директорию (projects/dotfiles) как source
chezmoi init --source ~/projects/dotfiles

echo "==> Инициализация Chezmoi завершена! Теперь можно использовать ./scripts/apply.sh"
