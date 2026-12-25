#!/usr/bin/env bash
# gemini-limits.sh — получение лимитов Gemini (Antigravity) для Waybar.
#
# Возвращает JSON с остатками квоты за оба периода (5h и 7d).
# Данные берутся через `agy usage --json` и кэшируются.

set -euo pipefail

AGY_BIN="${AGY_BIN:-$(command -v agy 2>/dev/null || echo "$HOME/.local/bin/agy")}"
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/gemini-limits.json"

# Знаки отсутствия значения общие на всю станцию: `—` — ответа ещё не было или окно отключено, `?` — источник не ответил.
DASH='—'
QUERY='?'

# Возраст кэша, после которого запускается фоновое обновление.
TTL=60
# Возраст, после которого данные считаются недостоверными.
STALE=3600

MODE="line"

usage() {
    cat <<EOT
Использование: gemini-limits.sh [опции]

  --ttl <сек>                     возраст кэша до обновления, по умолчанию $TTL
  --refresh                       обновить кэш и выйти
EOT
}

while (( $# )); do
    case "$1" in
        --ttl) TTL="${2-}" && shift ;;
        --refresh) MODE="refresh" ;;
        -h | --help)
            usage
            exit 0
            ;;
        *)
            echo "gemini-limits: неизвестный аргумент '$1'" >&2
            usage >&2
            exit 2
            ;;
    esac
    shift
done

# Pango окрашивает только подпись периода и процент.
format_window() {
    local period="$1" left="$2" color

    if [[ ! "$left" =~ ^[0-9]+$ ]]; then
        printf '%s %s' "$period" "$left"
        return
    fi

    if (( left < 15 )); then
        color='#e05252'
    elif (( left < 50 )); then
        color='#e89b50'
    else
        printf '%s %s%%' "$period" "$left"
        return
    fi

    printf "<span foreground='%s'>%s %s%%</span>" "$color" "$period" "$left"
}

output_json() {
    printf '{"text":"Gemini: %s | %s"}\n' "$(format_window 5h "$1")" "$(format_window 7d "$2")"
}

refresh() {
    local tmp
    mkdir -p "$(dirname "$CACHE")" || return 1

    exec 9>"$CACHE.lock" || return 1
    flock -n 9 || return 0

    command -v jq >/dev/null 2>&1 || return 1
    [[ -x "$AGY_BIN" ]] || return 1

    tmp="$(mktemp "$CACHE.XXXXXX")" || return 1
    if timeout 20 "$AGY_BIN" usage --json </dev/null >"$tmp" 2>/dev/null \
        && jq -e '.status == "SUCCESS" and (.command.data.groups | type == "array")' "$tmp" >/dev/null 2>&1; then
        mv -f "$tmp" "$CACHE"
    else
        rm -f "$tmp"
        return 1
    fi
}

refresh_detached() {
    if command -v setsid >/dev/null 2>&1; then
        setsid -f "$0" --refresh >/dev/null 2>&1 </dev/null
    else
        ("$0" --refresh >/dev/null 2>&1 </dev/null &)
    fi
}

case "$MODE" in
    refresh)
        refresh
        exit $?
        ;;
esac

age=$STALE
if [[ -f "$CACHE" ]]; then
    age=$(( $(date +%s) - $(stat -c %Y "$CACHE" 2>/dev/null || echo 0) ))
fi
(( age >= TTL )) && refresh_detached

if ! command -v jq >/dev/null 2>&1; then
    output_json "$QUERY" "$QUERY"
    exit 0
fi

if [[ ! -f "$CACHE" ]]; then
    if [[ -x "$AGY_BIN" ]]; then
        output_json "$DASH" "$DASH"
    else
        output_json "$QUERY" "$QUERY"
    fi
    exit 0
fi

if (( age >= STALE )); then
    output_json "$QUERY" "$QUERY"
    exit 0
fi

if limits="$(jq -er --arg dash "$DASH" '
      def bucket($win):
        (.command.data.groups // [])
        | map(select(.name == "Gemini Models" or any(.buckets[]?; .id == "gemini-5h" or .id == "gemini-weekly")))
        | first
        | (.buckets // [])
        | map(select(.window == $win))
        | first;
      def remaining($b):
        if $b == null then "?"
        elif $b.disabled == true then $dash
        elif ($b.remaining_fraction | type) == "number"
        then [($b.remaining_fraction * 100 | round), 0] | max | [., 100] | min
        else "?"
        end;
      [remaining(bucket("5h")), remaining(bucket("weekly"))]
      | @tsv' "$CACHE" 2>/dev/null)" && [[ -n "$limits" ]]; then
    read -r session weekly <<< "$limits"
    output_json "$session" "$weekly"
else
    output_json "$QUERY" "$QUERY"
fi
