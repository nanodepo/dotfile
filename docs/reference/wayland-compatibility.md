# Wayland-совместимость

Каждый графический провайдер получает один режим совместимости:

| Режим | Критерий |
|---|---|
| `native` | работает через Wayland и поддерживает нужные протоколы без XWayland |
| `portal` | использует XDG Desktop Portal для sandbox и desktop integration |
| `xwayland` | работает через XWayland как осознанный fallback |
| `unsupported` | не обеспечивает обязательный сценарий профиля |

Native Wayland предпочтителен, но выбирается по пользовательскому результату,
а не только по строке backend. XWayland допустим для приложения, если fallback
зафиксирован в модуле, не ломает безопасность и не подменяет системный
компонент Wayland-сессии. Package `xorg-xwayland` имеет владельца только при
активном исключении; полный контракт находится в
[ADR-0009](../decisions/0009-xwayland-policy.md).

## Базовый стек session

| Возможность | Требуемая интеграция | Проверка результата |
|---|---|---|
| lifecycle | Hyprland запускается через UWSM и связывается с systemd user session | активен `graphical-session.target`, корректны start/exit |
| screen sharing | XDG Desktop Portal Hyprland, PipeWire | приложение получает выбор output/window и видеопоток |
| file picker | GTK portal fallback вместе с XDPH | sandboxed и portal-aware приложение открывает диалог |
| audio/video | PipeWire и WirePlumber | playback, capture и смена device работают |
| authorization | активный polkit agent | GUI-запрос показывает диалог и возвращает результат |
| notifications | один notification daemon владеет D-Bus именем | тестовое уведомление отображается и закрывается |
| Qt | Qt Wayland backend | приложение не уходит в XWayland без объявленного fallback |
| fonts | основной UI font и отдельный набор symbol glyphs | текст, emoji и status icons отображаются без tofu |
| lock/idle | Wayland lock protocol и idle provider | ручная и автоматическая блокировка переживают suspend |
| clipboard | Wayland clipboard и выбранная persistence policy | данные доступны по объявленному сценарию после закрытия источника |

XDPH не предоставляет file picker, поэтому session profile включает совместимый
GTK backend. Одновременное наличие backend ещё не доказывает правильный выбор:
проверяются portal configuration, D-Bus activation и environment UWSM.

## Карточка приложения

Страница графического модуля фиксирует:

- выбранный backend и способ его обнаружения;
- обязательные Wayland protocols;
- использование portals;
- XWayland fallback и его ограничения;
- поведение clipboard, drag-and-drop, input methods и HiDPI;
- screen sharing или screen capture, если применимо;
- smoke-сценарий и известное ограничение текущей версии.

Проверка не ограничивается `WAYLAND_DISPLAY`: агент подтверждает реальный
backend средствами приложения или compositor clients list.

## Политика окружения

Переменные сеанса принадлежат session profile и передаются через UWSM/systemd.
Глобальная переменная, принуждающая backend всех приложений, допускается только
если она безопасна для всего выбранного набора. Частное исключение живёт в
адаптере приложения.

Список источников и дата проверки находятся в
[`upstream-sources.md`](upstream-sources.md).
