# ADR-0011: Адаптер темы Qt

Статус: `accepted`

## Контекст

Qt 5 и Qt 6 должны работать нативно в Wayland и получать цвета из общей
семантической темы. Отдельная готовая Qt-палитра создала бы второй источник
цветов, а глобальный X11 fallback нарушил бы политику XWayland.

## Решение

Kvantum является provider визуального адаптера Qt. Адаптер проекта рендерит
Kvantum theme из semantic roles; `qt5ct` и `qt6ct` выбирают этот style и единые
font/icon preferences для соответствующей версии toolkit. Сессия задаёт
`QT_QPA_PLATFORM=wayland` без списка `xcb` fallback и
`QT_STYLE_OVERRIDE=kvantum` через единственного владельца окружения UWSM.

Официальные пакеты `kvantum` и `kvantum-qt5` предоставляют плагины Qt 6 и Qt 5.
Для Qt 5 устанавливается `qt5-wayland`. Начиная с Qt 6.10 клиентский Wayland
plugin входит в `qt6-base`; пакет `qt6-wayland` не является клиентской
зависимостью и не добавляется автоматически.

Приложение, которое не проходит native Wayland smoke check, получает частное
исключение по [ADR-0009](0009-xwayland-policy.md), а не меняет среду всей
сессии.

## Последствия

- Qt 5 и Qt 6 используют один рендер semantic roles, но отдельные toolkit
  selectors.
- Изменение session environment требует нового входа; приложения проверяются
  по фактическому backend.
- Конфиги Kvantum и `qt5ct`/`qt6ct` имеют одного module owner.

## Альтернативы

- **Breeze без адаптера** стабилен, но не выражает проектную Gruvbox-тему.
- **Только `qt5ct`/`qt6ct` palette** дублирует цветовую модель в двух файлах.
- **Глобальный `wayland;xcb`** скрывает XWayland fallback.

## Источники

Проверено 2026-07-22: [Kvantum](https://github.com/tsujan/Kvantum),
[`qt5-wayland`](https://archlinux.org/packages/extra/x86_64/qt5-wayland/),
[изменение состава `qt6-wayland` в Qt 6.10](https://archlinux.org/todo/qt6-wayland-dependency-cleanup/).
