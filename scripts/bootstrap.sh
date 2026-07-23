#!/usr/bin/env bash
set -euo pipefail

echo "==> Начало базовой подготовки (Bootstrap)..."

# 1. Настройка pacman.conf
echo "==> Настройка pacman.conf (включение ParallelDownloads, Color, ILoveCandy)..."
if grep -q "^#Color" /etc/pacman.conf; then
    sudo sed -i 's/^#Color/Color/' /etc/pacman.conf
fi
if grep -q "^#ParallelDownloads" /etc/pacman.conf; then
    sudo sed -i 's/^#ParallelDownloads/ParallelDownloads/' /etc/pacman.conf
fi
if ! grep -q "^ILoveCandy" /etc/pacman.conf; then
    if grep -q "^Color" /etc/pacman.conf; then
        sudo sed -i '/^Color/a ILoveCandy' /etc/pacman.conf
    else
        echo "ILoveCandy" | sudo tee -a /etc/pacman.conf >/dev/null
    fi
fi

# 2. Создание базовой структуры директорий
echo "==> Создание структуры директорий..."
mkdir -p ~/.config
mkdir -p ~/.local/bin
mkdir -p ~/.local/share
mkdir -p ~/projects

# 3. Установка AUR-helper
if ! command -v yay &> /dev/null && ! command -v paru &> /dev/null; then
    echo "==> Установка yay (AUR helper)..."
    sudo pacman -S --needed --noconfirm base-devel git
    YAY_DIR=$(mktemp -d)
    git clone https://aur.archlinux.org/yay.git "$YAY_DIR"
    (
        cd "$YAY_DIR"
        makepkg -si --noconfirm
    )
    rm -rf "$YAY_DIR"
else
    echo "==> AUR helper уже установлен."
fi

echo "==> Базовая подготовка завершена."
