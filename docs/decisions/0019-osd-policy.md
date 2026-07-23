# ADR-0019: Политика OSD

Статус: `accepted`

## Контекст

Volume, brightness и media keys требуют обратной связи, но отдельный OSD
добавляет постоянно работающий layer-shell daemon и ещё один theme adapter.
Waybar уже показывает соответствующие состояния.

## Решение

Отдельный OSD provider не входит в базовые профили. Media-key bindings меняют
audio через `wpctl`, brightness через ограниченный backlight adapter и playback
через MPRIS; Waybar обновляет соответствующий модуль событийно и служит
визуальной обратной связью.

Действие не считается успешным по нажатию клавиши: command adapter возвращает
новое значение, а doctor проверяет фактическое состояние устройства. Профиль с
требованием всплывающего OSD должен выбрать новый provider отдельным ADR и
обосновать daemon, memory и input permissions.

## Последствия

- В сессии нет OSD daemon и отдельной поверхности темы.
- Feedback виден только при активной панели; минимальная Session сохраняет
  корректное изменение и проверяемый command result.
- Performance budget не расходуется на дополнительный процесс.

## Альтернативы

- **SwayOSD** покрывает volume и brightness, но добавляет daemon и доступ к
  input/backlight.
- **Mako notifications на каждое изменение** засоряют историю уведомлений.
- **Без обратной связи** не позволяет подтвердить новое значение.

## Источники

Проверено 2026-07-22: [`wpctl`](https://pipewire.pages.freedesktop.org/wireplumber/tools/wpctl.html),
[MPRIS D-Bus interface](https://specifications.freedesktop.org/mpris/latest/),
[Hyprland bindings](https://wiki.hypr.land/Configuring/Binds/).
