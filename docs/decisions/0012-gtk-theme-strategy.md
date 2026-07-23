# ADR-0012: Стратегия темы GTK

Статус: `accepted`

## Контекст

GTK 3, GTK 4 и libadwaita отличаются поверхностью настройки. GTK 3 нативно
загружает произвольную тему по имени, GTK 4 не принимает `gtk-theme-name` для
стилей и требует `@import` в пользовательском `gtk-4.0/gtk.css`, а libadwaita
принимает только dark preference и семантические accent/status colors через
поддерживаемые interfaces.

Ранняя редакция этого ADR предполагала проектный CSS adapter, рендерящий
ограниченный набор правил из semantic roles, без готовой темы. На практике
такой adapter не покрывал GTK 3 (Thunar и другие приложения оставались в
Adwaita), а GTK 4 adapter указывал на несуществующий путь. Поддержка
собственного adapter против приватных widget selectors оказалась дороже
ожидаемого выигрыша.

## Решение

GTK использует готовую тему `Gruvbox-Material-Dark` из пакета
`gruvbox-material-gtk-theme-git`, потому что её палитра совпадает с Gruvbox
Material проекта и покрывает GTK 2/3/4 одним источником.

Тема подключается по toolkit-специфичным каналам:

- **GTK 3** (`gtk-3.0/settings.ini`): `gtk-theme-name` и `gtk-icon-theme-name`
  = `Gruvbox-Material-Dark`, `gtk-application-prefer-dark-theme=1`. Это лечит
  Thunar и прочие GTK 3 приложения.
- **GTK 4** (`gtk-4.0/settings.ini` + `gtk-4.0/gtk.css`): те же toolkit
  settings плюс `@import` темы, поскольку GTK 4 не грузит тему по имени.
- **libadwaita**: dark preference и icon theme через gsettings
  (`org.gnome.desktop.interface`), выставляемые автозапуском Hyprland, для
  приложений, читающих настройки через `xdg-desktop-portal`.

Глобальная переменная `GTK_THEME` не устанавливается: upstream предназначает
её для отладки и она влияет на разные версии GTK неконтролируемо.

Иконочная тема `gruvbox-material-icon-theme-git` принадлежит отдельной
capability, но её имя совпадает с GTK-темой и задаётся теми же настройками.

## Последствия

- Единый источник палитры для GTK 2/3/4 — установленная тема, а не проектный
  adapter.
- Тема и иконки — внешняя AUR-зависимость; при её отсутствии приложения
  откатываются на Adwaita, поэтому пакеты входят в целевой provider.
- gsettings-значения не декларативны (живут в dconf), поэтому воспроизводятся
  автозапуском Hyprland при каждом старте сессии.
- При обновлении темы upstream возможна визуальная регрессия — проверяется
  smoke-тестом на Thunar и одном libadwaita приложении.

## Альтернативы

- **Проектный CSS adapter из semantic roles** (прежнее решение) — единый
  источник цвета, но не покрывал GTK 3 и зависел от приватных widget selectors.
- **`GTK_THEME=...` в сессии** влияет на разные версии GTK и предназначен для
  debugging.
- **Полный restyle libadwaita** зависит от нестабильной внутренней структуры.

## Источники

Проверено 2026-07-23: [GTK CSS properties](https://docs.gtk.org/gtk4/css-properties.html),
[GTK runtime variables](https://docs.gtk.org/gtk4/running.html),
[`color-scheme` preference](https://docs.gtk.org/gtk4/property.Settings.gtk-application-prefer-dark-theme.html).
