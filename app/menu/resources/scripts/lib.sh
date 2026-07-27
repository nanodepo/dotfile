#!/usr/bin/env bash
# lib.sh — общая обёртка для меню сессии на базе fuzzel

# Функция для вызова fuzzel --dmenu с общими параметрами
# $1 - prompt (подсказка)
# stdin - элементы меню, разделяемые переводами строк
run_menu() {
    local prompt="${1:->}"
    local width="${2:-30}"
    fuzzel --dmenu --prompt="$prompt " --lines=10 --width="$width"
}

# Функция для уведомления об успехе
notify_ok() {
    local summary="$1"
    local body="${2:-}"
    notify-send -a "menu" -u normal -t 3000 "$summary" "$body"
}

# Функция для уведомления об отказе/ошибке
notify_fail() {
    local summary="$1"
    local body="${2:-}"
    notify-send -a "menu" -u critical -t 5000 "$summary" "$body"
}
