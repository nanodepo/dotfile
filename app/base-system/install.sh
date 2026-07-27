#!/usr/bin/env bash
set -euo pipefail

# install.sh модуля base-system — установка базовых пакетов и консольных утилит.

MODULE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$MODULE_DIR/../.." && pwd)"

source "$REPO_ROOT/lib/module.sh"
module_init "$@"

echo "==> Установка модуля base-system"

if ! module_config_only; then
    echo "Настройка /etc/pacman.conf..."
    sudo sed -i 's/^#Color/Color/' /etc/pacman.conf
    sudo sed -i 's/^#ParallelDownloads/ParallelDownloads/' /etc/pacman.conf
    if ! grep -q "^ILoveCandy" /etc/pacman.conf; then
        sudo sed -i '/^Color/a ILoveCandy' /etc/pacman.conf
    fi
    sudo sed -i '/^#\[multilib\]/,/^#Include = \/etc\/pacman.d\/mirrorlist/ s/^#//' /etc/pacman.conf

    # Синхронизация баз данных pacman на случай если включили multilib
    sudo pacman -Sy
fi

module_packages

if ! module_config_only; then
    echo "Проверка и установка AUR helper (yay)..."
    if ! command -v yay &> /dev/null && ! command -v paru &> /dev/null; then
        echo "Сборка yay из исходников..."
        TEMP_DIR=$(mktemp -d)
        git clone https://aur.archlinux.org/yay-bin.git "$TEMP_DIR/yay-bin"
        (cd "$TEMP_DIR/yay-bin" && makepkg -si --noconfirm)
        rm -rf "$TEMP_DIR"
    fi
fi

module_render
module_units

echo "==> Модуль base-system успешно применён"
