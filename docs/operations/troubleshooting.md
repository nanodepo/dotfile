# Диагностика

Диагностика начинается с пользовательского симптома, локализует слой и только
затем предлагает изменение. Команды этого раздела читают состояние.

## Базовый снимок

```sh
systemctl --failed
systemctl --user --failed
journalctl -b -p warning
journalctl --user -b
```

Агент добавляет адресные read-only команды конкретного модуля после чтения его
spec. Отчёт содержит существенные строки и временной диапазон с redaction
приватных данных.

## Карта симптомов

| Симптом | Сначала проверить | Типичная граница |
|---|---|---|
| нет графического входа | getty на `tty1`, UWSM, `graphical-session.target`, Hyprland journal | session lifecycle |
| terminal запускается, shell нет | user units, panel/launcher process, module config | desktop shell |
| screen sharing не предлагает экран | XDPH, PipeWire, session environment | portal |
| file picker не открывается | GTK portal fallback и portal selection | portal |
| нет звука | PipeWire, WirePlumber, user sockets, выбранный device | media session |
| нет уведомлений | D-Bus owner `org.freedesktop.Notifications`, daemon journal | notification provider |
| привилегированное GUI-действие молчит | polkit agent в session | authorization |
| GTK/Qt выглядит чужеродно | backend, theme adapter, portal, environment | desktop integration |
| внешний монитор ломает раскладку | фактические outputs, mode, scale, профиль | display policy |
| после suspend нет lock | idle daemon, inhibitor, lock command | security |
| бинд ничего не делает | action ID, provider command, `PATH`, executable bit | keybinding adapter |
| конфиг расходится | sandbox render, diff цели, последний checkpoint | deployment |

Матрица ожидаемых backend находится в
[`../reference/wayland-compatibility.md`](../reference/wayland-compatibility.md).

## Правила исправления

1. Воспроизвести симптом одной наблюдаемой проверкой.
2. Отделить ошибку пакета, runtime, конфигурации и профиля.
3. Проверить upstream-документацию и версию компонента.
4. Подготовить минимальную правку в репозитории.
5. Проверить её в песочнице.
6. Показать план применения и rollback.
7. После подтверждения применить и повторить исходную проверку.

Прямая временная правка live-системы оформляется как согласованная
recovery-мера и записывается в отчёт. Исправление завершается, когда
каноническая конфигурация воспроизводит результат.

Если terminal или графическая сессия недоступны, используется
[`recovery.md`](recovery.md).
