#!/usr/bin/env bash
set -euo pipefail

# Меню питания
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

# Доступные действия
LOCK="Блокировать"
SLEEP="Спящий режим"
LOGOUT="Выйти"
REBOOT="Перезагрузка"
SHUTDOWN="Выключение"

# Показываем главное меню
ACTION=$(printf "%s\n%s\n%s\n%s\n%s\n" "$LOCK" "$SLEEP" "$LOGOUT" "$REBOOT" "$SHUTDOWN" | run_menu "Питание")

# Если ничего не выбрано (отмена через Esc)
if [[ -z "$ACTION" ]]; then
    exit 0
fi

# Подтверждение для необратимых действий
confirm_action() {
    local action="$1"
    local CONFIRM="Да, $action"
    local CANCEL="Отмена"
    local choice
    choice=$(printf "%s\n%s\n" "$CONFIRM" "$CANCEL" | run_menu "Вы уверены?")
    
    if [[ "$choice" != "$CONFIRM" ]]; then
        exit 0
    fi
}

case "$ACTION" in
    "$LOCK")
        uwsm app -- hyprlock
        ;;
    "$SLEEP")
        systemctl suspend
        ;;
    "$LOGOUT")
        confirm_action "выйти"
        # Выход через отсоединённый запуск, чтобы scope не прервал выполнение
        systemd-run --user uwsm stop
        ;;
    "$REBOOT")
        confirm_action "перезагрузить"
        systemctl reboot
        ;;
    "$SHUTDOWN")
        confirm_action "выключить"
        systemctl poweroff
        ;;
    *)
        notify_fail "Неизвестное действие" "$ACTION"
        exit 1
        ;;
esac
