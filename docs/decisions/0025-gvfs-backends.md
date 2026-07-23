# ADR-0025: GVfs backends

Статус: `accepted`

## Контекст

Thunar должен работать с Trash, съёмными устройствами, телефонами и типичными
сетевыми ресурсами. Один пакет `gvfs` не предоставляет все протоколы, а полный
набор backends добавляет библиотеки и attack surface без владельца.

## Решение

Базовый workstation устанавливает `gvfs` для GIO/Trash и `udisks2` для
локальных и съёмных block devices. Профиль desktop files добавляет:

- `gvfs-mtp` для Android/MTP;
- `gvfs-gphoto2` для камер PTP;
- `gvfs-smb` для SMB shares;
- `gvfs-nfs` для NFS shares.

`gvfs-afc` добавляется только при явной потребности в Apple mobile devices.
Другие backends требуют capability/protocol owner и не входят «на всякий
случай». Mount выполняется через user session/GIO; system mount и изменение
`/etc/fstab` не являются частью file-manager module.

Network credentials передаются Secret Service. Eject/unmount проверяет
активные операции и является явным пользовательским действием.

## Последствия

- Локальные, MTP/PTP, SMB и NFS сценарии имеют точные package owners.
- Optional Apple backend не попадает на машину без потребности.
- Doctor проверяет DBus services, GIO schemes, mount, unmount и Trash.

## Альтернативы

- **Только `gvfs`** не покрывает обязательные portable/network scenarios.
- **Все split packages GVfs** нарушают package ownership.
- **Системные mounts** требуют root policy и не заменяют desktop GIO.

## Источники

Проверено 2026-07-22: [GVfs](https://gitlab.gnome.org/GNOME/gvfs),
[`gvfs`](https://archlinux.org/packages/extra/x86_64/gvfs/),
[`gvfs-mtp`](https://archlinux.org/packages/extra/x86_64/gvfs-mtp/),
[`udisks2`](https://archlinux.org/packages/extra/x86_64/udisks2/).
