#!/usr/bin/env bash
set -euo pipefail

# install.sh модуля network — установка NetworkManager, iwd и nm-connection-editor.

MODULE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$MODULE_DIR/../.." && pwd)"

source "$REPO_ROOT/lib/module.sh"
module_init "$@"

echo "==> Установка модуля network"

module_packages
module_render

echo "Настройка NetworkManager для использования iwd..."
sudo mkdir -p /etc/NetworkManager/conf.d
echo -e "[device]\nwifi.backend=iwd" | sudo tee /etc/NetworkManager/conf.d/wifi_backend.conf > /dev/null

echo "Перезапуск NetworkManager для применения backend..."
sudo systemctl try-restart NetworkManager.service

module_units

echo "==> Модуль network успешно применён"
