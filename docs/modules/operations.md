# Operations

Operations сохраняет систему управляемой после установки. Операции строят план из текущего состояния и не используют очистку или обновление как скрытый побочный эффект другой команды.

## Возможности

| Возможность | Ответственность | Статус |
|---|---|---|
| `system-doctor` | диагностика по [контракту doctor](../spec/doctor.md) | `planned` |
| `safe-upgrade` | Arch news, пакетный план, `.pacnew`, post-checks | `planned` |
| `backup` | Restic в encrypted repository на внешнем target | `planned` |
| `restore` | Restic restore в отдельную destination с hash verification | `planned` |
| `rollback` | возврат последнего согласованного управляемого состояния | `planned` |
| `maintenance` | кэш, журнал, Trash и сироты отдельными действиями | `planned` |
| `session-recovery` | восстановление compositor, portals и user services из TTY | `planned` |

## Выбор и зависимости

Агент владеет решением и объяснением, а скрипты собирают факты и выполняют ограниченные механические действия. Upgrade зависит от свежего backup/rollback path и завершается doctor. Cleanup не является условием upgrade.

Backup и restore реализует Restic по
[ADR-0029](../decisions/0029-backup.md). Локальная preference задаёт внешний
target и include/exclude roots, внешний secret provider — password. Retention
составляет 7 daily, 4 weekly, 6 monthly и 2 yearly snapshots; prune всегда
остаётся отдельным подтверждаемым действием.

## Ресурсы и входы

- Пакеты: только инструменты выбранных providers.
- Файлы: policies обновления, backup include/exclude, retention и recovery runbooks.
- Юниты: timers включаются только после согласования расписания.
- Facts: размеры, свободное место, package state, failed units, backup freshness.
- Preferences: retention, расписание, backup target, maintenance thresholds.
- Secrets: encryption keys и remote credentials поступают извне.

## Привилегии и жизненный цикл

Read-only inventory и doctor выполняются без подтверждения. Package upgrade, system file reconciliation, timers и системная очистка требуют ограниченного плана и `sudo`. Удаление кэша, журналов, Trash, сирот, snapshots и backup generations подтверждается отдельно с объёмом и точными целями.

Apply ведёт журнал действий без секретов и поддерживает возобновление. Rollback никогда не выдаётся за backup пользовательских данных.

## Проверка и приёмка

Doctor проверяет свежесть backup, возможность тестового restore, failed units, `.pacnew`, остаток места и границы retention. Приёмка: upgrade завершается работающей Session; restore восстанавливает выбранный файл в песочницу; recovery runbook открывает terminal path при отказе shell; cleanup не затрагивает неуказанные данные.

Wayland mode: recovery учитывает Wayland/UWSM lifecycle. Restic и его
restore/retention contract проверены по официальным upstream-источникам
2026-07-22; модули остаются `planned` до реализации и приёмки.
