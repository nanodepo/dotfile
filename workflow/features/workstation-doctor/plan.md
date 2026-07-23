# plan.md

## Цель

Единая read-only команда собирает небольшой набор практических проверок
станции и возвращает понятный итоговый статус. Реализация остаётся обычным
Bash-скриптом с явным списком проверок и не вводит систему плагинов или
манифестный движок.

## Контекст

- В `scripts/` нет общей точки диагностики; документация упоминает только
  `bash -n`, `chezmoi doctor` и `chezmoi diff`.
- Конфиги требуют Chezmoi, Hyprland/UWSM, systemd user services, portals,
  PipeWire/WirePlumber, NetworkManager и набора пользовательских команд.
- `docs/modules/operations.md` определяет doctor как read-only операцию.
- Development-провайдеры являются необязательными и описаны отдельно в
  `docs/modules/development.md`.

## Решения

- Команда доступна как `./scripts/workstation doctor`; функции остаются в
  одном скрипте, пока их размер не мешает чтению.
- Вывод использует три уровня: `OK`, `WARN` и `FAIL`. Отсутствие обязательной
  возможности даёт ненулевой exit code; недоступная необязательная или
  неприменимая проверка даёт предупреждение.
- Проверки являются явными и стабильными: доступность команд, Chezmoi target
  state, failed units, состояние активной сессии и выбранных необязательных
  development-возможностей.
- Session-specific проверки пропускаются с понятным сообщением вне активной
  Hyprland/UWSM-сессии. Doctor не запускает и не перезапускает сервисы.
- Диагностика не читает `module.toml`, не обращается к сети и не требует
  `sudo`.

## Шаги

- [ ] `scripts/workstation` принимает `doctor`, показывает справку для
      неизвестной команды и вычисляет корень репозитория независимо от
      текущего каталога.
- [ ] Базовые проверки охватывают Bash, Arch/pacman, Chezmoi, ожидаемые
      target paths и отсутствие неразрешённых шаблонных маркеров.
- [ ] Desktop-проверки охватывают обязательные команды, failed system/user
      units, UWSM graphical session, Hyprland config errors, portals,
      notifications, PipeWire/WirePlumber и выбранные session units.
- [ ] Doctor обнаруживает конфликт Dunst/Mako, rootful Docker unit или
      membership в группе `docker` и сообщает о них без исправления.
- [ ] Development-проверки запускаются только для установленного/выбранного
      dev bundle и проверяют владельцев runtimes, LSP/formatter и Docker
      context без создания проектов или контейнерных данных.
- [ ] Итоговый exit code и краткая сводка различают рабочую станцию,
      предупреждения и обязательные неисправности; повторный запуск не меняет
      файловую систему или состояние units.

## Хвосты

- `workstation-setup` добавляет команды `plan` и `apply` в ту же точку входа.
- `system-update-workflow` вызывает doctor как post-check.
- Полные behavior-тесты и документация команды принадлежат downstream-этапам
  `test` и `docs`.
