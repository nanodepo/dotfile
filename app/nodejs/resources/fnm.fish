# Инициализация fnm для Fish shell (идемпотентно)
if type -q fnm
    fnm env --use-on-cd --shell fish | source
end
