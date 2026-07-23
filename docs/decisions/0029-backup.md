# ADR-0029: Backup и тестовый restore

Статус: `accepted`

## Контекст

Rollback управляемой конфигурации не защищает пользовательские данные.
Backup capability требует конкретных target, encryption, retention и
проверяемого restore, но адрес target и password не могут храниться в общем
каноне.

## Решение

Restic из официального пакета `restic` является provider `backup` и `restore`.
Target — restic repository на подключаемом внешнем filesystem, путь к которому
приходит как локальная preference и проверяется по mount identity. Repository
обязательно encrypted; password читается командой внешнего secret provider и
не попадает в environment dump, plan или log.

Базовая retention policy хранит 7 daily, 4 weekly, 6 monthly и 2 yearly
snapshots. `forget --prune` является отдельным разрушительным действием:
сначала показываются удаляемые snapshots и ожидаемый объём. Backup не следует
symlinks за пределы include roots и исключает caches, build outputs, container
storage и сам target; точные include/exclude являются локальной preference.

После каждого успешного backup выполняются `restic check` по расписанию и
restore случайно выбранного небольшого fixture из последнего snapshot в новый
каталог под `/tmp`. Restore сравнивает content/hash и удаляется как временный
артефакт только после отчёта. Не реже раза в квартал пользователь подтверждает
ручной restore выбранного реального файла в отдельную destination.

## Последствия

- Backup encrypted до записи на target и дедуплицируется Restic.
- Отсутствующий/unmounted target останавливает backup без записи в локальный
  каталог с тем же путём.
- Provider создаёт одну внешнюю копию; off-site replication находится вне его
  capability.

## Альтернативы

- **Borg** предоставляет сильный local/SSH workflow, но Restic проще переносит
  repository между backends.
- **Filesystem snapshots** быстры, но не являются независимой копией.
- **Unencrypted rsync** не удовлетворяет boundary съёмного target.

## Источники

Проверено 2026-07-22: [Restic documentation](https://restic.readthedocs.io/),
[`restic`](https://archlinux.org/packages/extra/x86_64/restic/),
[Restic restore](https://restic.readthedocs.io/en/stable/050_restore.html),
[Restic retention](https://restic.readthedocs.io/en/stable/060_forget.html).
