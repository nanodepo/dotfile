# ADR-0009: Политика XWayland

Статус: `accepted`

## Контекст

Некоторые desktop applications ещё требуют X11, но глобальный XWayland
fallback скрывает фактический backend и переносит legacy trust model в базовую
сессию. Системные компоненты и обязательные пользовательские сценарии должны
иметь проверяемый Wayland path.

## Решение

XWayland является опциональным совместимым provider, а не частью обязательной
Session. Resolver добавляет `xorg-xwayland`, только когда активный модуль имеет
режим `xwayland` и объявляет:

- сценарий, который не проходит в native Wayland;
- package и desktop entry, запускаемые через fallback;
- ограничения HiDPI, clipboard, drag-and-drop, input и sandbox;
- способ подтвердить реальный backend;
- условие удаления исключения.

Compositor, terminal, launcher, lock/idle, portal backends, polkit agent,
notification daemon и desktop shell обязаны работать native Wayland. Глобальные
переменные, принуждающие приложения к X11, запрещены. Частный X11 flag живёт в
модуле приложения.

Диагностика сопоставляет compositor client list с процессом и desktop entry;
`WAYLAND_DISPLAY` процесса или наличие XWayland не доказывает backend
приложения. Для scaled outputs политика не включает глобальный
`force_zero_scaling`: исключение выбирает настройку и проверяет читаемость в
своём smoke-сценарии.

Fallback удаляется, когда поддерживаемый пакет проходит все критерии модуля в
native Wayland и активным профилям больше не нужен X11 client. Если XWayland
нужен системному компоненту или нарушает обязательный security scenario,
provider получает `unsupported`, а план останавливается.

## Последствия

- XWayland увеличивает поверхность доверия: его clients разделяют модель X11
  внутри одного X server и не считаются эквивалентными Wayland isolation.
- Каждый fallback виден в plan и verification report по имени модуля.
- Doctor сообщает необъявленные XWayland clients и установленный
  `xorg-xwayland`, когда ни один активный provider его не требует.
- Удаление package выполняется отдельным планом после проверки reverse
  dependencies.

## Альтернативы

- **XWayland всегда включён** повышает совместимость, но скрывает регрессии
  native backend и создаёт пакет без активного владельца.
- **Полный запрет XWayland** исключает приложения, для которых ещё нет
  равноценного Wayland path.
- **Глобальный toolkit fallback** не позволяет связать исключение с модулем и
  проверить его удаление.

