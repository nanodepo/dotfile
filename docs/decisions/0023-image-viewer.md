# ADR-0023: Image viewer

Статус: `accepted`

## Контекст

Workstation нужен быстрый просмотр локальных изображений, масштабирование,
rotation и directory navigation без library database и desktop suite.

## Решение

imv из официального пакета `imv` является provider `image-viewer`. Он
запускается native Wayland, использует project keybindings и назначается MIME
default только поддерживаемым raster/vector formats.

Модуль не сканирует каталоги в фоне, не создаёт thumbnail database и не
перезаписывает metadata. Unsupported format открывается другим объявленным
provider или получает понятную ошибку.

## Последствия

- Viewer не требует daemon и сохраняет малый runtime footprint.
- Backend и MIME проверяются по реальным desktop entry и fixture formats.
- Editing остаётся отдельной capability.

## Альтернативы

- **Loupe** даёт GNOME/libadwaita UX, но добавляет более широкий toolkit
  context.
- **swayimg** также Wayland-native, но imv имеет зрелую простую модель CLI и
  keybindings.
- **Browser** смешивает локальный просмотр с browser profile.

## Источники

Проверено 2026-07-22: [imv upstream](https://sr.ht/~exec64/imv/),
[`imv`](https://archlinux.org/packages/extra/x86_64/imv/),
[Wayland client model](https://wayland.freedesktop.org/docs/html/).
