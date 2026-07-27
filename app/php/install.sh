#!/usr/bin/env bash
set -euo pipefail

# install.sh модуля php — установка языка программирования PHP, Composer и Phpactor.

MODULE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$MODULE_DIR/../.." && pwd)"

source "$REPO_ROOT/lib/module.sh"
module_init "$@"

echo "==> Установка модуля php"

module_packages

if ! module_config_only; then
    echo "Настройка расширений PHP..."
    EXTENSIONS=(
        bcmath curl exif gd iconv intl mysqli pdo_mysql sodium zip
    )
    for ext in "${EXTENSIONS[@]}"; do
        sudo sed -i "s/^;extension=${ext}/extension=${ext}/" /etc/php/php.ini
    done
fi

module_render
module_units

echo "==> Модуль php успешно применён"
