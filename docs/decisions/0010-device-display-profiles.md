# ADR-0010: Form factor и дисплеи

Статус: `accepted`

## Контекст

Подключённые outputs, connector names и наличие батареи меняются независимо от
назначения рабочей станции. Переносимый профиль не может содержать геометрию
одного host или считать внешний monitor постоянным.

## Решение

Проект поддерживает physical `laptop` и `desktop`, а также single-monitor и
multi-monitor layouts.

`laptop` выбирается по chassis/battery/internal-panel facts и добавляет
capabilities батареи, подсветки, lid handling и power profiles. Docked laptop
остаётся `laptop`. `desktop` выбирается для стационарной машины и не получает
laptop-only capabilities без обнаруженного устройства. Неоднозначный form
factor становится явным вопросом resolve, а не hostname override.

Количество outputs и layout являются runtime facts и локальными preferences,
а не профилями `single-monitor` или `dual-monitor`. Базовое правило активирует
неизвестный output в preferred mode, размещает его автоматически и использует
scale 1. Явный layout связывается со стабильным описанием output, когда оно
доступно; connector name и геометрия конкретной машины не попадают в общий
канон. HiDPI scale, primary output, orientation и workspace placement хранятся
в локальном preference.

Hotplug не требует перерендера общего профиля. При исчезновении output окна и
рабочие пространства остаются доступными на оставшемся output. Если ни один
output не активируется, recovery использует минимальное правило одного
обнаруженного output и сохраняет TTY.

## Последствия

- Discover собирает chassis, battery, backlight и полный список outputs с
  mode, scale и стабильным описанием.
- Fixtures и приёмка покрывают laptop, desktop, single-monitor, multi-monitor,
  hotplug и изменение connector names.
- Display preference хранится в локальном входе без username, hostname и
  секретов; generated report может содержать наблюдаемую схему текущего
  прогона.
- Hardware-specific workaround принадлежит provider и имеет условие снятия.

## Альтернативы

- **Host profile с двумя именованными outputs** точно повторяет одну машину,
  но ломается при dock, hotplug и смене connector names.
- **Отдельные single/dual-monitor profiles** кодируют текущий факт как
  постоянное назначение системы.
- **Только автоматический scale** переносимее, но даёт непредсказуемую
  плотность и XWayland UX на смешанных DPI.

