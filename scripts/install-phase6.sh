#!/usr/bin/env bash
set -e
set -u

echo "Установка пакетов для Фазы 6 (Повседневные приложения)..."

# Основные GUI приложения
# xdg-user-dirs нужен для настройки ~/Downloads, ~/Documents и т.д.
# thunar-volman для авто-монтирования флешек (требует gvfs)
PACKAGES=(
    "google-chrome"        # Браузер (AUR)
    "telegram-desktop"     # Мессенджер
    "thunar"               # Файловый менеджер
    "thunar-archive-plugin"
    "thunar-volman"
    "gvfs"                 # Поддержка виртуальных файловых систем для Thunar (Trash, монтирование)
    "file-roller"          # Архиватор для Thunar
    "zathura"              # Просмотр PDF
    "zathura-pdf-mupdf"
    "imv"                  # Просмотр изображений Wayland
    "mpv"                  # Видеоплеер
    "xdg-user-dirs"        # Настройка XDG директорий
)

echo "Установка пакетов: ${PACKAGES[*]}"
if command -v yay &> /dev/null; then
    yay -S --needed --noconfirm "${PACKAGES[@]}"
elif command -v paru &> /dev/null; then
    paru -S --needed --noconfirm "${PACKAGES[@]}"
else
    echo "Ошибка: не найден ни yay, ни paru."
    exit 1
fi

echo "Обновление XDG директорий..."
xdg-user-dirs-update

echo "Фаза 6 успешно установлена!"
