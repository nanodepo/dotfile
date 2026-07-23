# ADR-0014: Secret Service в UWSM-сессии

Статус: `accepted`

## Контекст

Browser, NetworkManager, Git credential helpers и sandboxed applications
нужен один Secret Service. Сессия запускается из TTY, поэтому display manager
не может разблокировать login collection.

## Решение

GNOME Keyring из официальных пакетов `gnome-keyring` и `libsecret` является
provider `secret-service`. Активируется только компонент `secrets`; SSH и GPG
agents GNOME Keyring не включаются и не конкурируют с отдельными providers
ключей.

`pam_gnome_keyring.so` интегрируется в `/etc/pam.d/login`: auth передаёт пароль,
session завершает запуск daemon. Изменение PAM является отдельной
привилегированной группой плана с резервной копией и проверкой входа на `tty2`.
Auto-unlock работает только когда пароль login collection совпадает с паролем
TTY; при другом способе входа collection остаётся закрытой и разблокируется
явным пользовательским действием.

В UWSM user manager поднимает DBus/systemd user service, а portal preference
выбирает `gnome-keyring` для `org.freedesktop.impl.portal.Secret`. Secrets не
попадают в environment, plan или report.

## Последствия

- Secret Service имеет один процесс и одну login collection.
- PAM и portal configuration получают явных владельцев и rollback.
- Изменение login password требует синхронизации keyring средствами upstream.

## Альтернативы

- **KeePassXC Secret Service** требует постоянно открытой database и не даёт
  PAM auto-unlock без отдельной secret policy.
- **KWallet** добавляет KDE integration без других выбранных KDE providers.
- **Незашифрованное хранилище** не удовлетворяет trust boundary.

## Источники

Проверено 2026-07-22: [`gnome-keyring-daemon(1)`](https://man.archlinux.org/man/gnome-keyring-daemon.1.en),
[Secret Service API](https://specifications.freedesktop.org/secret-service/latest/),
[UWSM и PAM boundary](https://wiki.hypr.land/Useful-Utilities/Systemd-start/).
