#!/usr/bin/env bash
set -euo pipefail

echo "==> [Фаза 3] Установка базовой сессии Wayland (Hyprland)"

PACKAGES=(
    hyprland
    uwsm
    xdg-desktop-portal-hyprland
    xdg-desktop-portal-gtk
    hyprpolkitagent
    gnome-keyring
    seahorse
    foot
    fish
)

echo "-> Установка пакетов: ${PACKAGES[*]}"
if command -v yay &> /dev/null; then
    yay -S --needed --noconfirm "${PACKAGES[@]}"
elif command -v paru &> /dev/null; then
    paru -S --needed --noconfirm "${PACKAGES[@]}"
else
    sudo pacman -S --needed --noconfirm "${PACKAGES[@]}"
fi

# Настройка fish как shell по умолчанию, если это еще не так
if [ "$SHELL" != "$(which fish)" ]; then
    echo "-> Установка fish как shell по умолчанию..."
    chsh -s "$(which fish)"
fi

echo "==> Установка пакетов Фазы 3 завершена!"
