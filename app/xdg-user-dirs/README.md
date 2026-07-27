# xdg-user-dirs

Управление стандартными директориями пользователя (Desktop, Downloads, Documents, Music, Pictures, Videos и др.).

Модуль устанавливает пакет `xdg-user-dirs` и включает systemd user-юнит `xdg-user-dirs.service`, который при каждом входе в систему проверяет наличие этих директорий и их локализацию, обновляя конфигурационные файлы `~/.config/user-dirs.dirs` и `~/.config/user-dirs.locale`.

Собственных конфигурационных файлов в dotfiles модуль не требует, полагаясь на работу сервиса по умолчанию.
