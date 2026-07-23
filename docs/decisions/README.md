# Архитектурные решения

ADR фиксируют действующий выбор с существенными альтернативами и ценой.
Спецификации остаются владельцами формальных контрактов.

## Статусы

- `proposed` — решение ожидает принятия;
- `accepted` — решение является частью канона;
- `superseded` — решение заменено указанным ADR и хранится как audit context;
- `rejected` — вариант хранится как audit context.

Каждый ADR содержит контекст, решение, последствия и рассмотренные альтернативы.
Изменение принятого выбора оформляется новым ADR; текущие документы ссылаются
только на действующее решение.

## Действующие решения

| ADR | Решение |
|---|---|
| [0001](0001-ui-stack.md) | Hyprland и UWSM с лёгким desktop shell |
| [0002](0002-launcher.md) | Fuzzel как launcher |
| [0003](0003-notifications.md) | Mako как notification daemon |
| [0004](0004-file-manager.md) | Thunar и File Roller для файлов и архивов |
| [0005](0005-theme-model.md) | Статический Gruvbox через semantic roles |
| [0006](0006-platform-baseline.md) | `x86_64` и минимальная граница поддерживаемой Arch Linux |
| [0007](0007-kernel-firmware.md) | `linux`, `linux-lts`, hardware firmware и обнаруживаемый microcode |
| [0008](0008-session-entry-recovery.md) | Вход через UWSM из TTY и независимый recovery path |
| [0009](0009-xwayland-policy.md) | XWayland только как объявленный fallback приложения |
| [0010](0010-device-display-profiles.md) | Переносимые form-factor и display rules |
| [0011](0011-qt-theme-adapter.md) | Kvantum и native Wayland для Qt 5/6 |
| [0012](0012-gtk-theme-strategy.md) | GTK CSS adapters из semantic roles |
| [0013](0013-cursor-provider.md) | Adwaita как единый cursor provider |
| [0014](0014-secret-service.md) | GNOME Keyring с PAM и UWSM lifecycle |
| [0015](0015-audio-controls.md) | `wpctl` и `pavucontrol` для desktop audio |
| [0016](0016-network-vpn-controls.md) | NetworkManager CLI/GUI и profile-specific VPN plugins |
| [0017](0017-bluetooth-provider.md) | BlueZ и Blueman для hardware profile |
| [0018](0018-power-profiles.md) | power-profiles-daemon без конкурирующих policy daemons |
| [0019](0019-osd-policy.md) | Отказ от отдельного OSD daemon |
| [0020](0020-launcher-calculator.md) | `qalc` как calculator engine Fuzzel |
| [0021](0021-pdf-viewer.md) | Zathura с MuPDF backend |
| [0022](0022-media-player.md) | mpv как Wayland media player |
| [0023](0023-image-viewer.md) | imv как Wayland image viewer |
| [0024](0024-chrome-aur-boundary.md) | Google Chrome и проверяемая AUR boundary |
| [0025](0025-gvfs-backends.md) | Явный набор GVfs backends |
| [0026](0026-docker-access.md) | Rootful Docker с группой `docker` (осознанный компромисс) |
| [0027](0027-language-versions.md) | Единственный version owner каждого языка |
| [0028](0028-language-tools.md) | LSP, formatter и debugger языковых профилей |
| [0029](0029-backup.md) | Restic на encrypted external target |
| [0030](0030-aur-workflow.md) | Ручной AUR workflow и опциональный Paru |
| [0031](0031-performance-budgets.md) | Измеримые бюджеты Session и polling |
