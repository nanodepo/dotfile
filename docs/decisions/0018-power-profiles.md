# ADR-0018: Power profiles ноутбука

Статус: `accepted`

## Контекст

Laptop profile должен переключать поддерживаемые firmware/kernel power modes,
не запуская несколько конкурирующих policy daemons. Наличие батареи само по
себе не гарантирует platform profile driver.

## Решение

`power-profiles-daemon` из официального пакета Arch является provider
`power-profiles`. Он добавляется только laptop profile и публикует через D-Bus
реально доступные `power-saver`, `balanced` и `performance`; UI не изображает
профиль, которого нет в `Profiles`.

`tlp`, `auto-cpufreq`, `tuned-ppd` и другие владельцы той же policy не работают
одновременно. Discover проверяет firmware `platform_profile`, CPU driver и
список profiles. Если daemon не имеет подходящего driver, capability получает
`unsupported` с диагностикой вместо подмены sysfs-командами.

Enable system unit и изменение active profile являются отдельными
привилегированными действиями. По умолчанию выбирается `balanced`; временный
hold приложения не переписывает preference.

## Последствия

- Один D-Bus API обслуживает Waybar и power actions.
- Совместимость определяется facts и driver, а не моделью hostname.
- Desktop profile не получает daemon без laptop capability.

## Альтернативы

- **TLP** покрывает больше low-level knobs, но конкурирует за policy и требует
  hardware-specific tuning.
- **Прямые sysfs writes** скрывают driver compatibility и rollback.
- **Одновременный PPD и TLP** создаёт недетерминированное состояние.

## Источники

Проверено 2026-07-22: [power-profiles-daemon](https://upower.pages.freedesktop.org/power-profiles-daemon/),
[D-Bus API](https://upower.pages.freedesktop.org/power-profiles-daemon/gdbus-org.freedesktop.UPower.PowerProfiles.html),
[`power-profiles-daemon`](https://archlinux.org/packages/extra/x86_64/power-profiles-daemon/).
