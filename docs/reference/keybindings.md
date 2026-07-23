# Канонические действия и клавиши

Клавиатурная схема начинается с действий, а не с команд конкретных программ.
Точное выражение бинда и команда провайдера выводятся из выбранного модуля и
его спецификации. Эта таблица задаёт стабильные action ID и целевые жесты по
умолчанию; профиль вправе заменить жест без переименования действия.

## Система и запуск

| Action ID | Целевой жест | Результат |
|---|---|---|
| `system.launcher` | `SUPER+SPACE` | открыть launcher |
| `system.terminal` | `SUPER+RETURN` | открыть terminal |
| `system.files` | `SUPER+E` | открыть file manager |
| `system.browser` | `SUPER+B` | открыть browser |
| `system.clipboard` | `SUPER+SHIFT+V` | открыть историю clipboard |
| `system.lock` | `SUPER+L` | немедленно заблокировать сеанс |
| `system.power` | `SUPER+ESCAPE` | открыть power menu с подтверждением |
| `system.notifications` | `SUPER+N` | открыть центр или историю уведомлений, если провайдер поддерживает |

## Окна и рабочие пространства

| Action ID | Целевой жест | Результат |
|---|---|---|
| `window.close` | `SUPER+Q` | закрыть активное окно |
| `window.fullscreen` | `SUPER+F` | переключить fullscreen |
| `window.float` | `SUPER+V` | переключить floating |
| `window.focus.left/down/up/right` | `SUPER+H/J/K/L` | переместить фокус |
| `window.move.left/down/up/right` | `SUPER+SHIFT+H/J/K/L` | переместить окно |
| `workspace.select.1…9` | `SUPER+1…9` | перейти на рабочее пространство |
| `workspace.move.1…9` | `SUPER+SHIFT+1…9` | перенести окно |
| `workspace.previous/next` | `SUPER+mouse_wheel` | перейти к соседнему рабочему пространству |

## Снимки и медиа

| Action ID | Целевой жест | Результат |
|---|---|---|
| `capture.region` | `PRINT` | выбрать область и сохранить снимок |
| `capture.output` | `SHIFT+PRINT` | снять активный output |
| `capture.window` | `SUPER+PRINT` | снять активное окно |
| `media.volume.up/down/mute` | аппаратные audio keys | изменить громкость текущего sink |
| `media.mic.mute` | аппаратная mic key | переключить microphone mute |
| `media.play/next/previous` | аппаратные media keys | управлять активным MPRIS player |
| `display.brightness.up/down` | аппаратные brightness keys | изменить яркость встроенного дисплея |

## Правила адаптера

- Критичное действие не зависит от shell parsing; команда хранится как
  аргументы там, где формат провайдера это позволяет.
- Power action (`shutdown`, `reboot`, `logout`, `suspend`) всегда требует
  отдельного выбора, а необратимый вариант — подтверждения.
- Lock доступен независимо от panel и launcher.
- Media keys работают без фокуса на конкретном приложении.
- Приложение запускается через session-aware механизм выбранного профиля;
  для UWSM-сеанса GUI-команда не обходит его lifecycle без причины.
- Один жест имеет одно глобальное действие. Конфликт профилей останавливает
  разрешение конфигурации.
- Документация пользователя генерируется из разрешённой таблицы действий, а
  не поддерживается вручную параллельно конфигу.

После применения агент проверяет каждое обязательное действие профиля и
указывает пропущенные hardware-specific действия в отчёте.
