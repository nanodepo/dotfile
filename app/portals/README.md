# portals

Интерфейсы [XDG Desktop Portal](https://flatpak.github.io/xdg-desktop-portal/).
Служат для предоставления унифицированного API приложениям (особенно Flatpak, но и нативным Wayland-клиентам) для доступа к ресурсам ОС:
- Захват экрана и окон (screencast, screenshot).
- Выбор файлов и папок (file chooser).
- Выбор приложения для открытия файла (app chooser).

## Пакеты

- `xdg-desktop-portal` — основной D-Bus сервис.
- `xdg-desktop-portal-hyprland` — реализация (backend) для Hyprland. Отвечает за скринкаст, скриншоты и global shortcuts в среде Hyprland.
- `xdg-desktop-portal-gtk` — резервная реализация (fallback backend). Обеспечивает файловые диалоги (file picker), так как hyprland-портал их не реализует.

## Конфигурация

XDG Desktop Portal версии 1.17+ требует явной конфигурации бэкендов.
Конфигурация рендерится в `~/.config/xdg-desktop-portal/portals.conf`:

```ini
[preferred]
default=hyprland;gtk
```

Это правило указывает использовать `hyprland` для всех интерфейсов, которые он реализует, а для остальных (например, файловых диалогов) использовать `gtk`.
