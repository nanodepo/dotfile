# Session

Session создаёт минимальную графическую среду, в которую можно войти, открыть терминал и восстановить остальные слои.

## Целевые модули

| Модуль | Возможности | Пакеты | Wayland mode | Статус |
|---|---|---|---|---|
| Hyprland | `wayland-compositor`, `window-management` | `hyprland` | native | `planned` |
| UWSM | `session-lifecycle`, `session-environment` | `uwsm` | native | `planned` |
| Portals | `desktop-portal`, `screen-sharing`, `file-picker-portal` | `xdg-desktop-portal-hyprland`, `xdg-desktop-portal-gtk` | native | `planned` |
| Authentication agent | `privilege-prompt` | `hyprpolkitagent` | native | `planned` |
| Secret Service | `secret-service` | `gnome-keyring`, `libsecret` | native D-Bus/portal | `planned` |
| Recovery terminal | `terminal` | `foot` | native | `planned` |

PipeWire/WirePlumber предоставляет Foundation. Минимальный набор Desktop shell
добавляет на этапе `session` Fuzzel, Mako, Hyprlock и Hypridle; панель, обои и
остальные удобства не являются условием входа.

## Выбор и зависимости

Hyprland является целевым compositor. UWSM управляет жизненным циклом сессии и передаёт окружение systemd user services. XDG Desktop Portal Hyprland обслуживает compositor-специфичные возможности, а GTK backend закрывает отсутствующие интерфейсы, включая file picker. Polkit agent предоставляет видимый запрос повышения полномочий.

Вход выполняется через UWSM из `tty1` без display manager по
[ADR-0008](../decisions/0008-session-entry-recovery.md). XWayland не является
безусловной частью Session и добавляется только активным application provider
по [ADR-0009](../decisions/0009-xwayland-policy.md).

Session зависит от графического драйвера, seat/input, PipeWire и рабочего user
bus. Переменные Wayland/desktop экспортируются одним владельцем через UWSM;
конфиг compositor их не дублирует. GNOME Keyring запускается и разблокируется
по [ADR-0014](../decisions/0014-secret-service.md); PAM остаётся отдельной
привилегированной группой плана.

## Ресурсы и входы

- Файлы: конфиг Hyprland, окружение UWSM, portal preference и настройки polkit agent.
- Юниты: UWSM/session targets и DBus-активируемые сервисы согласно upstream.
- Facts: GPU, доступные выходы, input devices, поддержка XWayland.
- Preferences: раскладки, focus model, animations, gaps и локальный display layout.
- Secrets: отсутствуют.

## Привилегии и жизненный цикл

Пакеты требуют подтверждения. Пользовательские конфиги применяются без `sudo`;
изменение login shell, getty или session-entry файла имеет отдельный
привилегированный план. Hyprland reload выполняется только после проверки
синтаксиса. Rollback сохраняет вход в TTY и последнюю рабочую конфигурацию
сессии.

## Проверка и приёмка

Doctor проверяет отсутствие активного display manager, user session targets,
окружение, portal backends, DBus, PipeWire, polkit agent, native backend Foot,
необъявленные XWayland clients и ошибки журнала. Приёмка: вход на `tty1`
открывает Hyprland, terminal запускается с клавиатуры, screen sharing и file
picker работают, выход завершает сервисы и возвращает getty, а повреждённый
shell не блокирует восстановление через `tty2`.

Providers, session entry и XWayland policy проверены по официальным
upstream-источникам 2026-07-22; модули остаются `planned` до манифестов и
приёмки.
