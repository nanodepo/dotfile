#!/usr/bin/env bash
set -euo pipefail

# install.sh модуля journald — настройка политики хранения логов (systemd-journald).

MODULE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$MODULE_DIR/../.." && pwd)"

source "$REPO_ROOT/lib/module.sh"
module_init "$@"

echo "==> Установка модуля journald"

module_packages
module_render

echo "Настройка политики хранения логов (journald.conf.d)..."
sudo mkdir -p /etc/systemd/journald.conf.d

sudo tee /etc/systemd/journald.conf.d/10-limits.conf > /dev/null <<EOF
[Journal]
SystemMaxUse=100M
RuntimeMaxUse=50M
EOF

echo "Перезапуск systemd-journald для применения лимитов..."
sudo systemctl restart systemd-journald

module_units

echo "==> Модуль journald успешно применён"
