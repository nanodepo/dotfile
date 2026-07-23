# Foundation

Foundation даёт агенту устойчивую базу, на которой можно продолжить раскатку и восстановление. Область не включает прикладные программы и языковые тулчейны.

## Целевые модули

| Модуль | Возможности | Провайдер | Этап | Статус |
|---|---|---|---|---|
| Base system | `package-management`, `time-sync`, `locale` | pacman, systemd | `bootstrap` | `planned` |
| Network | `network-connectivity` | NetworkManager + iwd; controls отдельным integration module | `bootstrap` | `planned` |
| Audio | `desktop-audio` | PipeWire + WirePlumber; controls через `wpctl` | `session` | `planned` |
| Bluetooth | `bluetooth-stack` | BlueZ только при controller/profile | `workstation` | `planned` |
| Power | `power-profile-backend` | power-profiles-daemon только для laptop | `workstation` | `planned` |
| Memory | `compressed-swap` | zram через systemd | `bootstrap` | `planned` |
| Hardware | `hardware-support` | `linux`, `linux-lts`, hardware firmware, обнаруживаемый microcode | `bootstrap` | `planned` |
| Policy | `bounded-logs`, `bounded-cache` | journald и пакетная политика | `workstation` | `planned` |

## Выбор и зависимости

pacman остаётся первичным источником пакетов Arch. NetworkManager даёт единый
управляемый интерфейс для проводной и беспроводной сети; iwd служит Wi-Fi
backend. PipeWire и WirePlumber образуют общий аудиостек Wayland-сессии.
Desktop controls следуют [ADR-0015–0018](../decisions/README.md) и не вводят
параллельные системные stacks. Основной `linux` и recovery `linux-lts` следуют
[ADR-0007](../decisions/0007-kernel-firmware.md); firmware и ровно один
microcode package выбираются из hardware facts.

Bootstrap требует рабочую сеть, синхронизированное время и доступ к доверенным пакетным источникам. Session требует готовые firmware, графический стек и audio user services.

## Ресурсы и входы

- Пакеты: точный список формирует профиль и обнаруженное оборудование.
- Файлы: locale, лимиты journald/zram и сетевые политики имеют отдельного владельца.
- Юниты: системные юниты NetworkManager, time sync и выбранных системных политик.
- Facts: архитектура, CPU/GPU, память, батарея, сетевые устройства, файловые системы.
- Preferences: locale, timezone, политика zram, лимиты журналов и кэша.
- Secrets: сетевые credentials поступают через системное защищённое хранилище.

## Привилегии и жизненный цикл

Установка пакетов, запись в `/etc` и enable системных юнитов требуют `sudo` и отдельного подтверждения. Apply не меняет дисковую разметку или загрузчик без самостоятельного плана. Reload ограничивается конкретным сервисом; rollback восстанавливает конфиг и прежнее состояние юнита, но не удаляет пользовательские сетевые профили.

## Проверка и приёмка

Doctor проверяет доступность репозиториев, синхронизацию времени, объявленный активный kernel, recovery boot entry, initramfs, раннюю загрузку microcode, firmware errors, состояние сети и звука, активность zram и соблюдение лимитов. Приёмка: загружаются основной и recovery kernel; после обычной загрузки доступны сеть и звук, память не уходит в неконтролируемый swap, журналы и кэш имеют понятную политику роста.

Wayland mode: инфраструктурный, без XWayland. Providers проверены по
официальным upstream-источникам 2026-07-22; модули остаются `planned` до
манифестов и приёмки.
