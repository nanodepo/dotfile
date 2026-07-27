#!/usr/bin/env bash
# lib/render.sh — общий движок рендера модульной системы.
#
# Контракт: json — источник данных, shell heredoc — движок подстановки.
# Внешнего шаблонизатора нет. Файл подключается через `source` из корневого
# драйвера `install` и из `app/<module>/install.sh`.
#
# Тема — семейство в двух слоях: `palette` хранит цвета семейства под именами
# upstream, `roles` связывает каноническое имя с *именем* цвета или другой
# роли. Оба блока объявляются на уровне семейства и переопределяются поключево
# внутри `modes.<name>`; вариант объявляет свою `polarity` (dark или light).
# Активное оформление задаёт тройка `theme` + `mode` + необязательный `accent`
# в settings.json, где акцент — один из семи оттенков цветового круга,
# одинаковых во всех семействах.
#
# Наружу выходит только канон, поэтому состав экспорта одинаков при любой
# теме, любом варианте и любом акценте:
#   settings_font, settings_interfaceFontSizePt,
#   settings_theme, settings_mode, settings_accent,
#   settings_internalOutput, settings_externalOutput,
#   theme_polarity — dark или light для выбранного варианта,
#   theme_<name> — по одной на каждое каноническое имя после разыменования:
#   нейтральная лестница, цветовой круг с рядами Dim и Bright, семантика и
#   UI-слоты,
#   theme_ansi0…theme_ansi15 — набор терминала, выведенный движком из канона
#   по назначению слотов, одинаково при любой полярности. Палитра семейства и роли вне канона остаются
#   внутренним сырьём разыменования и в окружение не попадают.
#   Их подставляет heredoc над `.in`-ресурсом.

# Каталог этого файла (…/lib) и корень репозитория.
RENDER_LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$RENDER_LIB_DIR/.." && pwd)"

# Целевой каталог конфигов. XDG_CONFIG_HOME задаётся явно; дефолт — ~/.config.
: "${XDG_CONFIG_HOME:="$HOME/.config"}"

# Контракт канона: имена, которые движок отдаёт модулю. Группы ниже —
# единственный машинный источник контракта.
#
# Обязательные имена объявляет каждое семейство: нейтральная лестница,
# цветовой круг и семантика. Вариант с неполным набором останавливает
# установку, а не даёт нечитаемый рабочий стол.
RENDER_REQUIRED_KEYS=(
    bgDeep bgBase bgRaised bgHigh
    fgDim fgSoft fgMuted fgBase
    red green yellow blue magenta cyan orange
    accent accentAlt error warning ok hint attention
)

# Необязательные имена канона и умолчание каждого — каноническое имя, в
# которое оно разрешается, пока семейство не объявило своё. Ряды Dim и Bright
# повторяют основной оттенок у одноуровневого семейства; UI-слоты берутся из
# нейтральной лестницы. Умолчания подставляются до разыменования, поэтому цель
# умолчания сама может разрешаться по цепочке.
RENDER_OPTIONAL_KEYS=(
    redDim:red greenDim:green yellowDim:yellow blueDim:blue
    magentaDim:magenta cyanDim:cyan orangeDim:orange
    redBright:red greenBright:green yellowBright:yellow blueBright:blue
    magentaBright:magenta cyanBright:cyan orangeBright:orange
    border:bgHigh selection:bgHigh cursor:fgBase
)

# Оттенки, годные в ведущий акцент. Список — свойство движка, а не семейства:
# `"accent": "cyan"` красит станцию бирюзовым в любой теме.
RENDER_ACCENT_KEYS=(red green yellow blue magenta cyan orange)

# ANSI-набор целиком определяется каноном, поэтому в файле темы не
# объявляется. Шесть цветных слотов обычного ряда идут из ряда Dim, яркого —
# из ряда Bright, в порядке терминала; `orange` места в наборе не имеет и
# остаётся только цветом интерфейса.
RENDER_ANSI_HUES=(red green yellow blue magenta cyan)

# Чёрно-белые концы набора берутся по роли, а не по абсолютной светлоте,
# поэтому правило одно на обе полярности. Терминальная программа обращается к
# слоту по назначению, а не по имени: чёрным она заливает подложку, белым
# пишет обычный текст, ярким чёрным — приглушённый, ярким белым — выделенный.
# Отражение слотов по светлоте отдало бы светлому варианту белый цветом фона,
# и любой текст, написанный белым, исчез бы на нём.
RENDER_ANSI_MONO=(ansi0:bgBase ansi7:fgMuted ansi8:fgSoft ansi15:fgBase)

# Разбор файла темы одним проходом jq: слияние уровней семейство → вариант,
# подстановка умолчаний, проверки, разыменование ролей по цепочке. Наружу
# выходят строки `вид<TAB>имя<TAB>значение`: POL — polarity,
# R — разыменованное каноническое имя, ERR — сообщение об отказе.
# Программа либо целиком описывает вариант, либо целиком отказывает: частично
# разобранная тема в окружение не попадает.
IFS= read -r -d '' RENDER_THEME_JQ <<'RENDER_JQ' || :
def ident: type == "string" and test("^[A-Za-z_][A-Za-z0-9_]*$");
def hex6: type == "string" and test("^[0-9a-f]{6}$");
def loc: "режим '\($mode)' темы '\($theme)'";
def need($cond; $msg): if $cond then . else error($msg) end;
def listed($items; $empty): if ($items | length) == 0 then $empty else ($items | join(", ")) end;

# Разыменование имени до значения палитры. Цвет палитры завершает цепочку,
# роль продолжает её. Глубина ограничена, повтор имени — цикл.
def resolve($name; $palette; $roles; $chain):
  if $palette | has($name) then $palette[$name]
  elif $roles | has($name) then
      need($chain | index($name) | not;
           "\(loc): цикл в цепочке ролей: \($chain + [$name] | join(" → "))")
    | need($chain | length < 16;
           "\(loc): цепочка ролей длиннее 16 звеньев: \($chain + [$name] | join(" → "))")
    | resolve($roles[$name]; $palette; $roles; $chain + [$name])
  else
    error("\(loc): имя '\($name)' не объявлено ни в palette, ни в roles; цепочка: \($chain + [$name] | join(" → "))")
  end;

try (
  . as $t
  | need(($t.modes // {} | type) == "object"; "тема '\($theme)': modes должен быть объектом")
  | ($t.modes // {}) as $modes
  | need($modes | has($mode);
         "тема '\($theme)' не объявляет режим '\($mode)'; доступны: \(listed($modes | keys_unsorted; "(вариантов нет)"))")
  | $modes[$mode] as $m
  | ($m.polarity // "") as $polarity
  | need($polarity == "dark" or $polarity == "light";
         "\(loc): polarity должна быть dark или light, получено '\($polarity)'")
  | need((($t.palette // {}) | type) == "object" and (($m.palette // {}) | type) == "object";
         "\(loc): palette должна быть объектом")
  | need((($t.roles // {}) | type) == "object" and (($m.roles // {}) | type) == "object";
         "\(loc): roles должны быть объектом")

  # Уровень варианта переопределяет уровень семейства поключево.
  | (($t.palette // {}) * ($m.palette // {})) as $palette
  | (($t.roles // {}) * ($m.roles // {})) as $declared

  | [$palette | keys[] | select(ident | not)] as $badColorNames
  | need($badColorNames | length == 0;
         "\(loc): имя цвета палитры непригодно как переменная shell: \($badColorNames | join(", "))")
  | [$palette | to_entries[] | select(.value | hex6 | not) | "\(.key)='\(.value)'"] as $badColorValues
  | need($badColorValues | length == 0;
         "\(loc): цвет палитры — шесть hex-символов в нижнем регистре без решётки: \($badColorValues | join(", "))")
  | [$declared | keys[] | select(ident | not)] as $badRoleNames
  | need($badRoleNames | length == 0;
         "\(loc): имя роли непригодно как переменная shell: \($badRoleNames | join(", "))")
  | [$declared | keys[] | select(. == "polarity")] as $reserved
  | need($reserved | length == 0;
         "\(loc): имя роли занято движком: \($reserved | join(", "))")
  | [$declared | keys[] | . as $k | select($palette | has($k))] as $shadowed
  | need($shadowed | length == 0;
         "\(loc): имя объявлено и цветом палитры, и ролью: \($shadowed | join(", "))")
  | [$declared | to_entries[] | select(.value | ident | not) | "\(.key)='\(.value)'"] as $badRoleValues
  | need($badRoleValues | length == 0;
         "\(loc): значение роли — имя цвета палитры или другой роли: \($badRoleValues | join(", "))")

  # Необязательное имя, не объявленное семейством, получает значением имя
  # своего умолчания — до разыменования, поэтому цепочка идёт дальше обычным
  # порядком. Объявленное семейством переопределяет умолчание.
  | ($defaults + $declared) as $filled

  # Акцент из настроек переопределяет роль accent варианта.
  | (if $accent == "" then $filled
     else
         need($accentKeys | index($accent);
              "\(loc): акцент '\($accent)' из settings.json не входит в канон; допустимы: \($accentKeys | join(", "))")
       | $filled + {"accent": $accent}
     end) as $roles

  | [$required[] | . as $k | select($roles | has($k) | not)] as $missing
  | need($missing | length == 0; "\(loc): не объявлено каноническое имя: \($missing | join(", "))")

  # Наружу уходит только канон: роли семейства вне его остаются звеньями
  # цепочки разыменования.
  | ($required + ($defaults | keys_unsorted)) as $canon
  | ([$canon[] | {key: ., value: resolve($roles[.]; $palette; $roles; [.])}] | from_entries) as $values

  # ANSI-набор выводится после разыменования и подстановки умолчаний, поэтому
  # у одноуровневого семейства обычный и яркий ряды совпадают, а не пустуют.
  | ([$ansiMono | to_entries[] | {key: .key, value: $values[.value]}]
     + [$ansiHues | to_entries[] | {key: "ansi\(.key + 1)", value: $values["\(.value)Dim"]}]
     + [$ansiHues | to_entries[] | {key: "ansi\(.key + 9)", value: $values["\(.value)Bright"]}]
     | from_entries) as $ansi

  | [($values + $ansi) | to_entries[] | "R\t\(.key)\t\(.value)"] as $resolved
  | (["POL\t\($polarity)"] + $resolved)[]
) catch ("ERR\t" + (. | tostring))
RENDER_JQ

# render_names_json <имя>… — JSON-массив имён для передачи в jq.
render_names_json() {
    local body
    printf -v body '"%s",' "$@"
    printf '[%s]' "${body%,}"
}

# render_pairs_json <ключ:значение>… — JSON-объект из пар для передачи в jq.
render_pairs_json() {
    local pair body=""
    for pair in "$@"; do
        body+="\"${pair%%:*}\":\"${pair#*:}\","
    done
    printf '{%s}' "${body%,}"
}

# render_load_settings — загружает settings.json и выбранный вариант темы
# в окружение. Вариант выбирается тройкой `theme` + `mode` + `accent`.
render_load_settings() {
    command -v jq >/dev/null || { echo "render: требуется jq" >&2; return 1; }

    local settings="$REPO_ROOT/settings.json"
    [[ -f "$settings" ]] || { echo "render: нет $settings" >&2; return 1; }

    export settings_font settings_interfaceFontSizePt
    export settings_theme settings_mode settings_accent
    export settings_internalOutput settings_externalOutput
    settings_font="$(jq -r '.font // ""' "$settings")"
    settings_interfaceFontSizePt="$(jq -er \
        '.interfaceFontSizePt | select(type == "number" and . > 0)' \
        "$settings")" || {
        echo "render: interfaceFontSizePt должен быть положительным числом" >&2
        return 1
    }
    settings_theme="$(jq -r '.theme // ""' "$settings")"
    settings_mode="$(jq -r '.mode // ""' "$settings")"
    settings_accent="$(jq -r '.accent // ""' "$settings")"
    settings_internalOutput="$(jq -r '.display.internalOutput // ""' "$settings")"
    settings_externalOutput="$(jq -r '.display.externalOutput // ""' "$settings")"

    local theme_file="$REPO_ROOT/themes/${settings_theme}.json"
    [[ -f "$theme_file" ]] || { echo "render: нет темы $theme_file" >&2; return 1; }

    [[ -n "$settings_mode" ]] || {
        echo "render: в settings.json не задан mode — вариант темы '$settings_theme'" >&2
        return 1
    }

    # Канон уходит в jq параметрами: массив обязательных имён, объект
    # «необязательное имя → умолчание», массив допустимых акцентов и две части
    # правила ANSI-набора — порядок оттенков и чёрно-белые концы.
    local required_json defaults_json accents_json
    local ansi_hues_json ansi_mono_json
    required_json="$(render_names_json "${RENDER_REQUIRED_KEYS[@]}")"
    defaults_json="$(render_pairs_json "${RENDER_OPTIONAL_KEYS[@]}")"
    accents_json="$(render_names_json "${RENDER_ACCENT_KEYS[@]}")"
    ansi_hues_json="$(render_names_json "${RENDER_ANSI_HUES[@]}")"
    ansi_mono_json="$(render_pairs_json "${RENDER_ANSI_MONO[@]}")"

    local parsed
    parsed="$(jq -r \
        --arg theme "$settings_theme" \
        --arg mode "$settings_mode" \
        --arg accent "$settings_accent" \
        --argjson required "$required_json" \
        --argjson defaults "$defaults_json" \
        --argjson accentKeys "$accents_json" \
        --argjson ansiHues "$ansi_hues_json" \
        --argjson ansiMono "$ansi_mono_json" \
        "$RENDER_THEME_JQ" "$theme_file" 2>&1)" || {
        echo "render: не удалось разобрать $theme_file" >&2
        echo "$parsed" >&2
        return 1
    }

    # Разбор целиком собирается в массивы и только потом уходит в окружение:
    # неудачная загрузка не оставляет в нём ни одной theme_*.
    local kind name value polarity=""
    local -a names=() values=()
    while IFS=$'\t' read -r kind name value; do
        case "$kind" in
            ERR) echo "render: $name" >&2; return 1 ;;
            POL) polarity="$name" ;;
            R) names+=("theme_$name"); values+=("$value") ;;
        esac
    done <<<"$parsed"

    export "theme_polarity=$polarity"

    local i
    for i in "${!names[@]}"; do
        export "${names[$i]}=${values[$i]}"
    done
}

# Формы записи цвета. Значение хранится один раз — шесть hex-символов, — а
# конфиг получает нужную форму вызовом функции внутри `.in`-ресурса:
# `$(color_hash bgBase)`, `$(color_hypr_argb accent 0.8)`.
#
# Аргумент любой формы — каноническое имя (`bgBase`, `ansi0`) либо готовые
# шесть hex-символов. Имя читается из переменной `theme_<имя>`, поэтому формы
# работают после `render_load_settings`. Формам с альфа-каналом вторым
# аргументом даётся прозрачность — доля от 0 до 1; без неё цвет непрозрачен.
#
# Отказ формы виден: сообщение уходит на stderr, а `render_resource` доводит
# его до ненулевого выхода и не кладёт испорченный файл в ~/.config.

# Файл-протокол отказов. `render_resource` заводит его на время рендера:
# подстановка команды идёт в подоболочке, откуда код возврата в heredoc не
# попадает, а дописанная строка файла — попадает.
RENDER_COLOR_ERRORS=""

# render_color_fail <сообщение> — отказ формы цвета.
render_color_fail() {
    echo "render: $*" >&2
    if [[ -n "$RENDER_COLOR_ERRORS" ]]; then
        printf '%s\n' "$*" >>"$RENDER_COLOR_ERRORS"
    fi
    return 1
}

# render_color_units <прозрачность> — доля от 0 до 1 в тысячных долях.
# Дробь разбирается целочисленно, поэтому арифметики с плавающей точкой и
# внешнего счётчика не требуется.
render_color_units() {
    local alpha="$1" units=-1 frac
    if [[ "$alpha" =~ ^([0-9]*)(\.([0-9]+))?$ ]]; then
        frac="${BASH_REMATCH[3]}000"
        if [[ -n "${BASH_REMATCH[1]}${BASH_REMATCH[3]}" ]]; then
            units=$(( 10#0${BASH_REMATCH[1]} * 1000 + 10#${frac:0:3} ))
        fi
    fi
    if (( units < 0 || units > 1000 )); then
        render_color_fail "прозрачность '$alpha': ожидается доля от 0 до 1"
        return 1
    fi
    printf '%s' "$units"
}

# color_hex <имя-или-значение> — шесть hex-символов в нижнем регистре.
color_hex() {
    local arg="$1" var value
    if [[ -z "$arg" ]]; then
        render_color_fail "форма цвета вызвана без имени"
        return 1
    fi

    # Аргумент, похожий на готовое значение, берётся как есть; всё остальное —
    # имя канона.
    if [[ "$arg" =~ ^[0-9a-fA-F]{6}$ ]]; then
        printf '%s' "${arg,,}"
        return 0
    fi

    var="theme_$arg"
    if [[ ! -v "$var" ]]; then
        render_color_fail "цвет '$arg': имени нет в каноне темы"
        return 1
    fi
    value="${!var}"
    if [[ ! "$value" =~ ^[0-9a-f]{6}$ ]]; then
        render_color_fail "цвет '$arg': значение '$value' — не шесть hex-символов"
        return 1
    fi
    printf '%s' "$value"
}

# color_hash <имя-или-значение> — `#rrggbb`.
color_hash() {
    local hex
    hex="$(color_hex "$1")" || return 1
    printf '#%s' "$hex"
}

# color_rgb <имя-или-значение> — десятичный триплет `r,g,b`.
color_rgb() {
    local hex
    hex="$(color_hex "$1")" || return 1
    printf '%d,%d,%d' "0x${hex:0:2}" "0x${hex:2:2}" "0x${hex:4:2}"
}

# color_rgba <имя-или-значение> [прозрачность] — `rgba(r,g,b,a)` для CSS.
color_rgba() {
    local alpha="${2:-1}" hex
    hex="$(color_hex "$1")" || return 1
    render_color_units "$alpha" >/dev/null || return 1
    printf 'rgba(%d,%d,%d,%s)' \
        "0x${hex:0:2}" "0x${hex:2:2}" "0x${hex:4:2}" "$alpha"
}

# color_hypr_rgba <имя-или-значение> [прозрачность] — `rgba(rrggbbaa)` Hyprland.
color_hypr_rgba() {
    local hex units
    hex="$(color_hex "$1")" || return 1
    units="$(render_color_units "${2:-1}")" || return 1
    printf 'rgba(%s%02x)' "$hex" "$(( (units * 255 + 500) / 1000 ))"
}

# color_hypr_argb <имя-или-значение> [прозрачность] — `0xaarrggbb` Hyprland.
color_hypr_argb() {
    local hex units
    hex="$(color_hex "$1")" || return 1
    units="$(render_color_units "${2:-1}")" || return 1
    printf '0x%02x%s' "$(( (units * 255 + 500) / 1000 ))" "$hex"
}

# Поиск ближайшего цвета палитры xterm-256. Область поиска — индексы 16–255:
# куб 6×6×6 на уровнях 0 95 135 175 215 255 (16–231) и двадцать четыре серые
# ступени 8 + 10·n (232–255). Первые шестнадцать индексов задаёт сама тема
# через ANSI-набор, поэтому среди них не ищется.
#
# Близость меряется расстоянием в OKLab: разница в нём отвечает разнице,
# которую видит глаз, тогда как расстояние в sRGB завышает вес зелёного.
# Перевод sRGB → линейный RGB → OKLab и перебор палитры укладываются в
# арифметику awk, поэтому установке не нужны ни python, ни утяжелённая
# jq-программа. Равные расстояния разрешаются в пользу меньшего индекса.
IFS= read -r -d '' RENDER_XTERM_AWK <<'RENDER_AWK' || :
function linear(c,   v) {
    v = c / 255
    return v <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055) ^ 2.4
}
function cbrt(x) { return x <= 0 ? 0 : exp(log(x) / 3) }
function oklab(r, g, b, out,   R, G, B, l, m, s) {
    R = linear(r); G = linear(g); B = linear(b)
    l = cbrt(0.4122214708 * R + 0.5363325363 * G + 0.0514459929 * B)
    m = cbrt(0.2119034982 * R + 0.6806995451 * G + 0.1073969566 * B)
    s = cbrt(0.0883024619 * R + 0.2817188376 * G + 0.6299787005 * B)
    out[1] = 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s
    out[2] = 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s
    out[3] = 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s
}
BEGIN {
    split("0 95 135 175 215 255", level, " ")
    n = 0
    for (r = 1; r <= 6; r++)
        for (g = 1; g <= 6; g++)
            for (b = 1; b <= 6; b++) {
                idx[++n] = 16 + 36 * (r - 1) + 6 * (g - 1) + (b - 1)
                cr[n] = level[r]; cg[n] = level[g]; cb[n] = level[b]
            }
    for (k = 0; k < 24; k++) {
        v = 8 + 10 * k
        idx[++n] = 232 + k
        cr[n] = v; cg[n] = v; cb[n] = v
    }

    oklab(R, G, B, want)
    best = -1
    for (i = 1; i <= n; i++) {
        oklab(cr[i], cg[i], cb[i], have)
        d = 0
        for (j = 1; j <= 3; j++) { e = want[j] - have[j]; d += e * e }
        if (best < 0 || d < best) { best = d; pick = idx[i] }
    }
    print pick
}
RENDER_AWK

# color_xterm256 <имя-или-значение> — индекс палитры терминала, 16–255.
color_xterm256() {
    local hex
    hex="$(color_hex "$1")" || return 1
    command -v awk >/dev/null || {
        render_color_fail "цвет '$1': индекс xterm-256 требует awk"
        return 1
    }
    awk -v R="$(( 0x${hex:0:2} ))" \
        -v G="$(( 0x${hex:2:2} ))" \
        -v B="$(( 0x${hex:4:2} ))" \
        "$RENDER_XTERM_AWK"
}

# render_new_temp <dest> — временный файл рядом с назначением, права по umask.
# mktemp даёт файл 0600, поэтому права восстанавливаются по umask, как у
# обычного перенаправления.
render_new_temp() {
    local dest="$1" tmp
    tmp="$(mktemp "$dest.XXXXXX")" || return 1
    chmod "$(printf '%o' "$(( 0666 & ~0$(umask) ))")" "$tmp" || {
        rm -f "$tmp"
        return 1
    }
    printf '%s' "$tmp"
}

# render_file <src> <abs-dest> — доставляет файл по произвольному пути.
#   src      — путь к ресурсу; `*.in` рендерится heredoc'ом, иначе копируется.
#   abs-dest — полный путь назначения.
# Модуль зовёт эту форму, когда выходит за пределы ~/.config: системный
# каталог, временная сборка темы. Доставка внутрь ~/.config описывается
# `resources[]` в module.json и идёт через `render_resource`.
render_file() {
    local src="$1" dest="$2"
    [[ -f "$src" ]] || { echo "render: нет ресурса $src" >&2; return 1; }
    [[ -n "$dest" ]] || { echo "render: ресурс $src без пути назначения" >&2; return 1; }

    mkdir -p "$(dirname "$dest")"

    if [[ "$src" == *.in ]]; then
        # Рендер идёт во временный файл рядом с назначением и переносится на
        # место целиком: отказ формы цвета не оставляет по назначению конфига с
        # пустой подстановкой.
        local tmp
        tmp="$(render_new_temp "$dest")" || return 1

        RENDER_COLOR_ERRORS="$(mktemp)" || { rm -f "$tmp"; return 1; }

        # heredoc подставляет env-переменные (settings_*, theme_*) в тело шаблона.
        # Двойное раскрытие требует eval: содержимое файла встраивается в строку,
        # затем heredoc раскрывает переменные. Источник — доверенный ресурс репозитория.
        #
        # Подстановка объявляется одной записью — `$(…)`, — поэтому обратная
        # кавычка тела экранируется и доходит до назначения символом. Иначе
        # обратные кавычки комментария, которыми ресурс называет соседний файл
        # или ключ, исполнялись бы как команда, а на их месте оставалась пустота.
        local body
        body="$(<"$src")"
        body="${body//\`/\\\`}"

        local status=0
        eval "cat <<RENDER_EOF > \"\$tmp\"
$body
RENDER_EOF" || status=1

        # Формы цвета вызываются подстановкой команды, и её код возврата
        # heredoc теряет, поэтому об отказе судим по файлу-протоколу.
        if [[ -s "$RENDER_COLOR_ERRORS" ]]; then
            echo "render: ресурс $src не отрендерен: отказ формы цвета" >&2
            status=1
        fi
        rm -f "$RENDER_COLOR_ERRORS"
        RENDER_COLOR_ERRORS=""

        if (( status != 0 )); then
            rm -f "$tmp"
            return 1
        fi
        mv -f "$tmp" "$dest"
    else
        cp -f "$src" "$dest"
    fi
}

# render_resource <src> <dest-rel> — доставляет ресурс модуля в ~/.config.
#   dest-rel — путь назначения относительно XDG_CONFIG_HOME.
render_resource() {
    render_file "$1" "$XDG_CONFIG_HOME/$2"
}

# Расширения подобранных обоев в порядке перебора. Правило именования файлов
# в `wallpapers/` описано в `wallpapers/README.md`.
RENDER_WALLPAPER_EXTENSIONS=(png jpg jpeg)

# Размер заливки. Подобранное изображение приходит со своим размером и
# генератором не трогается.
RENDER_WALLPAPER_SIZE=1920x1200

# render_wallpaper <abs-dest> — кладёт по указанному пути фон активной темы:
# подобранное под пару `theme` + `mode` изображение либо ровную заливку
# `bgBase`. Назначение задаёт вызывающий модуль, поэтому подмена заливки
# подобранным файлом не требует правок у потребителей фона.
render_wallpaper() {
    local dest="$1"
    [[ -n "$dest" ]] || { echo "render: render_wallpaper вызван без пути назначения" >&2; return 1; }

    local stem ext src
    for stem in "$settings_theme-$settings_mode" "$settings_theme"; do
        for ext in "${RENDER_WALLPAPER_EXTENSIONS[@]}"; do
            src="$REPO_ROOT/wallpapers/$stem.$ext"
            [[ -f "$src" ]] && { render_file "$src" "$dest"; return; }
        done
    done

    command -v magick >/dev/null || {
        echo "render: под тему '$settings_theme' ($settings_mode) обои не подобраны," \
             "а заливка требует imagemagick" >&2
        return 1
    }

    local color tmp
    color="$(color_hash bgBase)" || return 1

    mkdir -p "$(dirname "$dest")"
    tmp="$(render_new_temp "$dest")" || return 1
    # Формат задаётся явно: имя временного файла оканчивается случайным
    # суффиксом, и по нему magick формат не выведет.
    if ! magick -size "$RENDER_WALLPAPER_SIZE" xc:"$color" "png24:$tmp"; then
        rm -f "$tmp"
        return 1
    fi
    mv -f "$tmp" "$dest"
}
