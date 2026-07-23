# ADR-0016: Управление сетью и VPN

Статус: `accepted`

## Контекст

Foundation использует NetworkManager. Desktop session должна управлять теми же
connections и VPN, не запуская параллельный network stack и не сохраняя
credentials в репозитории.

## Решение

`nmcli` является command provider, `nm-connection-editor` — графическим
provider редактирования connections. Waybar показывает состояние
NetworkManager и открывает editor; постоянный `nm-applet` не запускается.

WireGuard использует встроенную поддержку NetworkManager. OpenVPN,
OpenConnect, L2TP и другие VPN добавляют только соответствующий plugin после
выбора profile или импорта connection; универсальный набор VPN packages не
устанавливается. Credentials передаются GNOME Keyring или интерактивным
prompt, но не декларативному модулю.

Изменение system connections и NetworkManager policy проходит polkit и
является привилегированным действием. Удаление connection никогда не является
побочным эффектом rollback модуля.

## Последствия

- CLI, GUI и panel наблюдают один NetworkManager state.
- VPN plugin имеет владельца только при активном протоколе.
- Одноразовые passwords могут запрашиваться `nmcli --ask` без записи секрета.

## Альтернативы

- **`nm-applet` постоянно** дублирует status UI и добавляет tray process.
- **`nmtui` как единственный UI** полезен в TTY, но не покрывает удобное
  редактирование desktop VPN.
- **Все VPN plugins** добавляют пакеты без активной capability.

## Источники

Проверено 2026-07-22: [NetworkManager VPN support](https://networkmanager.dev/docs/vpn/),
[`nmcli` reference](https://networkmanager.dev/docs/api/latest/nmcli.html),
[`nm-connection-editor`](https://archlinux.org/packages/extra/x86_64/nm-connection-editor/).
