# Desktop integration

Desktop integration делает разные приложения частью одной Wayland-среды: одинаковые тема и шрифты, правильные default applications, предсказуемые дисплеи и ввод.

## Возможности

| Возможность | Целевой провайдер | Wayland mode | Статус |
|---|---|---|---|
| `display-configuration` | Hyprland output rules из runtime facts/preferences | native | `planned` |
| `input-configuration` | Hyprland input rules | native | `planned` |
| `font-stack` | JetBrainsMono Nerd Font + системный sans fallback | native | `planned` |
| `gtk-integration` | GTK 3/4 CSS adapters из semantic roles | native | `planned` |
| `qt-integration` | Qt Wayland + Kvantum + `qt5ct`/`qt6ct` | native, XWayland fallback явный | `planned` |
| `mime-defaults` | `xdg-mime` declarations | native | `planned` |
| `user-directories` | `xdg-user-dirs` | native | `planned` |
| `cursor-theme` | Adwaita + единая XCursor/portal policy | native | `planned` |
| `audio-control` | WirePlumber `wpctl` + `pavucontrol` | native | `planned` |
| `network-control`, `vpn-control` | `nmcli` + `nm-connection-editor`, protocol-specific plugins | native | `planned` |
| `bluetooth-control` | BlueZ + Blueman при обнаруженном controller | native GTK | `planned` |
| `power-profiles` | power-profiles-daemon для laptop | native D-Bus | `planned` |
| `secret-service` | GNOME Keyring + libsecret | native D-Bus/portal | `planned` |

## Выбор и зависимости

Расположение дисплеев строится из обнаруженных выходов и пользовательского
layout preference, а не из hostname. Полное имя Nerd Font используется там,
где интерфейс требует glyphs. GTK и Qt получают цвета через адаптеры
[контракта темы](../spec/theme.md), а не через независимые палитры. Выбор
toolkit и device providers определён в
[ADR-0011–0018](../decisions/README.md).

Интеграция зависит от Session, Portals и установленных приложений. MIME-ассоциации ссылаются только на доступные desktop entries.

## Ресурсы и входы

- Пакеты: шрифты, GTK/Qt Wayland support, Kvantum, `adwaita-cursors`,
  `xdg-utils`, `xdg-user-dirs`, desktop device controls и adapters.
- Файлы: toolkit settings, fontconfig, MIME associations, user dirs, cursor settings.
- Юниты: отсутствуют, если выбранный adapter не требует daemon.
- Facts: выходы и режимы дисплеев, DPI, input devices, toolkit versions.
- Preferences: layout, scale, раскладки, тема, шрифты, cursor, default applications.
- Secrets: отсутствуют.

## Привилегии и жизненный цикл

Пользовательские настройки применяются без `sudo`; установка пакетов подтверждается отдельно. Reload затрагивает только поддерживающие его компоненты, остальные изменения действуют при новом запуске приложения. Rollback возвращает предыдущие настройки и MIME defaults.

## Проверка и приёмка

Doctor проверяет доступные monitor modes, единственность источника toolkit
settings, font glyphs, dark scheme, Qt platform backend, cursor в portal
dialogs, Secret Service и device APIs. Приёмка: подключение/отключение дисплея
не требует редактирования канона; GTK/Qt окна визуально согласованы; audio,
network, VPN, Bluetooth и power controls меняют фактическое состояние; links,
каталоги и файлы открываются выбранными приложениями.

Providers выбраны и проверены по официальным upstream-источникам 2026-07-22;
модули остаются `planned` до появления манифестов и приёмки.
