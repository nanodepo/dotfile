#!/usr/bin/env bash
# claude-limits.sh — получение лимитов подписки Claude Code для Waybar.
#
# Возвращает JSON с остатками квоты за оба периода.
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

MODE="line"

usage() {
    cat <<EOT
Использование: claude-limits.sh [опции]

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
            echo "claude-limits: неизвестный аргумент '$1'" >&2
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
    printf '{"text":"Claude: %s | %s"}\n' "$(format_window 5h "$1")" "$(format_window 7d "$2")"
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
    if [[ -r "$CREDENTIALS" ]]; then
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

if limits="$(jq -er '
      def remaining($used):
        if ($used | type) == "number"
        then [(100 - $used | floor), 0] | max | [., 100] | min
        else "?"
        end;
      [remaining(.five_hour.utilization), remaining(.seven_day.utilization)]
      | @tsv' "$CACHE" 2>/dev/null)" && [[ -n "$limits" ]]; then
    read -r session weekly <<< "$limits"
    output_json "$session" "$weekly"
else
    output_json "$QUERY" "$QUERY"
fi
