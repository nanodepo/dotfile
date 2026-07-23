#!/usr/bin/env bash
set -e
set -u

echo "Установка пакетов для Фазы 4: Окружение и Desktop Shell (UI/UX)..."

# Официальные репозитории
PACKAGES=(
    # Статус-бар
    waybar
    # Уведомления
    mako
    # Лаунчер
    fuzzel
    # Обои
    hyprpaper
    # Экран блокировки и сон
    hyprlock
    hypridle
    # Буфер обмена
    wl-clipboard
    cliphist
    # Скриншоты
    grim
    slurp
    swappy
    # Управление звуком, сетью и Bluetooth (GUI)
    pavucontrol
    pamixer
    blueman
    network-manager-applet
    # Оформление (Qt, менеджер GTK-тем)
    qt5ct
    qt6ct
    nwg-look
)

echo "Установка пакетов из официальных репозиториев..."
sudo pacman -S --needed "${PACKAGES[@]}"

# AUR
AUR_PACKAGES=(
    # Темы и иконки Gruvbox
    gruvbox-material-gtk-theme-git
    gruvbox-material-icon-theme-git
)

if command -v yay &> /dev/null; then
    echo "Установка пакетов из AUR через yay..."
    yay -S --needed "${AUR_PACKAGES[@]}"
elif command -v paru &> /dev/null; then
    echo "Установка пакетов из AUR через paru..."
    paru -S --needed "${AUR_PACKAGES[@]}"
else
    echo "AUR-helper (yay или paru) не найден! Пожалуйста, установите темы вручную."
fi

echo "Фаза 4: Установка пакетов завершена."
