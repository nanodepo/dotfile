# ADR-0021: PDF viewer

Статус: `accepted`

## Контекст

Workstation нужен быстрый PDF viewer с keyboard navigation, search, links и
printing, который не вводит полный desktop suite.

## Решение

Zathura с MuPDF backend из официальных пакетов `zathura` и
`zathura-pdf-mupdf` является provider `pdf-viewer`. MIME defaults назначают
его для PDF, а прочие форматы backend не перехватывает без отдельной
preference.

Zathura запускается native GTK/Wayland, получает theme через GTK adapter и
открывает внешние URI через XDG. Doctor проверяет фактический backend,
desktop entry, MIME и открытие локального fixture; PDF не получает сетевой
доступ от модуля.

## Последствия

- Viewer остаётся небольшим и keyboard-first.
- MuPDF является отдельной parser attack surface и обновляется полной Arch
  транзакцией.
- Печать появляется только при активной printing capability.

## Альтернативы

- **Evince** лучше интегрирован с GNOME, но добавляет более широкий GNOME
  context.
- **Okular** функциональнее, но тянет KDE framework surface.
- **Browser как PDF viewer** смешивает локальные документы с browser profile.

## Источники

Проверено 2026-07-22: [Zathura](https://pwmt.org/projects/zathura/),
[`zathura`](https://archlinux.org/packages/extra/x86_64/zathura/),
[`zathura-pdf-mupdf`](https://archlinux.org/packages/extra/x86_64/zathura-pdf-mupdf/).
