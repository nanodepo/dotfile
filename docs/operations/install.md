# Установка рабочей станции

Установка превращает чистую Arch Linux в готовую рабочую станцию с помощью единой утилиты **`./scripts/workstation`** и применения dotfiles через **Chezmoi**.

## Операционный процесс

Каждый шаг развёртывания выполняется идемпотентно с предварительным подтверждением пользователя:

1. **Discover & Plan:** Просмотр планируемых изменений (`./scripts/workstation plan [dev]`).
2. **Confirm:** Пользователь даёт подтверждение на выполнение установки.
3. **Apply:** Запускается применение конфигураций, установка официальных и AUR-пакетов, а также системных post-install действий (`./scripts/workstation apply [dev]`).
4. **Verify:** Выполняется комплексная диагностика рабочей станции (`./scripts/workstation doctor`).

## Этапы установки через workstation CLI

### 1. Подготовка и клонирование
На чистой Arch Linux установите `git` и `chezmoi`, затем инициализируйте репозиторий:
```bash
sudo pacman -S --needed git chezmoi
chezmoi init https://github.com/<username>/dotfiles.git
cd ~/.local/share/chezmoi
```

### 2. Оценка плана изменений
```bash
./scripts/workstation plan      # Базовый состав системы (Hyprland, SDDM, Waybar, CLI/GUI)
./scripts/workstation plan dev  # Базовый состав + среды разработки
```

### 3. Автоматическое развёртывание
```bash
./scripts/workstation apply     # Базовый бандл
./scripts/workstation apply dev # (Опционально) Инструменты разработки (Docker, Node, Python, Rust, Go)
```

В ходе выполнения `apply`:
- Устанавливаются официальные пакеты (включая `sddm`, `qt6-svg`, `qt6-declarative`).
- Устанавливаются AUR-пакеты (`google-chrome`, `eww`).
- Автоматически настраивается **SDDM** с темой `gruvbox-sddm` (вызовом `sudo ./scripts/setup-sddm.sh`).
- Разворачиваются dot-файлы Chezmoi и включаются необходимые systemd-сервисы.

### 4. Проверка состояния рабочей станции
```bash
./scripts/workstation doctor
```
Инструмент проводит автоматические проверки корректности установки, включая статус дисплейного менеджера SDDM, наличие темы `gruvbox-sddm`, конфигурацию `/etc/sddm.conf.d/theme.conf` и статус сервиса `sddm.service`.

## Безопасность и проверка

- Все установки пакетов производятся через штатные пакетные менеджеры `pacman` и `yay`/`paru`.
- Скрипты идемпотентны — безопасны при повторном запуске.
- Проверка синтаксиса скриптов выполняется через `bash -n scripts/workstation`.


