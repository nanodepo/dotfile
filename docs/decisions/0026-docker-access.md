# ADR-0026: Доступ к Docker daemon

Статус: `accepted`

## Контекст

Rootful Docker daemon и membership в `docker` group дают эквивалент root
доступа. Повседневная разработка не должна требовать `sudo` для каждого
container command, но удобство не должно скрывать host privilege.

## Решение

Rootless Docker является единственным базовым provider `container-runtime`.
Daemon работает user unit в отдельном user namespace, а CLI использует
именованный `rootless` context и socket в `$XDG_RUNTIME_DIR`. Пользователь не
добавляется в `docker` group, system `docker.service` и `docker.socket` должны
быть disabled.

Provider использует `docker`, `docker-compose`, `docker-buildx`, AUR package
`docker-rootless-extras` и официальные dependencies `slirp4netns`,
`fuse-overlayfs`/поддерживаемый native overlay и subordinate IDs. Изменение
`/etc/subuid` и `/etc/subgid` — отдельная привилегированная группа плана;
диапазон вычисляется из observed state и не хардкодится.

Rootless limitations проверяются до выбора profile: privileged containers,
host networking, low ports, device access и некоторые storage drivers могут
потребовать другой provider. Такой проект получает явное исключение или
отдельный rootful ADR; молчаливый fallback запрещён. Linger не включается без
потребности запуска daemon до login.

## Последствия

- Компрометация daemon ограничена user namespace, но container workloads не
  считаются доверенными.
- Rootless extras добавляет AUR boundary и проходит общий review workflow.
- Существующие rootful images/volumes не мигрируются и не удаляются модулем.

## Альтернативы

- **Rootful + `docker` group** удобен, но group является root-equivalent.
- **Rootful через явный `sudo`** сохраняет prompt, но усложняет project files и
  ежедневный Compose workflow.
- **Podman** имеет сильный rootless path, но не является выбранным Docker
  compatibility provider.

## Источники

Проверено 2026-07-22: [Docker rootless mode](https://docs.docker.com/engine/security/rootless/),
[Docker daemon attack surface](https://docs.docker.com/engine/security/),
[Docker на Arch](https://wiki.archlinux.org/title/Docker).
