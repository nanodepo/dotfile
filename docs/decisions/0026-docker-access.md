# ADR-0026: Доступ к Docker daemon

Статус: `accepted`

Обновлено 2026-07-23: базовым provider выбран rootful Docker daemon с членством
пользователя в группе `docker`. Прежняя редакция выбирала rootless; см. раздел
«История».

## Контекст

Повседневная разработка на личной односерверной станции опирается на Docker и
Compose и не должна требовать `sudo` на каждую команду. Rootful daemon и членство
в группе `docker` дают эквивалент root-доступа — это осознанный компромисс для
одного доверенного пользователя, а не многопользовательского хоста. Rootless
режим на практике конфликтует с рабочим процессом станции: тома существующих
проектов лежат в rootful `/var/lib/docker`, а Laravel Sail и подобные стеки
публикуют привилегированные порты (80 и т.п.), недоступные rootless без
дополнительной настройки.

## Решение

Rootful Docker является базовым provider `container-runtime`. `docker.service`
и `docker.socket` включены (socket-activation допустима); CLI работает с
`default` context через `/var/run/docker.sock`. Пользователь состоит в группе
`docker` для workflow без per-command `sudo`.

Provider использует официальные packages `docker`, `docker-compose` и
`docker-buildx`. Rootless-специфичные зависимости (`slirp4netns`,
`fuse-overlayfs`, AUR `docker-rootless-extras`) и subordinate IDs не входят в
базовый состав.

Group membership `docker` считается root-equivalent и принимается явно: доступ к
daemon равнозначен root на хосте, поэтому container workloads не считаются
доверенной границей. Существующие images, volumes и `/var/lib/docker`
принадлежат rootful daemon и не мигрируются модулем.

Сетевой hardening — отдельная рекомендация, а не часть базового решения:
публикацию портов следует привязывать к `127.0.0.1`, когда доступ нужен только
локально, а host firewall остаётся отдельной подтверждаемой группой плана.

## Последствия

- Compose workflow работает без `sudo`; удобство куплено ценой root-equivalent
  группы, и это принято.
- Компрометация daemon или контейнера эквивалентна компрометации хоста; секреты
  и недоверенные образы обрабатываются соответственно.
- Doctor проверяет, что rootful daemon включён и пользователь в группе `docker`,
  и не трактует это как нарушение.
- Публикация портов на `0.0.0.0` без firewall остаётся замечанием hardening,
  которое закрывается отдельно и не блокирует provider.

## Альтернативы

- **Rootless Docker** (прежняя редакция) ограничивает компрометацию user
  namespace, но не видит rootful тома проектов, требует настройки для
  привилегированных портов и добавляет AUR/subuid границы — избыточное трение
  для личной станции.
- **Rootful через явный `sudo` без группы** сохраняет prompt, но усложняет
  ежедневный Compose workflow и project files.
- **Podman** имеет сильный rootless path, но не является выбранным Docker
  compatibility provider.

## История

- Первоначальная редакция (`accepted`) выбирала rootless Docker как единственный
  базовый provider: daemon в user namespace, `rootless` context и socket в
  `$XDG_RUNTIME_DIR`, пользователь вне группы `docker`, system
  `docker.service`/`docker.socket` отключены, зависимости `slirp4netns`,
  `fuse-overlayfs`, AUR `docker-rootless-extras` и subordinate IDs. Редакция от
  2026-07-23 заменила это на rootful daemon с группой `docker` как осознанный
  компромисс удобства/привилегий для доверенной односерверной станции.

## Источники

Проверено 2026-07-23: [Docker daemon attack surface](https://docs.docker.com/engine/security/),
[Docker на Arch](https://wiki.archlinux.org/title/Docker),
[Docker port publishing](https://docs.docker.com/engine/network/port-publishing/).
