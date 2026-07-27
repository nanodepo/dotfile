# Интерактивная часть оболочки: хук, приветствие и алиасы.
#
# `PATH` задается в `conf.d/path.fish`.


if status is-interactive
    direnv hook fish | source
    zoxide init fish | source
end

# Баннер приветствия. Состав и раскладку задаёт `fastfetch/config.jsonc` —
# ресурс этого же модуля.
function fish_greeting
    fastfetch
end

alias ls "eza -la --icons --group-directories-first"
alias ll "eza -la --icons --group-directories-first"
alias cat "bat"
alias c "clear"
alias matrix "cmatrix -ab -u 10 -C cyan"

# Настройки для patrickf1/fzf.fish
set -g fzf_fd_opts --hidden --exclude=.git
