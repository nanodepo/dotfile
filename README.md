# dotfiles

Документация и конфигурация для персональной рабочей станции на Arch Linux и Hyprland. Управление конфигурациями выполняется через **Chezmoi**, а автоматизация установки и обслуживания — через утилиту `./scripts/workstation`.

## Структура репозитория

```text
dot_config/    конфигурации для Chezmoi (разворачиваются в ~/.config)
scripts/       Bash-скрипты установки, обновления и утилита workstation
sddm/          тема SDDM Gruvbox и графические ресурсы дисплейного менеджера
docs/          документация, инструкции по эксплуатации и архитектурные решения (ADR)
AGENTS.md      протокол работы и правила AI-агента
PLAN.md        план настройки рабочей станции и статус фаз
```

## Установка на новом устройстве

Пошаговое развёртывание системы на чистую Arch Linux:

1. **Подготовка окружения:**
   ```bash
   sudo pacman -S --needed git chezmoi
   ```

2. **Клонирование репозитория:**
   ```bash
   chezmoi init https://github.com/<username>/dotfiles.git
   cd ~/.local/share/chezmoi
   ```
   *(Или обычный `git clone <url-репозитория> dotfiles && cd dotfiles`)*

3. **Предпросмотр изменений (опционально):**
   ```bash
   ./scripts/workstation plan      # Базовая система (пакеты, post-install, SDDM tema, Chezmoi)
   ./scripts/workstation plan dev  # База + среды разработки
   ```

4. **Развёртывание системы:**
   ```bash
   ./scripts/workstation apply     # Базовая система (Hyprland, Waybar, SDDM Gruvbox, CLI/GUI)
   ./scripts/workstation apply dev # (Опционально) Среды разработки (Docker, Node, Python, Rust, Go)
   ```
   *Во время выполнения `apply` автоматически устанавливаются пакеты SDDM (`sddm`, `qt6-svg`, `qt6-declarative`), настраивается тема `gruvbox-sddm` и включается `sddm.service`.*

5. **Диагностика состояния:**
   ```bash
   ./scripts/workstation doctor
   ```

6. **Перезагрузка:**
   ```bash
   sudo reboot
   ```

## Команды управления (`workstation`)

Утилита `./scripts/workstation` предоставляет единый CLI для управления системой:

- `workstation plan [dev]` — показать планируемые изменения без их применения
- `workstation apply [dev]` — применить конфигурацию, установить пакеты и настроить SDDM
- `workstation update` — выполнить поэтапное обновление системы
- `workstation doctor` — запустить полную диагностику рабочей станции (включая статус SDDM)

## Безопасность и автоматизация

- **Идемпотентность:** скрипты и утилиты безопасны для повторного запуска.
- **Контроль изменений:** любые действия над живой системой запрашивают подтверждение пользователя.



