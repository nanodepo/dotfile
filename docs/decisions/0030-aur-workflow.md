# ADR-0030: AUR workflow

Статус: `accepted`

## Контекст

AUR содержит пользовательские PKGBUILD, которые выполняют код при сборке.
Helper может ускорить получение и обновление recipes, но не повышает их
доверие и не должен быть обязательным bootstrap dependency.

## Решение

Официальный ручной workflow является обязательным и всегда доступным:

1. установить `base-devel` из официального repository;
2. получить AUR Git repository как обычный пользователь;
3. просмотреть `PKGBUILD`, `.install`, patches, sources, checksums,
   `validpgpkeys` и diff с принятой revision;
4. собрать `makepkg --syncdeps` без root;
5. проверить package metadata и установить точный artifact через подтверждённый
   `pacman -U`.

Paru является опциональным helper provider и сам устанавливается этим ручным
workflow из AUR package `paru`. Его review mode включён; helper показывает diff
до сборки и не запускается как безусловный `paru -Syu` внутри system upgrade.
Ошибка helper воспроизводится ручным `makepkg` до классификации package issue.

Каждый AUR package имеет module owner, upstream URL, принятую recipe revision и
условие удаления. Helper не выполняет auto-confirm, не строит как root и не
заменяет полную Arch upgrade policy.

## Последствия

- Bootstrap и recovery не зависят от helper.
- AUR review остаётся человеческой trust decision на каждом изменении recipe.

## Альтернативы

- **Yay** функционален, но Paru предоставляет явный review-oriented workflow;
  ни один helper не становится доверенным источником.
- **Только helper** не даёт обязательного fallback.
- **Собственный binary repository** требует signing, rebuild и отдельного
  владельца supply chain.

## Источники

Проверено 2026-07-22: [AUR](https://wiki.archlinux.org/title/Arch_User_Repository),
[`makepkg`](https://wiki.archlinux.org/title/Makepkg),
[Paru](https://github.com/Morganamilo/paru),
[`paru` в AUR](https://aur.archlinux.org/packages/paru).
