# План настройки рабочей станции (Arch Linux + Hyprland)

Этот файл содержит пошаговый план настройки системы с использованием **Chezmoi** и вспомогательных Bash-скриптов.

## Фаза 1: Базовая подготовка (Bootstrap)
- [x] Настроить `pacman.conf` (ParallelDownloads, ILoveCandy, Color).
- [x] Установить AUR-helper (`paru` или `yay`).
- [x] Создать структуру директорий (`~/.config`, `~/.local/bin`, `~/projects`, `~/.local/share`).
- [x] Подготовить bash-скрипт `scripts/bootstrap.sh` для автоматизации этого шага.

## Фаза 2: Инфраструктура Chezmoi
- [x] Установить `chezmoi`.
- [x] Инициализировать репозиторий dotfiles через chezmoi (`chezmoi init`).
- [x] Добавить конфигурацию `.chezmoi.toml.tmpl` (настройки, секреты).
- [x] Написать bash-скрипты помощники для агента (`scripts/apply.sh`, `scripts/update-packages.sh`).

## Фаза 3: Базовая сессия Wayland (Hyprland)
- [x] **Compositor:** Установить и настроить Hyprland (базовые правила, мониторы, устройства ввода).
- [x] **Сессия:** Настроить UWSM для запуска Hyprland.
- [x] **Порталы:** Установить `xdg-desktop-portal-hyprland` и `xdg-desktop-portal-gtk`.
- [x] **Службы:** Настроить polkit (`hyprpolkitagent`) и secret service/keyring.
- [x] **Терминал:** Установить и базово настроить `foot`.
- [x] **Shell:** Настроить `fish` (основной shell) и переменные окружения.
- [x] Добавить все конфиги этой фазы в Chezmoi.

## Фаза 4: Окружение и Desktop Shell (UI/UX)
- [x] **Оформление:** Применить тему Gruvbox (GTK 3/4, Qt, иконки, курсор).
- [x] **Статус-бар:** Настроить `waybar` (модули: сеть, батарея, звук, часы, воркспейсы).
- [x] **Уведомления:** Настроить `mako`.
- [x] **Лаунчер:** Настроить `fuzzel` (поиск приложений, power menu).
- [x] **Обои:** Настроить `hyprpaper`.
- [x] **Экран блокировки и сон:** Настроить `hyprlock` и `hypridle`.
- [x] **Буфер обмена:** Установить `wl-clipboard` + `cliphist`.
- [x] **Скриншоты:** Установить `grim` + `slurp` + `swappy`.
- [x] **SDDM тема (опционально):** Тема Gruvbox на базе catppuccin/sddm (`sudo ./scripts/setup-sddm.sh`).
- [x] Управление звуком, сетью и Bluetooth (настройка виджетов/скриптов для Waybar).
- [x] Добавить все конфиги этой фазы в Chezmoi.

## Фаза 5: Рабочее окружение (Workbench)
- [x] **Шрифты:** Установить JetBrainsMono Nerd Font.
- [x] **Git:** Настроить конфиг, алиасы, credential helper.
- [x] **CLI утилиты:** Установить `ripgrep`, `fd`, `fzf`, `jq`, утилиты мониторинга.
- [x] **Редактор:** Установить и настроить Neovim (плагины, LSP, Treesitter).
- [x] Добавить все конфиги этой фазы в Chezmoi.

## Фаза 6: Повседневные приложения (GUI)
- [x] **Браузер:** Установить Google Chrome (с поддержкой Wayland флагов).
- [x] **Мессенджер:** Установить Telegram Desktop.
- [x] **Файловый менеджер:** Установить Thunar (с `gvfs`, `thunar-archive-plugin`).
- [x] **Архиватор:** Установить File Roller.
- [x] **Медиа:** Настроить просмотр PDF, изображений и видео (через PipeWire).
- [x] Настроить ассоциации файлов (MIME defaults) и XDG user dirs.
- [x] Добавить конфиги приложений в Chezmoi.

## Фаза 7: Окружения разработки (Development Profiles)
- [x] **Docker:** Установить Docker Engine, Compose, Buildx.
- [x] **Python:** Установить `uv`, настроить Python LSP.
- [x] **JavaScript/TypeScript:** Установить пакетные менеджеры, настроить LSP.
- [x] **Go:** Установить toolchain, `gopls`.
- [x] **Rust:** Установить toolchain, `rust-analyzer`.
- [x] **PHP:** Установить Composer, LSP.
- [x] Добавить конфиги сред разработки в Chezmoi.
