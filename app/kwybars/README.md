# kwybars

Фоновый аудио-визуализатор для Wayland, рисующий спектр воспроизводимого звука поверх рабочего стола (слой `background` через `wlr-layer-shell`).

## Что разворачивает

- Пакет `kwybars-bin` (AUR) — включает бинарник `kwybars` и user-юнит `/usr/lib/systemd/user/kwybars.service`.
- Конфигурация `~/.config/kwybars/config.toml` из шаблона `resources/config.toml.in`.
- Включение user-юнита `kwybars.service` (привязан к `graphical-session.target`).

## Связи

- Захватывает системный звук через PipeWire (модуль `audio`).
- Цвета градиента полос (`accent` и `fgMuted`) берутся из активной темы и акцента `settings.json`.
- В версиях `>= 0.3.0` используется единый процесс и юнит `kwybars.service` (вместо прежних `kwybars-daemon` / `kwybars-overlay`).

## Ссылки

- Репозиторий: https://github.com/naurissteins/Kwybars
- Диагностика: `kwybars doctor`, `kwybars validate-config`
