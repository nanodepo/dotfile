# ADR-0017: Bluetooth provider

Статус: `accepted`

## Контекст

Bluetooth нужен только профилю с обнаруженным controller. Системный protocol
stack и desktop UI должны быть разделены, чтобы отсутствие hardware не
добавляло daemon в каждый профиль.

## Решение

BlueZ (`bluez`, `bluez-utils`) является системным provider protocol stack, а
Blueman (`blueman`) — desktop provider pairing, trust, connect и file transfer.
Пакеты и `bluetooth.service` входят в desired state только при обнаруженном
controller или явной локальной preference.

`blueman-applet` запускается user unit внутри UWSM, использует Mako для
уведомлений и не включает adapter автоматически без preference. Enable
`bluetooth.service`, изменение rfkill и доверие устройству являются отдельными
действиями; pairing secrets не сохраняются в репозитории.

## Последствия

- Desktop profile без Bluetooth hardware не получает packages или service.
- Системный daemon и user UI имеют отдельные проверки и rollback.
- Doctor проверяет controller, rfkill, service, agent и audio profiles.

## Альтернативы

- **Только `bluetoothctl`** сохраняет recovery CLI, но не покрывает ежедневный
  pairing UX.
- **Полный GNOME Bluetooth stack** добавляет лишний desktop context.
- **Безусловный service** нарушает capability ownership.

## Источники

Проверено 2026-07-22: [BlueZ](https://www.bluez.org/),
[`blueman`](https://archlinux.org/packages/extra/x86_64/blueman/),
[Blueman upstream](https://github.com/blueman-project/blueman).
