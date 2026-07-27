# PROJECT

Конфигурация персональной рабочей станции на Arch Linux и Hyprland. Репозиторий
собран из самодостаточных модулей `app/<module>/`, которые разворачивают конфиги
рендерингом или копированием в реальный `~/.config` (симлинков нет).

## Стек

- Bash (`set -euo pipefail`) — корневой драйвер `install`, движки `lib/module.sh`
  и `lib/render.sh`, `install.sh` каждого модуля.
- `jq` — единственная обязательная внешняя зависимость движка: чтение
  `settings.json`, `themes/<family>.json` и `app/<module>/module.json`.
- Shell heredoc вместо шаблонизатора: ресурсы `*.in` подставляют переменные
  окружения `settings_*` / `theme_*`, прочие файлы копируются как есть.
- Целевая платформа — Arch Linux: `pacman` для официальных пакетов, `paru` или
  `yay` для AUR, `systemctl` (`--user` и системный) для юнитов.
- `imagemagick` — только для генерации ровной заливки, когда обои под активную
  пару `theme` + `mode` не подобраны.
- `shellcheck` — локальный статический анализ shell-файлов; входит в
  `base-system` и не нужен движку установки.

## Команды

| Действие | Команда |
| --- | --- |
| Полная установка всех включённых модулей | `./install` |
| Только конфигурация, без пакетов и system-юнитов | `./install --config` |
| Ограничить набор модулей | `./install [--config] <модуль> ...` |
| Список доступных модулей | `./install --help` |
| Запуск одного модуля напрямую | `app/<module>/install.sh [--config]` |
| Проверка репозитория без применения | `./check` |

- Сборки нет: артефакт установки — файлы в `~/.config` и включённые юниты.
- `./check` выполняет `bash -n`, ShellCheck, проверку JSON, манифестов,
  ресурсов, вариантов тем и внутренних Markdown-ссылок. Поведенческих тестов
  и CI нет.
- Команды `install` и `app/<module>/install.sh` меняют живую систему: ставят
  пакеты через `sudo pacman`, включают юниты, перезаписывают файлы в
  `~/.config`. `./check` работает только на чтение.

## Данные и окружение

- `settings.json` — системная база: `font`, `theme`, `mode`, `accent`,
  `display.internalOutput` / `display.externalOutput`, список включённых
  `modules`.
- `themes/<family>.json` — семейства оформления: `gruvbox`, `solarized`,
  `dracula`, `nord`, `catppuccin`. Слои `palette` и `roles` разыменовываются в
  канон; наружу выходят только канонические имена.
- `wallpapers/` — растровый фон по активной паре `theme` + `mode`; порядок
  поиска `<theme>-<mode>` → `<theme>` → заливка `bgBase`.
- Переменные окружения для шаблонов: `settings_font`, `settings_theme`,
  `settings_mode`, `settings_accent`, `settings_interfaceFontSizePt`,
  `settings_internalOutput`, `settings_externalOutput`, `theme_polarity`,
  `theme_<каноническое имя>`, `theme_ansi0`…`theme_ansi15`.
- Доставка идёт в реальный `~/.config` с явным `XDG_CONFIG_HOME`. Внешних
  сервисов, `.env`-файлов и секретов репозиторий не использует.

## Модули

- `app/<module>/` состоит из `README.md`, `module.json`, `install.sh`,
  `resources/`; образец — `app/_template/`.
- `module.json` хранит общий контракт движка; необязательный непустой `flags`
  хранит параметры, которые читает только собственный `install.sh` модуля.
- Все 49 модулей репозитория (кроме `_template`) подключают `lib/module.sh` и
  проходят предварительную проверку совместимости с `--config` в драйвере.
- Этапы движка в порядке вызова: `module_init` → `module_packages` →
  `module_render` → `module_units` → `module_reload` (хук
  `app/<module>/reload.sh`, если он есть).
- Формы доставки: `render_resource <src> <rel>` в `$XDG_CONFIG_HOME/<rel>`,
  `render_file <src> <abs>` по произвольному пути, `render_wallpaper <abs>` для
  фона активного оформления.
- Контракт модуля целиком описан в `docs/modules/authoring.md`.
