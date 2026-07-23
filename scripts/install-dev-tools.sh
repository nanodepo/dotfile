#!/usr/bin/env bash
set -euo pipefail

echo "==> Установка инструментов для разработки..."

# Пакеты из официальных репозиториев
PACKAGES=(
    # Docker
    docker
    docker-compose
    docker-buildx

    # Python
    uv
    pyright # LSP для Python (зависит от nodejs)

    # JavaScript/TypeScript
    nodejs
    npm
    pnpm

    # Go
    go
    gopls

    # Rust
    rustup # Удобнее, чем просто пакет rust, позволяет ставить rust-analyzer

    # PHP
    php
    composer
)

echo "==> Установка пакетов: ${PACKAGES[*]}"
paru -S --needed --noconfirm "${PACKAGES[@]}"

echo "==> Настройка Docker..."
# Запуск и включение службы Docker
sudo systemctl enable --now docker.service
# Добавление текущего пользователя в группу docker
if ! groups "$USER" | grep -q '\bdocker\b'; then
    sudo usermod -aG docker "$USER"
    echo "Пользователь $USER добавлен в группу docker. Потребуется перезайти в систему или выполнить 'newgrp docker'."
fi

echo "==> Настройка Rust (rustup)..."
if ! command -v cargo &> /dev/null || ! rustc --version &> /dev/null; then
    rustup default stable
    rustup component add rust-analyzer
else
    echo "Rust тулчейн уже настроен."
fi

echo "==> Установка глобальных пакетов npm (LSP для JS/TS и другие)..."
# typescript-language-server нужен для JS/TS
# intelephense — хороший LSP для PHP
# prettier - форматтер
sudo npm install -g typescript typescript-language-server intelephense prettier

echo "==> Установка Python утилит (через uv)..."
# Установка форматтеров
uv tool install black
uv tool install isort

echo "==> Установка завершена!"
