# ADR-0020: Calculator в launcher

Статус: `accepted`

## Контекст

Fuzzel запускает desktop entries и dmenu sources, но не вычисляет выражения.
Calculator должен оставаться частью launcher UX без второго универсального
launcher.

## Решение

`qalc` из официального пакета Arch `libqalculate` является provider
`calculator-engine`. Небольшой Fuzzel adapter принимает явный calculator mode,
передаёт строку в `qalc`, показывает результат как dmenu item и копирует его
только после выбора пользователя.

Adapter не исполняет shell fragments, не использует `eval` и ограничивает
размер входа. История выражений не сохраняется проектом. Unit conversion и
локаль используют возможности libqalculate при детерминированном machine
output format.

## Последствия

- Fuzzel остаётся единственным launcher provider.
- Calculator не требует daemon или network.
- Проверка включает арифметику, единицы, ошибочный ввод и отсутствие command
  injection.

## Альтернативы

- **Новый launcher с calculator plugin** заменяет уже принятое решение Fuzzel.
- **Shell `bc` adapter** покрывает арифметику, но хуже работает с единицами и
  пользовательским вводом.
- **Web calculator** требует сеть и раскрывает запросы.

## Источники

Проверено 2026-07-22: [libqalculate](https://qalculate.github.io/),
[`libqalculate`](https://archlinux.org/packages/extra/x86_64/libqalculate/),
[Fuzzel dmenu mode](https://codeberg.org/dnkl/fuzzel/src/branch/master/doc/fuzzel.ini.5.scd).
