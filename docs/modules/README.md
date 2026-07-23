# Каталог компонентов рабочей станции

Каталог описывает состав рабочей станции на Arch Linux и Hyprland, сгруппированный по функциональным направлениям.

## Разделы и функциональные направления

| Страница | Описание стека | Команда управления |
|---|---|---|
| [Foundation](foundation.md) | Базовая ОС, pacman, AUR helper, Polkit, PipeWire | `./scripts/workstation apply` |
| [Session](session.md) | Композитор Hyprland, UWSM, XDG Desktop Portals, SDDM | `./scripts/workstation apply` |
| [Desktop shell](desktop-shell.md) | Waybar, Mako, Fuzzel, Hyprpaper, Hyprlock, Hypridle | `./scripts/workstation apply` |
| [Desktop integration](desktop-integration.md) | Тема Gruvbox, утилиты скриншотов, буфер обмена | `./scripts/workstation apply` |
| [Workbench](workbench.md) | Шрифты, терминал Foot, Fish shell, CLI утилиты, Neovim | `./scripts/workstation apply` |
| [Applications](applications.md) | Google Chrome, Telegram Desktop, Thunar, File Roller | `./scripts/workstation apply` |
| [Development](development.md) | Docker, Python (uv), Node.js, Go, Rust, PHP | `./scripts/workstation apply dev` |
| [Operations](operations.md) | Обслуживание, обновление и решение проблем | `./scripts/workstation update` |

## Принципы конфигураций компонентов

- Конфигурации всех компонентов находятся в директории `dot_config/` и управляются через **Chezmoi**.
- Установка пакетов и настройка автоматизированы единой CLI-утилитой `./scripts/workstation`.
- Выполнение всех операций идемпотентно и безопасно для повторного запуска.


