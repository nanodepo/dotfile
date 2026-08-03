#!/usr/bin/env bash
# claude-limits.sh — получение лимитов подписки Claude Code для Waybar.
#
# Возвращает JSON-строку вида: {"text": "5h 62% 2h36m", "class": "ok"}
# Данные берутся из API и кэшируются.

set -euo pipefail

CREDENTIALS="${CLAUDE_CREDENTIALS:-$HOME/.claude/.credentials.json}"
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/claude-limits.json"
ENDPOINT="https://api.anthropic.com/api/oauth/usage"

# Знаки отсутствия значения общие на всю станцию: `—` — ответа ещё не было, `?` — источник не ответил.
DASH='—'
QUERY='?'

# Возраст кэша, после которого запускается фоновое обновление.
TTL=60
# Возраст, после которого данные считаются недостоверными
STALE=3600

WINDOW=""
MODE="line"

usage() {
    cat <<EOT
Использование: claude-limits.sh <session|weekly> [опции]

  session   пятичасовое окно (5h)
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
            echo "claude-limits: неизвестный аргумент '$1'" >&2
            usage >&2
            exit 2
            ;;
    esac
    shift
done

# left_for <секунд> — остаток времени в формате `6d19h`, `1h57m`, `12m`.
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

# output_json <текст> <класс>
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

refresh() {
    local token tmp
    mkdir -p "$(dirname "$CACHE")" || return 1

    exec 9>"$CACHE.lock" || return 1
    flock -n 9 || return 0

    command -v jq >/dev/null 2>&1 || return 1
    token="$(jq -r '.claudeAiOauth.accessToken // empty' "$CREDENTIALS" 2>/dev/null)"
    [[ -n "$token" ]] || return 1

    tmp="$(mktemp "$CACHE.XXXXXX")" || return 1
    if curl -fsS --max-time 10 "$ENDPOINT" \
        -H "Authorization: Bearer $token" \
        -H 'anthropic-beta: oauth-2025-04-20' \
        -o "$tmp" && jq -e '.five_hour and .seven_day' "$tmp" >/dev/null 2>&1; then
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
    echo "claude-limits: не задано окно (session или weekly)" >&2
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
    jq -r --arg w "$WINDOW" '
      (if $w == "session" then .five_hour else .seven_day end) as $o
      | if ($o | type) == "object"
        then "\($o.utilization // 0 | floor) \($o.resets_at // "")"
        else "- -" end' "$CACHE" 2>/dev/null
)

[[ "$used" =~ ^[0-9]+$ ]] || { failed; exit 0; }

reset_at="${reset_at%%.*}Z"
reset_epoch="$(date -d "$reset_at" +%s 2>/dev/null || echo 0)"

left=$(( 100 - used ))
class="ok"
if (( left < 15 )); then
    class="critical"
elif (( left < 30 )); then
    class="warning"
fi

time_str="$(left_for $(( reset_epoch - $(date +%s) )))"
output_json "$(get_prefix) ${used}% ${time_str}" "$class"

