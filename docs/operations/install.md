# Установка рабочей станции

Установка превращает чистую Arch Linux в готовую рабочую станцию последовательным запуском Bash-скриптов и применением dotfiles через **Chezmoi**.

## Операционный процесс

Каждый шаг установки выполняется идемпотентно с предварительным подтверждением пользователя:

1. **Discover & Plan:** Агент или пользователь проверяют требования и скрипты фазы.
2. **Confirm:** Пользователь дает подтверждение на изменение системы и запуск установки.
3. **Apply:** Запускается соответствующий скрипт фазы и Chezmoi.
4. **Verify:** Выполняется проверка работоспособности установленных сервисов и программ.

## Этапы установки

### 1. Подготовка (Bootstrap)
Подготовка Arch Linux (настройка pacman, установка AUR helper `yay`/`paru`, создание директорий):
```bash
./scripts/bootstrap.sh
```

### 2. Инициализация Chezmoi
Инициализация хранилища dotfiles:
```bash
./scripts/init-chezmoi.sh
./scripts/apply.sh
```

### 3. Сессия Hyprland и Wayland (Фаза 3)
Установка композитора Hyprland, UWSM, Polkit, XDG Desktop Portals, терминала Foot и Fish shell:
```bash
./scripts/install-phase3.sh
```

### 4. Desktop Shell и оформление (Фаза 4)
Установка Waybar, Mako, Fuzzel, Hyprpaper, Hyprlock, Hypridle, темы Gruvbox, утилит скриншотов и буфера обмена:
```bash
./scripts/install-phase4.sh
```

### 5. Workbench и CLI (Фаза 5)
Установка шрифта JetBrainsMono Nerd Font, Neovim, Git и CLI утилит (`ripgrep`, `fd`, `fzf`, `jq`):
```bash
./scripts/install-phase5.sh
```

### 6. GUI приложения (Фаза 6)
Установка Google Chrome, Telegram Desktop, Thunar, File Roller и настроек MIME-ассоциаций:
```bash
./scripts/install-phase6.sh
```

### 7. Среды разработки (Фаза 7)
Установка Docker, Python (uv), Node.js, Go, Rust, PHP:
```bash
./scripts/install-dev-tools.sh
```

## Безопасность и проверка

- Все установки пакетов производятся через штатные пакетные менеджеры `pacman` и `yay`/`paru`.
- Скрипты идемпотентны — безопасны при повторном запуске.
- Проверка синтаксиса скриптов выполняется через `bash -n scripts/*.sh`.

