# Подсветка оболочки. Файл сортируется после `conf.d/fish_frozen_theme.fish`,
# который оставила миграция fish 4.3 с палитрой Solarized: побеждает последний
# `set --global`, поэтому чужие значения переопределяются, а чужой файл остаётся
# нетронутым.
#
# Цвет объявляется именем ANSI, а не хексом: оболочка получает палитру из
# терминала, то есть из группы `[ansi]` активной темы, и смена темы доходит сюда
# без единой правки. Яркий ряд в fish называется префиксом `br`.

set -g fish_color_command brwhite
set -g fish_color_param white
set -g fish_color_quote green
set -g fish_color_error red
set -g fish_color_comment brblack
set -g fish_color_autosuggestion brblack
set -g fish_color_redirection brcyan
set -g fish_color_operator brcyan
set -g fish_color_end brcyan
set -g fish_color_escape brcyan
set -g fish_color_cwd green
set -g fish_color_cwd_root red

# Пейджер завершений: сама подпись читается как параметр, описание — как
# комментарий рядом с ней.
set -g fish_pager_color_completion white
set -g fish_pager_color_description brblack
