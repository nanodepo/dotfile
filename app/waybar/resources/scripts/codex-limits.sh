#!/usr/bin/env bash
# codex-limits.sh — получение лимитов подписки Codex для Waybar.
#
# Возвращает JSON с остатками квоты за оба периода.
# Данные берутся из Codex App Server и кэшируются.

set -euo pipefail

CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/codex-limits.json"

DASH='—'
QUERY='?'

LONG_WINDOW=86400

# Возраст кэша, после которого запускается фоновое обновление.
TTL=60
STALE=3600

MODE="line"

usage() {
    cat <<EOT
Использование: codex-limits.sh [опции]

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
            echo "codex-limits: неизвестный аргумент '$1'" >&2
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
    printf '{"text":"Codex: %s | %s"}\n' "$(format_window 5h "$1")" "$(format_window 7d "$2")"
}

# Удерживаем stdio открытым до ответа сервера.
read_rate_limits() (
    local line reply
    coproc CODEX_SERVER { exec timeout --kill-after=2s 10s codex app-server --listen stdio://; }
    local server_pid="$CODEX_SERVER_PID" input="${CODEX_SERVER[1]}" output="${CODEX_SERVER[0]}"
    trap 'kill "$server_pid" 2>/dev/null || true; wait "$server_pid" 2>/dev/null || true' EXIT

    printf '%s\n' '{"id":1,"method":"initialize","params":{"clientInfo":{"name":"waybar","version":"1.0.0"}}}' >&"$input" || return 1
    while IFS= read -r -u "$output" line; do
        reply="$(jq -c 'select(.id == 1)' <<< "$line")" || return 1
        [[ -n "$reply" ]] || continue
        jq -e '.result | objects' <<< "$reply" >/dev/null || return 1
        break
    done
    [[ -n "$reply" ]] || return 1

    printf '%s\n' '{"method":"initialized"}' '{"id":2,"method":"account/rateLimits/read"}' >&"$input" || return 1
    while IFS= read -r -u "$output" line; do
        reply="$(jq -c 'select(.id == 2)' <<< "$line")" || return 1
        [[ -n "$reply" ]] || continue

        # Приводим ответ к формату существующего кэша.
        jq -ce '
          def window:
            if (.windowDurationMins | type) == "number" and (.usedPercent | type) == "number"
            then {limit_window_seconds: (.windowDurationMins * 60), used_percent: .usedPercent}
            else null
            end;
          .result.rateLimits | objects
          | {rate_limit: {primary_window: (.primary | window), secondary_window: (.secondary | window)}}
        ' <<< "$reply"
        return $?
    done
    return 1
)

refresh() {
    local tmp
    mkdir -p "$(dirname "$CACHE")" || return 1

    exec 9>"$CACHE.lock" || return 1
    flock -n 9 || return 0

    command -v codex >/dev/null 2>&1 && command -v jq >/dev/null 2>&1 || return 1

    tmp="$(mktemp "$CACHE.XXXXXX")" || return 1
    if read_rate_limits >"$tmp"; then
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
    if command -v codex >/dev/null 2>&1; then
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

if limits="$(jq -er --argjson long "$LONG_WINDOW" '
      def remaining($used):
        if ($used | type) == "number"
        then [(100 - $used | floor), 0] | max | [., 100] | min
        else "?"
        end;
      .rate_limit | objects
      | [.primary_window, .secondary_window]
      | map(select(type == "object" and (.limit_window_seconds | type) == "number"))
      | sort_by(.limit_window_seconds) as $windows
      | ($windows | map(select(.limit_window_seconds < $long)) | first) as $session
      | ($windows | map(select(.limit_window_seconds >= $long)) | last) as $weekly
      | [($session | if . == null then "∞" else remaining(.used_percent) end),
         remaining($weekly.used_percent)]
      | @tsv' "$CACHE" 2>/dev/null)" && [[ -n "$limits" ]]; then
    read -r session weekly <<< "$limits"
    output_json "$session" "$weekly"
else
    output_json "$QUERY" "$QUERY"
fi
