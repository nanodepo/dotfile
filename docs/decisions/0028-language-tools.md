# ADR-0028: LSP, formatter и debugger

Статус: `accepted`

## Контекст

Каждый активный development profile должен давать одинаково проверяемые LSP,
format и debug capabilities. Глобальный editor bundle не должен устанавливать
tooling неактивных языков или подменять project version.

## Решение

Выбраны следующие providers:

| Профиль | LSP | Formatter | Debugger |
|---|---|---|---|
| PHP | Phpactor | project-local PHP CS Fixer | Xdebug через DAP adapter |
| JavaScript/TypeScript | TypeScript Language Server + workspace TypeScript | project-local Prettier | `vscode-js-debug` DAP |
| Go | `gopls` | `gofmt` + `goimports` | Delve DAP |
| Rust | `rust-analyzer` | `rustfmt` | `lldb-dap` |
| Python | Pyright | Ruff | debugpy DAP |

Project-local означает dependency и lock соответствующего проекта; editor
находит executable из resolved project environment. Go и Rust components
устанавливаются выбранным toolchain owner. Python tools устанавливаются через
`uv tool` с зафиксированной version preference. Глобальная установка через
`npm -g`, Composer global или `pip --user` не является provider state.

Neovim запускает LSP/formatter/debugger только для активного profile и
проверяет executable/version перед attach. Debug adapters слушают loopback;
public bind запрещён без отдельного security plan. Formatter использует
project config, а его отсутствие не разрешает silently менять source style.

## Последствия

- Каждый язык имеет полный и именованный tool set.
- Workspace versions TypeScript и formatter имеют приоритет над глобальными.
- Debug privileges, port и attach-to-process видны в плане и приёмке.

## Альтернативы

- **Mason как владелец всех binaries** удобен, но создаёт второй package/version
  manager вне profiles.
- **Только LSP formatting** не гарантирует совпадение с CI formatter.
- **Один generic debugger** не покрывает runtime-specific DAP semantics.

## Источники

Проверено 2026-07-22: [Phpactor](https://phpactor.readthedocs.io/),
[PHP CS Fixer](https://github.com/PHP-CS-Fixer/PHP-CS-Fixer),
[Xdebug](https://xdebug.org/docs/),
[TypeScript Language Server](https://github.com/typescript-language-server/typescript-language-server),
[`vscode-js-debug`](https://github.com/microsoft/vscode-js-debug),
[`gopls`](https://go.dev/gopls/), [Delve](https://github.com/go-delve/delve),
[`rust-analyzer`](https://rust-analyzer.github.io/manual.html),
[Pyright](https://github.com/microsoft/pyright),
[Ruff](https://docs.astral.sh/ruff/editors/),
[debugpy](https://github.com/microsoft/debugpy).
