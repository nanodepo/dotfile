#!/usr/bin/env bash
set -euo pipefail

echo "=== Фаза 5: Установка рабочего окружения (Workbench) ==="

PACKAGES=(
    # Шрифты
    ttf-jetbrains-mono-nerd

    # Git
    git
    git-delta

    # CLI утилиты
    ripgrep
    fd
    fzf
    jq
    btop
    eza
    bat

    # Редактор
    neovim
)

echo "Установка пакетов фазы 5..."
if command -v yay &> /dev/null; then
    yay -S --needed --noconfirm "${PACKAGES[@]}"
elif command -v paru &> /dev/null; then
    paru -S --needed --noconfirm "${PACKAGES[@]}"
else
    sudo pacman -S --needed --noconfirm "${PACKAGES[@]}"
fi

echo "=== Установка пакетов фазы 5 завершена! ==="
echo "Не забудьте применить конфигурации с помощью chezmoi apply"
