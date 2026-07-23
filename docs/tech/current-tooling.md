# Текущее состояние автоматизации

Эта страница описывает фактически доступные исполнимые скрипты автоматизации репозитория в `scripts/`.

## Доступные скрипты

| Скрипт | Назначение |
|---|---|
| `scripts/bootstrap.sh` | Настройка pacman, установка AUR helper (yay/paru), создание базовых директорий |
| `scripts/init-chezmoi.sh` | Инициализация Chezmoi для управления dotfiles |
| `scripts/apply.sh` | Применение текущих конфигураций через `chezmoi apply` |
| `scripts/update-packages.sh` | Обновление системных и AUR пакетов |
| `scripts/install-phase3.sh` | Установка базовой сессии Hyprland, Foot, Fish, Polkit |
| `scripts/install-phase4.sh` | Установка Desktop Shell (Waybar, Mako, Fuzzel, Hyprpaper, Hyprlock, Hypridle) |
| `scripts/install-phase5.sh` | Установка CLI утилит, шрифтов и Neovim |
| `scripts/install-phase6.sh` | Установка GUI приложений (Google Chrome, Telegram, Thunar, File Roller) |
| `scripts/install-dev-tools.sh` | Установка инструментария разработки (Docker, Python, Node.js, Go, Rust, PHP) |

## Проверка кода скриптов

- `bash -n scripts/*.sh` для синтаксической проверки Bash-скриптов;
- `chezmoi doctor` для проверки корректности настроек Chezmoi;
- `chezmoi diff` для просмотра изменений перед применением dotfiles.

