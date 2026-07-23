# ADR-0013: Cursor provider

Статус: `accepted`

## Контекст

Курсор должен одинаково разрешаться в Hyprland, GTK, Qt и portal dialogs,
включая fractional scale. Системный fallback не гарантирует одинаковое имя и
размер между toolkit.

## Решение

`Adwaita` из официального пакета Arch `adwaita-cursors` является provider
`cursor-theme`. Размер по умолчанию — 24 logical pixels; локальная preference
может выбрать другой размер для HiDPI, но не другое имя provider.

Единственный desktop-integration module задаёт XCursor environment, GTK
setting, Qt preference, Hyprland cursor и portal-visible setting. Проверка
сопоставляет имя и effective size во всех этих поверхностях.

## Последствия

- Provider поставляется из Extra и не добавляет AUR или runtime daemon.
- Изменение размера является preference и применяется согласованно.
- Отсутствие cursor в portal dialog считается ошибкой интеграции.

## Альтернативы

- **Bibata** сильнее выражает выбранный визуальный характер, но не имеет
  подтверждённого package source в официальных репозиториях Arch.
- **Разные cursor themes toolkit** создают заметные переключения на границах
  окон.

## Источники

Проверено 2026-07-22: [`adwaita-cursors`](https://archlinux.org/packages/extra/any/adwaita-cursors/),
[Adwaita upstream](https://gitlab.gnome.org/GNOME/adwaita-icon-theme),
[XCursor specification](https://www.x.org/releases/current/doc/libXcursor/libXcursor.txt).
