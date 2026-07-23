# Интерактивная часть оболочки: хук, приветствие и алиасы.
#
# `PATH` задается в `conf.d/path.fish`.


if status is-interactive
    direnv hook fish | source
end

# Баннер приветствия — скрипт модуля. `$__fish_config_dir` — целевой каталог
# самой оболочки, поэтому путь одинаково верен в `$HOME` и в песочнице.
function fish_greeting
    $__fish_config_dir/scripts/motd.py
end

alias ls "ls -lah"
alias c "clear"
alias matrix "cmatrix -ab -u 10 -C cyan"
