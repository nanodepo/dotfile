#!/usr/bin/env bash
# claude-limits.sh — строка прогресс-бара лимита подписки Claude Code.
#
# Данные берутся из того же endpoint, что отвечает за `/usage` внутри сессии;
# OAuth-токен читается из ~/.claude/.credentials.json. Строка печатается из
# кэша, а обновление уходит отдельным фоновым процессом: приветствие оболочки
# не ждёт сети.
#
# Бар — дорожка из точек, которую пакман съедает слева направо. Полная дорожка
# означает нетронутый лимит, пакман у правого края — исчерпанный.

set -uo pipefail

CREDENTIALS="${CLAUDE_CREDENTIALS:-$HOME/.claude/.credentials.json}"
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/claude-limits.json"
ENDPOINT="https://api.anthropic.com/api/oauth/usage"

PACMAN='𜱭'
DOT='·'
# Знаки отсутствия значения общие на всю станцию: `—` — ответа ещё не было,
# `?` — источник не ответил.
DASH='—'
QUERY='?'

# Дорожка в 20 клеток вписывается в кадр fastfetch на окне 76×24.
CELLS=20
# Возраст кэша, после которого запускается фоновое обновление.
TTL=300
# Возраст, после которого данные считаются недостоверными: токен живёт около
# 11 суток и обновляется только запуском самого claude, поэтому просроченный
# кэш честнее показать отказом источника, чем выдать вчерашние проценты за
# текущие.
STALE=3600

WINDOW=""
MODE=line
C_OK="" C_WARN="" C_ERR="" C_PAC="" C_DIM="" C_ATT=""

usage() {
    cat <<EOF
Использование: claude-limits.sh <session|weekly> [опции]

  session   пятичасовое окно
  weekly    недельное окно

  --colors <ok,warn,err,pac,dim,att>
                                  индексы палитры xterm-256; без них бар без цвета
  --cells <N>                     длина дорожки, по умолчанию $CELLS
  --ttl <сек>                     возраст кэша до обновления, по умолчанию $TTL
  --refresh                       обновить кэш и выйти
  --json                          показать сырой ответ из кэша
EOF
}

while (( $# )); do
    case "$1" in
        session | weekly) WINDOW="$1" ;;
        --colors)
            IFS=, read -r C_OK C_WARN C_ERR C_PAC C_DIM C_ATT <<<"${2-}"
            shift
            ;;
        --cells) CELLS="${2-}" && shift ;;
        --ttl) TTL="${2-}" && shift ;;
        --refresh) MODE=refresh ;;
        --json) MODE=json ;;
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

# paint <индекс> <текст> — красит текст, если индекс задан.
paint() {
    if [[ -n "$1" ]]; then
        printf '\033[38;5;%sm%s\033[0m' "$1" "$2"
    else
        printf '%s' "$2"
    fi
}

# repeat <строка> <сколько> — повтор без внешних команд.
repeat() {
    local i out=""
    for (( i = 0; i < $2; i++ )); do out+="$1"; done
    printf '%s' "$out"
}

# track <остаток 0..100> — дорожка: съеденное поле, пакман, оставшиеся точки.
track() {
    local left="$1" eaten dots color
    (( left < 0 )) && left=0
    (( left > 100 )) && left=100

    # Пакман занимает клетку и проходит дорожку целиком: при полном остатке он
    # стоит на первой клетке, при нулевом — на последней.
    eaten=$(( ((100 - left) * (CELLS - 1) + 50) / 100 ))
    dots=$(( CELLS - eaten - 1 ))

    if (( left >= 50 )); then
        color="$C_OK"
    elif (( left >= 20 )); then
        color="$C_WARN"
    else
        color="$C_ERR"
    fi

    repeat ' ' "$eaten"
    paint "$C_PAC" "$PACMAN"
    paint "$color" "$(repeat "$DOT" "$dots")"
}

# left_for <секунд> — остаток времени в пять знаков: `6d19h`, `1h57m`, `12m`.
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

# right <текст> <колонок> — выравнивание вправо. Своя форма нужна из-за знаков
# `—` и `∞`: они занимают колонку, но три байта, а printf считает байты.
right() {
    local text="$1" pad=$(( $2 - ${#1} ))
    (( pad > 0 )) && repeat ' ' "$pad"
    printf '%s' "$text"
}

# tail_for <процент|знак> <срок> [цвет] — хвост строки: остаток и время до
# сброса. Цвет накладывается после выравнивания: right считает байты, а escape
# последовательность сбила бы ему ширину поля.
tail_for() {
    local color="${3-}"
    printf '  %s  %s\n' \
        "$(paint "$color" "$(right "$1" 4)")" \
        "$(paint "$color" "$(right "$2" 5)")"
}

# ghost — дорожка без значения. Она остаётся на месте, чтобы кадр не схлопнулся,
# и целиком приглушена: в этот момент она не данные, а рамка. Смысл несёт хвост.
ghost() {
    paint "$C_DIM" "$(repeat "$DOT" "$CELLS")"
}

# pending — ответа ещё не было: обновление ушло в фон, значение появится.
pending() {
    ghost
    tail_for "$DASH" "$DASH" "$C_DIM"
}

# failed — источник не ответил: кэш просрочен, ответ не разобран, учётных данных
# или jq нет.
failed() {
    ghost
    tail_for "$QUERY" "$QUERY" "$C_ATT"
}

# refresh — тянет свежий ответ в кэш. Блокировка отсекает второй заход: обе
# строки бара зовут скрипт одновременно и обе видят кэш просроченным.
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
        # Протухший токен и обрыв сети оставляют прошлый кэш на месте: его
        # возраст сам доведёт строку до прочерка, когда данные устареют.
        rm -f "$tmp"
        return 1
    fi
}

# refresh_detached — обновление вне горячего пути. Потоки закрыты: иначе
# fastfetch ждал бы конца фонового процесса, держащего его канал вывода.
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
    json)
        [[ -f "$CACHE" ]] || { echo "claude-limits: кэш пуст" >&2; exit 1; }
        cat "$CACHE"
        exit 0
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

# jq разбирает и ответ, и кэш: без него источник недоступен целиком.
if ! command -v jq >/dev/null 2>&1; then
    failed
    exit 0
fi

# Кэша нет — причину показывают учётные данные. Пока они на месте, ответ ещё в
# пути; без них обновлению неоткуда взяться, и это уже отказ источника. Признак
# читается синхронно, поэтому все строки кадра сходятся на одном состоянии.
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

# resets_at приходит с долями секунды и смещением `+00:00`; date их не
# разбирает, поэтому хвост срезается до вида, который он понимает.
reset_at="${reset_at%%.*}Z"
reset_epoch="$(date -d "$reset_at" +%s 2>/dev/null || echo 0)"

track $(( 100 - used ))
tail_for "$(( 100 - used ))%" "$(left_for $(( reset_epoch - $(date +%s) )))"
