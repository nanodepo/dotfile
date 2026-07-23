# ADR-0012: Стратегия темы GTK

Статус: `accepted`

## Контекст

GTK 3, GTK 4 и libadwaita отличаются поверхностью настройки. Готовая Gruvbox
theme из AUR содержит собственную палитру и не может быть вторым владельцем
цветов проекта.

## Решение

GTK использует проектный CSS adapter, который рендерит ограниченный набор
стабильных правил из semantic roles отдельно в `gtk-3.0/gtk.css` и
`gtk-4.0/gtk.css`. Toolkit settings задают общий font, icon theme, cursor и
`org.gnome.desktop.interface color-scheme=prefer-dark`; глобальная переменная
`GTK_THEME` не устанавливается, поскольку upstream предназначает её для
отладки.

Adapter не копирует чужую GTK theme и не переопределяет внутренние selectors
приложений. Для libadwaita канон гарантирует dark preference и семантические
accent/status colors только через поддерживаемые interfaces; приложение,
которое намеренно не принимает произвольную тему, сохраняет upstream widgets.

Пакеты `gruvbox-gtk-theme-git`, `gruvbox-plus-icon-theme` и
`gtk-engine-murrine` не входят в целевой provider. Icon theme принадлежит
отдельной capability и не добавляет палитру GTK.

## Последствия

- Единственный цветовой источник остаётся в theme model.
- GTK 3 и GTK 4 получают разные синтаксические adapters при общих roles.
- При обновлении toolkit CSS adapter проверяется визуальными fixtures и smoke
  test, потому что приватные widget selectors не являются контрактом.

## Альтернативы

- **Готовая Gruvbox GTK theme** быстрее, но создаёт независимую палитру и AUR
  boundary.
- **`GTK_THEME=...` в сессии** влияет на разные версии GTK и предназначен для
  debugging.
- **Полный restyle libadwaita** зависит от нестабильной внутренней структуры.

## Источники

Проверено 2026-07-22: [GTK CSS properties](https://docs.gtk.org/gtk4/css-properties.html),
[GTK runtime variables](https://docs.gtk.org/gtk4/running.html),
[`color-scheme` preference](https://docs.gtk.org/gtk4/property.Settings.gtk-application-prefer-dark-theme.html).
