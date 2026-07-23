# ADR-0031: Performance budgets

Статус: `accepted`

## Контекст

Принцип малого базового профиля требует измеримых ограничений. Без бюджета
новый daemon или частый poll можно добавить без видимого ухудшения отдельной
capability, но с накопительным влиянием на Session.

## Решение

На минимально поддерживаемой машине из [ADR-0006](0006-platform-baseline.md)
при тёплом package cache и без деградировавшего hardware действуют бюджеты:

| Метрика | Бюджет | Метод |
|---|---:|---|
| готовность Hyprland после успешного TTY login | median ≤ 5 s, каждый из 5 прогонов ≤ 8 s | monotonic timestamp session entry → готовый compositor IPC |
| запуск Foot из готовой Session | median ≤ 500 ms, каждый из 10 прогонов ≤ 1 s | key binding → первый responsive terminal frame |
| idle PSS обязательных Session + Desktop shell processes | ≤ 450 MiB через 60 s покоя | сумма PSS по объявленным cgroup/process owners |
| постоянная CPU-нагрузка shell в покое | median ≤ 1%, 95-й percentile ≤ 3% одного core за 5 min | cgroup CPU accounting |
| внешние polling process invocations | ≤ 1 запуск за 5 s суммарно в steady state | user-unit/process trace |

Audio, network, Bluetooth, power и media state обновляются событийно. Часы
опрашиваются не чаще 60 s; CPU/RAM — 5 s; temperature и battery — 30 s;
package/update checks — 60 min. Subsecond polling запрещён. Измерение
анимационного frame loop не считается polling, но прекращается после окончания
анимации.

Новый постоянный daemon или меньший interval требует module rationale,
измерения общего бюджета и ADR, если меняет предел. Optional hardware/profile
processes отчётно измеряются отдельно и не маскируют baseline.

## Последствия

- Performance проверяется общей Session, а не суммой деклараций пакетов.
- Eww `1s` clock и `2s` resource polling нарушают эти бюджеты.
- Превышение блокирует статус `verified`, но не вызывает автоматическое
  удаление компонента.

## Альтернативы

- **Только субъективное «быстро»** невозможно воспроизвести.
- **Бюджет каждого процесса отдельно** не обнаруживает накопительный overhead.
- **Жёсткий RSS** дважды считает shared pages; PSS лучше выражает общий вклад.

## Источники

Метрики и пороги являются внутренним контрактом проекта. Метод PSS проверен
2026-07-22 по [`smaps_rollup`](https://docs.kernel.org/filesystems/proc.html),
user service accounting — по [systemd resource control](https://www.freedesktop.org/software/systemd/man/latest/systemd.resource-control.html).
