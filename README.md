# dotfiles

Документация и конфигурация для персональной рабочей станции на Arch Linux и Hyprland. Управление конфигурациями выполняется через **Chezmoi**, а автоматизация установки и обслуживания — через Bash-скрипты.

## Структура репозитория

```text
dot_config/    конфигурации для Chezmoi (разворачиваются в ~/.config)
scripts/       Bash-скрипты установки, обновления и развёртывания по фазам
docs/          документация, инструкции по эксплуатации и архитектурные решения (ADR)
AGENTS.md      протокол работы и правила AI-агента
PLAN.md        план настройки рабочей станции и статус фаз
```

## Развёртывание и использование

1. **Подготовка системы:**
   ```bash
   ./scripts/bootstrap.sh
   ```

2. **Инициализация Chezmoi:**
   ```bash
   ./scripts/init-chezmoi.sh
   ```

3. **Применение конфигурации dotfiles:**
   ```bash
   ./scripts/apply.sh
   # или непосредственно chezmoi apply
   ```

4. **Установка компонентов по фазам:**
   ```bash
   ./scripts/install-phase3.sh    # Сессия Hyprland, Foot, Fish, Polkit
   ./scripts/install-phase4.sh    # Desktop Shell (Waybar, Mako, Fuzzel, Hyprpaper, Hyprlock, Hypridle)
   ./scripts/install-phase5.sh    # CLI утилиты, шрифты, Neovim
   ./scripts/install-phase6.sh    # GUI приложения (Google Chrome, Telegram, Thunar, File Roller)
   ./scripts/install-dev-tools.sh # Среды разработки (Docker, Python, Node.js, Go, Rust, PHP)
   ```

## Безопасность и автоматизация

- **Идемпотентность:** скрипты в `scripts/` безопасны для повторного запуска.
- **Контроль изменений:** любые действия над живой системой вызывают подтверждение пользователя.
- **Управление пакетами:** обновление пакетов выполняется скриптом `./scripts/update-packages.sh`.

