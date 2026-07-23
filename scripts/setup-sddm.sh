#!/usr/bin/env bash
set -euo pipefail

# =============================================================================
# Скрипт установки и настройки SDDM с темой Gruvbox
# Требует запуска с правами root: sudo ./scripts/setup-sddm.sh
# Идемпотентен — безопасен для повторного запуска.
# =============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(dirname "$SCRIPT_DIR")"
THEME_SRC="$REPO_DIR/sddm/gruvbox-sddm"
THEME_NAME="gruvbox-sddm"
THEME_DEST="/usr/share/sddm/themes/$THEME_NAME"
SDDM_CONF_DIR="/etc/sddm.conf.d"

# --- Проверка прав ---
if [[ $EUID -ne 0 ]]; then
    echo "Ошибка: скрипт должен быть запущен с правами root."
    echo "Использование: sudo $0"
    exit 1
fi

# --- Проверка наличия исходников темы ---
if [[ ! -d "$THEME_SRC" ]]; then
    echo "Ошибка: директория темы не найдена: $THEME_SRC"
    exit 1
fi

# --- 1. Установка необходимых пакетов ---
echo "==> Установка необходимых пакетов (sddm, qt6-svg, qt6-declarative)..."
pacman -S --needed --noconfirm sddm qt6-svg qt6-declarative

# --- 2. Копирование файлов темы ---
echo "==> Копирование темы в $THEME_DEST..."
mkdir -p "$THEME_DEST"
# Удаляем старую версию для чистой установки
rm -rf "${THEME_DEST:?}"/*
cp -r "$THEME_SRC"/* "$THEME_DEST/"
echo "    Тема скопирована."

# --- 3. Настройка SDDM (выбор темы и курсор) ---
echo "==> Настройка SDDM..."
mkdir -p "$SDDM_CONF_DIR"
cat > "$SDDM_CONF_DIR/theme.conf" << EOF
# Конфигурация темы SDDM — сгенерировано setup-sddm.sh
[Theme]
Current=$THEME_NAME
CursorTheme=Adwaita
CursorSize=24
EOF
echo "    Конфигурация записана в $SDDM_CONF_DIR/theme.conf"

# --- 4. Включение systemd-сервиса ---
echo "==> Включение сервиса sddm.service..."
if systemctl is-enabled --quiet sddm.service; then
    echo "    Сервис уже включён."
elif systemctl enable sddm.service; then
    echo "    Сервис включён."
else
    echo "Ошибка: не удалось включить sddm.service." >&2
    exit 1
fi

# --- Готово ---
echo ""
echo "=========================================="
echo "  SDDM с темой Gruvbox успешно установлен!"
echo "=========================================="
echo ""
echo "  Тема будет активна при следующей загрузке."
echo ""
echo "  ВНИМАНИЕ: Если вы используете автозапуск"
echo "  Hyprland через TTY login (fish config),"
echo "  он может конфликтовать с SDDM."
echo "  Проверьте ~/.config/fish/config.fish"
echo ""
