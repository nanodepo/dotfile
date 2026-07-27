# Clipboard

Набор инструментов для управления буфером обмена в Wayland-сессии.

Включает:
- `wl-clipboard` — Wayland copy/paste утилиты (`wl-copy`, `wl-paste`);
- `cliphist` — менеджер истории буфера обмена (сохраняет текстовые и графические данные);
- `wl-clip-persist` — удержание буфера после закрытия приложения-источника.

## Два буфера

В Wayland их два, и они независимы:

- **CLIPBOARD** — обычный буфер: `Ctrl+C` / `Ctrl+V`, в терминале `Ctrl+Shift+C` / `Ctrl+Shift+V`.
- **PRIMARY** — выделение: заполняется автоматически, как только текст выделен мышью, вставляется средней кнопкой. Отдельный канал, к `Ctrl+C` отношения не имеет.

Содержимое обоих принадлежит приложению-источнику: композитор лишь сводит владельца с получателем, а сами данные запрашиваются у источника в момент вставки. Отсюда правило Wayland — закрыл окно, вставлять нечего.

## Архитектура

Модуль поднимает два user unit, оба привязаны к `graphical-session.target`:

| Unit | Что делает |
| --- | --- |
| `cliphist.service` | `wl-paste --watch cliphist store` — пишет каждое изменение CLIPBOARD в историю |
| `wl-clip-persist.service` | `wl-clip-persist --clipboard regular` — перехватывает владение буфером, поэтому содержимое переживает закрытие источника |

`wl-clip-persist` работает только с CLIPBOARD: upstream не советует брать PRIMARY, удержание выделения даёт побочные эффекты в части приложений. Совместная работа с историей заявлена самим upstream — cliphist остаётся рабочим.

Для выбора элемента из истории используется связка с dmenu-провайдером (например, `fuzzel`). Пример команды вызова для использования в горячих клавишах:

```bash
cliphist list | fuzzel -d | cliphist decode | wl-copy
```

В `hyprland.lua` этот вызов повешен на `SUPER + SHIFT + V`.

## Проверка

```bash
systemctl --user status cliphist.service wl-clip-persist.service
wl-paste --list-types            # CLIPBOARD
wl-paste --primary --list-types  # PRIMARY
```
