#!/usr/bin/env bash
set -euo pipefail

# install.sh модуля memory — настройка сжатия памяти (zram) через zram-generator.

MODULE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$MODULE_DIR/../.." && pwd)"

source "$REPO_ROOT/lib/module.sh"
module_init "$@"

echo "==> Установка модуля memory"

module_packages
module_render

echo "Настройка zram-generator..."
sudo tee /etc/systemd/zram-generator.conf >/dev/null <<EOF
# Этот файл создан модулем memory dotfiles-системы.
# zram-generator читает его и создаёт zram-устройства.

[zram0]
zram-size = ram / 2
compression-algorithm = zstd
EOF

echo "Перезагрузка systemd daemon и запуск zram0..."
sudo systemctl daemon-reload
sudo systemctl restart systemd-zram-setup@zram0.service

module_units

echo "==> Модуль memory успешно применён"
