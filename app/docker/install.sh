#!/usr/bin/env bash
set -euo pipefail

# install.sh модуля docker — установка Docker, плагинов и добавление пользователя в группу docker.

MODULE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$MODULE_DIR/../.." && pwd)"

source "$REPO_ROOT/lib/module.sh"
module_init "$@"

echo "==> Применение модуля $MODULE_NAME"

module_packages
module_render
module_units

if ! module_config_only; then
    if ! groups "$USER" | grep -q '\bdocker\b'; then
        echo "Добавление пользователя $USER в группу docker..."
        sudo usermod -aG docker "$USER" || echo "Внимание: не удалось добавить пользователя $USER в группу docker (возможно, нужен root)."
        echo "Внимание: чтобы изменения группы вступили в силу, перезайдите в систему или выполните 'newgrp docker'."
    fi
fi

module_reload

echo "==> Модуль $MODULE_NAME успешно применён"
