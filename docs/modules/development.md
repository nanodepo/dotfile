# Development

Development добавляет рабочие инструменты профилями. Ни один язык не считается обязательным для всей машины.

## Контейнеры

| Возможность | Провайдер | Пакеты | Статус |
|---|---|---|---|
| `container-runtime` | Rootful Docker Engine | `docker` | `planned` |
| `container-compose` | Docker Compose plugin | `docker-compose` | `planned` |
| `container-build` | Buildx | `docker-buildx` | `planned` |

Docker выбран за совместимость с рабочими проектами и распространёнными
Compose workflows. Базовая модель — rootful daemon по
[ADR-0026](../decisions/0026-docker-access.md): `docker.service`/`docker.socket`
включены, пользователь состоит в группе `docker` (root-equivalent, принято
осознанно), а сетевой hardening (bind к `127.0.0.1`, firewall) закрывается
отдельно.

## Языковые профили

| Профиль | Возможности | Состав | Статус |
|---|---|---|---|
| `php-development` | runtime, dependencies, LSP, formatter, debugger | Arch PHP/container + Composer, Phpactor, PHP CS Fixer, Xdebug | `planned` |
| `javascript-development` | runtime, package manager, LSP, formatter, debugger | fnm/Node, project package manager, TypeScript LS, Prettier, vscode-js-debug | `planned` |
| `go-development` | toolchain, LSP, formatter, debugger | Go toolchain selection, gopls, gofmt/goimports, Delve | `planned` |
| `rust-development` | toolchain, LSP, formatter, debugger | rustup, rust-analyzer, rustfmt, lldb-dap | `planned` |
| `python-development` | runtime, environments, LSP, formatter, debugger | uv, Pyright, Ruff, debugpy | `planned` |

Version owners и project metadata определены в
[ADR-0027](../decisions/0027-language-versions.md), а полный набор editor tools
— в [ADR-0028](../decisions/0028-language-tools.md). Одновременные владельцы
одного runtime и глобальные editor package managers запрещены.

## Ресурсы и входы

- Файлы: Docker client/daemon policy и отдельные конфиги каждого языка.
- Юниты: system `docker.service`/`docker.socket` включены; языковые профили не
  включают постоянные daemon по умолчанию.
- Facts: архитектура, virtualisation support, доступные project files.
- Preferences: активные языки, version strategy, container access model, editor integrations.
- Secrets: registry credentials, package tokens и signing keys хранятся вне репозитория.

## Привилегии и жизненный цикл

Пакеты и AUR build требуют подтверждения; включение `docker.socket` и добавление
пользователя в группу `docker` — отдельные привилегированные действия через
точечный `sudo`. Apply не глобализует project dependencies. Reload ограничен
daemon configuration. Rollback не удаляет images, volumes, source trees, package
caches и project environments.

## Проверка и приёмка

Doctor проверяет конфликтующие runtimes, версии, доступность package managers, Docker daemon/access, Compose/Buildx, а также соответствие Neovim LSP/formatter активным профилям. Приёмка каждого языка включает создание временного project-local окружения, запуск минимальной программы, форматирование и LSP health. Контейнерная приёмка запускает безвредный image и Compose-проект без изменения пользовательских данных.

Wayland mode: не применяется. Providers и security boundaries проверены по
официальным upstream-источникам 2026-07-22; профили остаются `planned` до
манифестов и приёмки.
