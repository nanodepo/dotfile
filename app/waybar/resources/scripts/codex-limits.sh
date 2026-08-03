#!/usr/bin/env bash
# codex-limits.sh — получение лимитов подписки Codex для Waybar.
#
# Возвращает JSON-строку вида: {"text": "7d 30% 2d21h", "class": "ok"}
# Данные берутся из API и кэшируются.

set -euo pipefail

CREDENTIALS="${CODEX_AUTH:-$HOME/.codex/auth.json}"
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/codex-limits.json"
ENDPOINT="https://chatgpt.com/backend-api/codex/usage"

DASH='—'
QUERY='?'
FOREVER='∞'

LONG_WINDOW=86400

# Возраст кэша, после которого запускается фоновое обновление.
TTL=60
STALE=3600

WINDOW=""
MODE="line"

usage() {
    cat <<EOT
Использование: codex-limits.sh <session|weekly> [опции]

  session   короткое окно; пока Codex его не ограничивает (5h)
  weekly    недельное окно (7d)

  --ttl <сек>                     возраст кэша до обновления, по умолчанию $TTL
  --refresh                       обновить кэш и выйти
EOT
}

while (( $# )); do
    case "$1" in
        session | weekly) WINDOW="$1" ;;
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

left_for() {
    local s="$1"
    (( s <= 0 )) && { printf '0m'; return; }
    if (( s >= 86400 )); then
        printf '%dd%02dh' $(( s / 86400 )) $(( s % 86400 / 3600 ))
    elif (( s >= 3600 )); then
        printf '%dh%02dm' $(( s / 3600 )) $(( s % 3600 / 60 ))
    else
        printf '%dm' $(( s / 60 ))
    fi
}

output_json() {
    printf '{"text": "%s", "class": "%s"}\n' "$1" "$2"
}

get_prefix() {
    if [[ "$WINDOW" == "session" ]]; then
        printf "5h"
    else
        printf "7d"
    fi
}

pending() {
    output_json "$(get_prefix) $DASH" "pending"
}

failed() {
    output_json "$(get_prefix) $QUERY" "failed"
}

unlimited() {
    output_json "$(get_prefix) 0% $FOREVER" "ok"
}

refresh() {
    local token account tmp
    mkdir -p "$(dirname "$CACHE")" || return 1

    exec 9>"$CACHE.lock" || return 1
    flock -n 9 || return 0

    command -v jq >/dev/null 2>&1 || return 1
    token="$(jq -r '.tokens.access_token // empty' "$CREDENTIALS" 2>/dev/null)"
    account="$(jq -r '.tokens.account_id // empty' "$CREDENTIALS" 2>/dev/null)"
    [[ -n "$token" ]] || return 1

    tmp="$(mktemp "$CACHE.XXXXXX")" || return 1
    if curl -fsS --max-time 10 "$ENDPOINT" \
        -H "Authorization: Bearer $token" \
        -H "chatgpt-account-id: $account" \
        -H 'originator: codex_cli_rs' \
        -H 'User-Agent: codex-limits/1.0' \
        -o "$tmp" && jq -e '.rate_limit' "$tmp" >/dev/null 2>&1; then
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

[[ -n "$WINDOW" ]] || {
    echo "codex-limits: не задано окно (session или weekly)" >&2
    usage >&2
    exit 2
}

age=$STALE
if [[ -f "$CACHE" ]]; then
    age=$(( $(date +%s) - $(stat -c %Y "$CACHE" 2>/dev/null || echo 0) ))
fi
(( age >= TTL )) && refresh_detached

if ! command -v jq >/dev/null 2>&1; then
    failed
    exit 0
fi

if [[ ! -f "$CACHE" ]]; then
    if [[ -r "$CREDENTIALS" ]]; then pending; else failed; fi
    exit 0
fi

if (( age >= STALE )); then
    failed
    exit 0
fi

read -r used reset_at < <(
    jq -r --arg w "$WINDOW" --argjson long "$LONG_WINDOW" '
      [.rate_limit.primary_window, .rate_limit.secondary_window]
      | map(select(type == "object" and .limit_window_seconds != null))
      | sort_by(.limit_window_seconds) as $wins
      | (if $w == "weekly"
         then $wins | map(select(.limit_window_seconds >= $long)) | last
         else $wins | map(select(.limit_window_seconds <  $long)) | first
         end) as $o
      | if ($o | type) == "object"
        then "\($o.used_percent // 0 | floor) \($o.reset_at // 0)"
        else "- -" end' "$CACHE" 2>/dev/null
)

if [[ ! "$used" =~ ^[0-9]+$ ]]; then
    if [[ "$WINDOW" == "session" ]]; then unlimited; else failed; fi
    exit 0
fi

left=$(( 100 - used ))
class="ok"
if (( left < 15 )); then
    class="critical"
elif (( left < 30 )); then
    class="warning"
fi

time_str="$(left_for $(( reset_at - $(date +%s) )))"
output_json "$(get_prefix) ${used}% ${time_str}" "$class"

