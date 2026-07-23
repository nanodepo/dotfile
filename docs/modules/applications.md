# Applications

Applications покрывает ежедневные графические сценарии. Программа входит в базовый workstation-профиль только через явную пользовательскую возможность.

## Целевые провайдеры

| Возможность | Провайдер | Пакет/источник | Wayland mode | Статус |
|---|---|---|---|---|
| `web-browser` | Google Chrome | AUR `google-chrome` после проверки PKGBUILD | native при поддержке, XWayland fallback документируется | `planned` |
| `messaging` | Telegram Desktop | `telegram-desktop` | native при поддержке | `planned` |
| `file-manager` | Thunar | `thunar` | native GTK | `planned` |
| `archive-management` | File Roller + Thunar integration | `file-roller`, `thunar-archive-plugin` | native GTK | `planned` |
| `pdf-viewer` | Zathura + MuPDF | `zathura`, `zathura-pdf-mupdf` | native GTK | `planned` |
| `media-player` | mpv | `mpv` | native | `planned` |
| `image-viewer` | imv | `imv` | native | `planned` |
| `removable-and-network-files` | GVfs backends | `gvfs`, `gvfs-mtp`, `gvfs-gphoto2`, `gvfs-smb`, `gvfs-nfs`, `udisks2` | native GIO | `planned` |

## Выбор и зависимости

Chrome выбран как основной рабочий браузер. Его AUR-рецепт рассматривается как
проверяемая граница доверия, а не как официальный пакет Arch. Telegram закрывает
ежедневные сообщения. Thunar остаётся лёгким файловым менеджером и интегрируется
с File Roller для создания и распаковки архивов без отдельного сложного shell.

Chrome и его AUR boundary определены в
[ADR-0024](../decisions/0024-chrome-aur-boundary.md). Zathura, mpv и imv выбраны
в [ADR-0021–0023](../decisions/README.md). Набор GVfs backends следует
[ADR-0025](../decisions/0025-gvfs-backends.md); `gvfs-afc` остаётся
profile-specific дополнением.

Модули зависят от Portals, MIME defaults, toolkit integration и font stack.
Desktop entries и фактические бинарники проверяются по установленному пакету,
а не предполагаются из имени проекта.

## Ресурсы и входы

- Файлы: только осознанные policy/preferences; пользовательские профили приложений не перезаписываются.
- Юниты: фоновые сервисы не включаются без отдельного обоснования.
- Facts: поддержка native Wayland и доступные portal interfaces.
- Preferences: default browser, download directory, MIME associations, startup policy.
- Secrets: профили браузера и сессии мессенджера остаются вне репозитория.

## Привилегии и жизненный цикл

Установка и удаление пакетов подтверждаются. Apply не запускает вход в аккаунт и не импортирует секреты. Reload обычно отсутствует; rollback возвращает управляемые preferences и default applications, не удаляя пользовательские профили и сообщения.

## Проверка и приёмка

Doctor проверяет desktop entries, native Wayland backend, portal file picker,
screen sharing, MIME defaults, GVfs schemes и отсутствие несанкционированного
автозапуска. Приёмка: ссылки открываются в Chrome; файлы и архивы обрабатываются
из Thunar; PDF, audio/video и изображения открываются выбранными providers;
съёмные и сетевые ресурсы mount/unmount через GIO; Telegram запускается из
launcher; пользовательские данные переживают повторную раскатку.

Providers и package sources проверены по официальным upstream-источникам
2026-07-22; все модули остаются `planned` до реализации и приёмки.
