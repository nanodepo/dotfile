#!/usr/bin/env bash
set -euo pipefail

# lib/module.sh — общий движок установки и применения модулей.
#
# Модуль задаёт MODULE_DIR и REPO_ROOT, подключает этот файл и явно вызывает
# нужные этапы в порядке своего install.sh.

source "$REPO_ROOT/lib/render.sh"

MODULE_CONFIG_ONLY=0
MODULE_NAME=""

# module_usage — показывает форму прямого запуска install.sh модуля.
module_usage() {
    cat <<EOF
Использование: $MODULE_DIR/install.sh [--config] [--help]

  --config  применить конфигурацию без установки пакетов и включения system-юнитов
  --help    показать эту справку
EOF
}

# module_init "$@" — разбирает режим, загружает имя модуля и настройки рендера.
module_init() {
    local arg show_help=0

    for arg in "$@"; do
        case "$arg" in
            --config) MODULE_CONFIG_ONLY=1 ;;
            --help) show_help=1 ;;
            *)
                echo "Ошибка: неизвестный аргумент модуля '$arg'" >&2
                module_usage >&2
                return 2
                ;;
        esac
    done

    local manifest="$MODULE_DIR/module.json"
    [[ -f "$manifest" ]] || {
        echo "Ошибка: не найден манифест модуля $manifest" >&2
        return 1
    }
    command -v jq >/dev/null || {
        echo "Ошибка: для работы модуля требуется jq" >&2
        return 1
    }

    MODULE_NAME="$(jq -er '.name | select(type == "string" and length > 0)' "$manifest")" || {
        echo "Ошибка: в $manifest не задано имя модуля" >&2
        return 1
    }

    if (( show_help )); then
        module_usage
        exit 0
    fi

    render_load_settings
}

# module_config_only — успешен только в режиме применения конфигурации.
module_config_only() {
    (( MODULE_CONFIG_ONLY == 1 ))
}

# module_packages — устанавливает официальные и AUR-пакеты полного режима.
module_packages() {
    if module_config_only; then
        echo "Пропуск установки пакетов для модуля $MODULE_NAME (--config)"
        return
    fi

    local manifest="$MODULE_DIR/module.json"
    local -a official_pkgs=() aur_pkgs=()

    mapfile -t official_pkgs < <(jq -r '.packages.official[]?' "$manifest")
    if (( ${#official_pkgs[@]} > 0 )); then
        echo "Установка официальных пакетов..."
        sudo pacman -S --needed --noconfirm "${official_pkgs[@]}"
    fi

    mapfile -t aur_pkgs < <(jq -r '.packages.aur[]?' "$manifest")
    if (( ${#aur_pkgs[@]} > 0 )); then
        echo "Установка AUR пакетов..."
        if command -v paru >/dev/null; then
            paru -S --needed --noconfirm "${aur_pkgs[@]}"
        elif command -v yay >/dev/null; then
            yay -S --needed --noconfirm "${aur_pkgs[@]}"
        else
            echo "Ошибка: AUR helper (paru/yay) не найден" >&2
            return 1
        fi
    fi
}

# module_render — доставляет resources[] модуля в XDG_CONFIG_HOME.
module_render() {
    local src dest

    echo "Рендер ресурсов..."
    while IFS=$'\t' read -r src dest; do
        [[ -z "$src" ]] && continue
        render_resource "$MODULE_DIR/$src" "$dest"
    done < <(jq -r '.resources[]? | "\(.src)\t\(.dest)"' "$MODULE_DIR/module.json")
}

# module_units — включает юниты при установке и применяет активные user-юниты
# в режиме конфигурации. System-юниты в режиме конфигурации не изменяются.
module_units() {
    local manifest="$MODULE_DIR/module.json"
    local -a user_units=() system_units=()

    mapfile -t user_units < <(jq -r '.units[]?' "$manifest")
    mapfile -t system_units < <(jq -r '.systemUnits[]?' "$manifest")

    if (( ${#user_units[@]} > 0 )); then
        systemctl --user daemon-reload
        if module_config_only; then
            echo "Применение активных user-юнитов..."
            systemctl --user try-reload-or-restart "${user_units[@]}"
        else
            echo "Включение user-юнитов..."
            systemctl --user enable --now "${user_units[@]}"
        fi
    fi

    if (( ${#system_units[@]} > 0 )); then
        if module_config_only; then
            echo "Пропуск system-юнитов для модуля $MODULE_NAME (--config)"
        else
            echo "Включение system-юнитов..."
            sudo systemctl enable --now "${system_units[@]}"
        fi
    fi
}

# module_reload — запускает собственный reload-хук после остальных этапов.
module_reload() {
    local hook="$MODULE_DIR/reload.sh"
    [[ -f "$hook" ]] || return 0
    "$hook"
}
