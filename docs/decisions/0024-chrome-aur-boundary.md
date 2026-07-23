# ADR-0024: Google Chrome и граница AUR

Статус: `accepted`

## Контекст

Google Chrome выбран основным browser, но официальные репозитории Arch не
поставляют vendor binary. AUR package является пользовательским build recipe,
а не доверенным бинарным репозиторием.

## Решение

Google Chrome Stable является provider `web-browser`. Он устанавливается из
AUR package base `google-chrome` только после ручного просмотра полного
`PKGBUILD`, `.install`, diff с прошлой принятой revision, source URL, checksum,
license и desktop wrapper. Сборка выполняется обычным пользователем через
`makepkg`; установка результата `pacman -U` подтверждается отдельно.

Trust boundary включает AUR maintainer recipe и proprietary Debian artifact с
`dl.google.com`. Vendor telemetry, account sync и профиль browser находятся
вне управления репозитория. Auto-update самого Chrome отключён package model;
обновление проходит общий AUR workflow.

Native Ozone/Wayland является обязательным основным режимом. Конкретная версия
с Wayland regression может получить временный XWayland fallback только по
[ADR-0009](0009-xwayland-policy.md) с issue, проверкой и условием снятия.

## Последствия

- Browser добавляет явную AUR и proprietary-code границу доверия.
- Helper не может пропустить review или подтвердить установку за пользователя.
- Профиль и credentials не затрагиваются apply/rollback.

## Альтернативы

- **Chromium из Extra** уменьшает trust boundary, но не является выбранным
  Google Chrome product provider.
- **Google repository** добавляет внешний root package source и владельца
  signing key.
- **Flatpak** изолирует приложение, но меняет packaging trust и требует
  отдельной portal-приёмки.

## Источники

Проверено 2026-07-22: [`google-chrome` в AUR](https://aur.archlinux.org/packages/google-chrome),
[AUR trust model](https://wiki.archlinux.org/title/Arch_User_Repository),
[Chrome for Linux](https://www.google.com/chrome/).
