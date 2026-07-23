# ADR-0027: Версии языковых toolchains

Статус: `accepted`

## Контекст

Arch предоставляет rolling system versions, а проекты требуют разные
runtime/toolchain versions. Несколько глобальных managers одного языка создают
непредсказуемый PATH и расходятся с project metadata.

## Решение

Каждый язык имеет одного version owner и предпочитает project-local declaration:

| Профиль | Provider версии | Канонический project input |
|---|---|---|
| PHP | официальный Arch `php` для текущей supported ветки; иная ветка — rootless container | `composer.json` constraints и image digest |
| JavaScript | `fnm` из Extra, Node release с upstream distribution | `.node-version`/`.nvmrc`, затем `engines.node` |
| Go | Arch `go` bootstrap и встроенный Go toolchain selection | `go`/`toolchain` в `go.mod` или `go.work` |
| Rust | `rustup` из Extra | `rust-toolchain.toml` |
| Python | `uv` из Extra и uv-managed Python | `requires-python`, lock и при необходимости `.python-version` |

PHP version, которой нет в поддерживаемой Arch package и которая нужна
проекту, не устанавливается параллельным AUR package в system PATH: проект
фиксирует container image по digest. Composer обязан выполнять
`check-platform-reqs`; подмена `config.platform` не считается runtime check.

Node package manager version фиксируется `packageManager`/lockfile и
поставляется userland Corepack либо project workflow; Corepack не
предполагается частью Node начиная с Node 25. Go auto-download, fnm, rustup и uv
являются сетевыми trust boundaries: plan показывает origin, version и target,
а download выполняется только для активного profile.

## Последствия

- В system PATH нет двух независимых владельцев одного runtime.
- Версия следует project metadata, а не глобальной preference workstation.
- Toolchain caches и project environments не удаляются rollback.

## Альтернативы

- **Единый manager для всех языков** упрощает UX, но добавляет plugin trust и
  неравномерную поддержку PHP extensions.
- **Только Arch packages** не покрывает параллельные project versions.
- **Контейнер для каждого языка** воспроизводим, но ухудшает локальные LSP и
  быстрые CLI workflows.

## Источники

Проверено 2026-07-22: [PHP supported versions](https://www.php.net/supported-versions.php),
[fnm](https://github.com/Schniz/fnm), [Go toolchains](https://go.dev/doc/toolchain),
[rustup overrides](https://rust-lang.github.io/rustup/overrides.html),
[uv Python versions](https://docs.astral.sh/uv/concepts/python-versions/),
[Node Corepack status](https://nodejs.org/download/release/v25.8.0/docs/api/corepack.html).
