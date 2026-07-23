# plan.md

## Цель

Единый необязательный `dev` bundle расширяет общую настройку выбранными
языковыми toolchains, editor tools и rootless Docker. Каждый runtime и
инструмент имеет одного владельца, а проектные зависимости остаются внутри
проектов.

## Контекст

- `scripts/install-dev-tools.sh` устанавливает все официальные пакеты через
  Paru, включает system `docker.service`, добавляет пользователя в группу
  `docker` и выполняет глобальный `sudo npm install -g`.
- ADR 0026 требует rootless Docker, отключённые system Docker units и
  отсутствие пользователя в группе `docker`.
- ADR 0027 выбирает `uv`, `fnm`, Go toolchain selection, `rustup` и Arch PHP
  владельцами языковых версий.
- ADR 0028 выбирает Pyright/Ruff/debugpy, TypeScript LS с workspace
  TypeScript и project-local Prettier, gopls/goimports/Delve,
  rust-analyzer/rustfmt/lldb-dap и Phpactor/PHP CS Fixer/Xdebug.
- `dot_config/nvim/lua/plugins/lsp.lua` включает Intelephense вместо Phpactor,
  а `format.lua` использует Black/Isort и глобальный Prettier вместо
  принятого набора.
- Официальные Arch packages доступны для основной части runtimes и tooling;
  `docker-rootless-extras` и Phpactor добавляют отдельные внешние границы.

## Решения

- Для личной станции существует один bundle `dev`, а не переключаемая матрица
  языковых профилей. Его состав остаётся разделённым комментариями по языкам
  в общем package state.
- System packages, toolchain components, uv tools и project-local
  dependencies не смешиваются. Каждая группа применяет только свой
  поддерживаемый manager без `sudo npm -g`, Composer global или `pip --user`.
- Neovim ожидает принятые executable и предпочитает workspace/project
  binaries там, где инструмент принадлежит проекту.
- Настройка rootless Docker является отдельной привилегированной стадией:
  subordinate IDs вычисляются из фактического состояния, rootless context
  проверяется до отключения rootful daemon и изменения membership.
- Existing rootful images, volumes и `/var/lib/docker` не перемещаются и не
  удаляются.

## Фазы

### Фаза 1: Языковые владельцы и editor tooling

- [ ] `workstation plan dev` и `workstation apply dev` используют общий
      package workflow и показывают system packages отдельно от user/toolchain
      действий.
- [ ] Python, JavaScript/TypeScript, Go, Rust и PHP получают ровно одного
      владельца версии согласно ADR 0027.
- [ ] LSP, formatter и debugger каждого языка соответствуют ADR 0028;
      пользовательские инструменты с сетевой установкой имеют явный источник
      и фиксируемую version preference.
- [ ] Neovim подключает принятые executable, использует project-local
      TypeScript/Prettier и PHP CS Fixer и не требует глобальных npm или
      Composer tools.

### Фаза 2: Rootless Docker

- [ ] План показывает пакеты rootless Docker, фактические `/etc/subuid` и
      `/etc/subgid`, system Docker units, группу пользователя и существующие
      Docker contexts до изменений.
- [ ] Подтверждённая настройка создаёт корректные subordinate ID ranges и
      rootless user service/context без хардкодинга диапазона и без linger по
      умолчанию.
- [ ] Безвредная проверка Docker, Compose и Buildx через rootless socket
      проходит до отключения rootful system units.
- [ ] Отключение system Docker и выход пользователя из группы `docker`
      являются отдельным подтверждаемым действием и не затрагивают rootful
      data.

### Фаза 3: Повторяемость bundle

- [ ] Повторный `plan dev` различает готовое состояние, отсутствующие
      toolchain components и project-local инструменты, которые workstation
      не должна устанавливать.
- [ ] Doctor проверяет выбранные runtime owners, editor executable и rootless
      Docker без запуска постоянных языковых daemon.
- [ ] Старый `install-dev-tools.sh` не остаётся альтернативным путём,
      возвращающим rootful Docker или глобальный npm state.

## Хвосты

- Dependencies и виртуальные окружения конкретных проектов остаются в их
  manifest/lock-файлах.
- Миграция rootful Docker images/volumes требует отдельного плана пользователя.
- Сетевые загрузки `uv`, `fnm`, Go и `rustup` выполняются только после
  подтверждения и не являются частью основного workstation bundle.
