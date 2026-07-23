# Каталог компонентов рабочей станции

Каталог описывает состав рабочей станции на Arch Linux и Hyprland, сгруппированный по функциональным направлениям и соответствующим фазам установки.

## Разделы и функциональные направления

| Страница | Описание стека | Скрипт установки |
|---|---|---|
| [Foundation](foundation.md) | Базовая ОС, pacman, AUR helper, Polkit, PipeWire | `./scripts/bootstrap.sh`, `./scripts/install-phase3.sh` |
| [Session](session.md) | Композитор Hyprland, UWSM, XDG Desktop Portals | `./scripts/install-phase3.sh` |
| [Desktop shell](desktop-shell.md) | Waybar, Mako, Fuzzel, Hyprpaper, Hyprlock, Hypridle | `./scripts/install-phase4.sh` |
| [Desktop integration](desktop-integration.md) | Тема Gruvbox, утилиты скриншотов, буфер обмена | `./scripts/install-phase4.sh` |
| [Workbench](workbench.md) | Шрифты, терминал Foot, Fish shell, CLI утилиты, Neovim | `./scripts/install-phase5.sh` |
| [Applications](applications.md) | Google Chrome, Telegram Desktop, Thunar, File Roller | `./scripts/install-phase6.sh` |
| [Development](development.md) | Docker, Python (uv), Node.js, Go, Rust, PHP | `./scripts/install-dev-tools.sh` |
| [Operations](operations.md) | Обслуживание, обновление и решение проблем | `./scripts/update-packages.sh` |

## Принципы конфигураций компонентов

- Конфигурации всех компонентов находятся в директории `dot_config/` и управляются через **Chezmoi**.
- Установка пакетов и первоначальная настройка автоматизированы соответствующими Bash-скриптами в `scripts/`.
- Каждая фаза полностью идемпотентна и поддерживает повторный запуск.

