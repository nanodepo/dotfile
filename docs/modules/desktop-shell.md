# Desktop shell

Desktop shell предоставляет видимые средства управления сессией. Компоненты остаются небольшими и заменяемыми; ни один dashboard не становится обязательной точкой отказа.

## Целевые модули

| Возможность | Провайдер | Пакеты | Этап | Статус |
|---|---|---|---|---|
| `status-panel` | Waybar | `waybar` | `workstation` | `planned` |
| `application-launcher` | Fuzzel | `fuzzel` | `session` | `planned` |
| `notifications` | Mako | `mako` | `session` | `planned` |
| `wallpaper` | Hyprpaper | `hyprpaper` | `workstation` | `planned` |
| `screen-lock`, `idle-policy` | Hyprlock + Hypridle | `hyprlock`, `hypridle` | `session` | `planned` |
| `clipboard`, `clipboard-history` | wl-clipboard + cliphist | `wl-clipboard`, `cliphist` | `workstation` | `planned` |
| `screenshot`, `screenshot-annotation` | grim + slurp + swappy | одноимённые пакеты | `workstation` | `planned` |
| `power-menu` | Fuzzel adapter | без отдельного daemon | `workstation` | `planned` |
| `launcher-calculator` | Fuzzel adapter + `qalc` | `libqalculate` | `workstation` | `planned` |
| `volume-osd`, `brightness-osd`, `media-osd` | отдельный provider отсутствует; Waybar feedback | без отдельного daemon | `workstation` | `planned` |

## Зависимости и ресурсы

Все модули требуют рабочую Session. Lock/idle зависит от logind и корректной
suspend policy. Clipboard history запускается внутри user session и не хранит
секретные форматы без явного разрешения. Power menu вызывает только
ограниченный список действий через отдельный adapter. Calculator следует
[ADR-0020](../decisions/0020-launcher-calculator.md), а отдельный OSD daemon не
используется по [ADR-0019](../decisions/0019-osd-policy.md).

Каждый провайдер владеет своим конфигом, скриптами-адаптерами и user unit. Theme adapters получают семантические роли. Runtime facts включают батарею, мониторы, сетевые и аудиоустройства; preferences задают layout панели, timeout idle, историю clipboard и hotkeys. Secrets отсутствуют.

## Привилегии и жизненный цикл

Обычный apply и reload выполняются без `sudo`. Power actions используют logind/polkit и всегда показывают однозначную команду; shutdown/reboot не выполняются во время раскатки. Rollback возвращает рабочие конфиги и отключает только юниты, включённые модулем.

## Проверка и приёмка

Doctor проверяет единственный экземпляр каждого daemon, ошибки юнитов, доступность иконок, native Wayland, сохранение clipboard после закрытия источника, lock перед suspend, корректную область screenshot и безопасный список power actions.

Приёмка: launcher открывается мгновенно; панель не блокирует сессию; уведомления управляемы; lock нельзя обойти возвратом из suspend; clipboard history и скриншоты работают с клавиатуры; reboot/shutdown требуют осознанного выбора.

Providers и отсутствие отдельного OSD daemon проверены по официальным
upstream-источникам 2026-07-22; модули остаются `planned` до манифестов и
приёмки.
