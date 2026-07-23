# Workbench

Workbench предоставляет быстрый терминальный контур для повседневной работы и восстановления системы.

## Целевые провайдеры

| Возможность | Провайдер | Пакет | Этап | Статус |
|---|---|---|---|---|
| `terminal` | Foot | `foot` | `session` | `planned` |
| `interactive-shell` | Fish | `fish` | `session` | `planned` |
| `text-editor` | Neovim | `neovim` | `workstation` | `planned` |
| `version-control` | Git | `git` | `bootstrap` | `planned` |
| `cli-toolkit` | ripgrep, fd, fzf, jq и минимальные системные утилиты | официальные пакеты | `workstation` | `planned` |

## Выбор и зависимости

Foot даёт лёгкий native Wayland terminal. Fish отвечает за интерактивный UX, но не становится языком системных скриптов. Neovim остаётся расширяемым редактором, а языковая поддержка подключается профилями Development. Git identity и signing не выводятся из машины и поступают как preferences/secrets.

Workbench зависит от font stack и темы. Shell PATH имеет одного владельца; generated state Fish и кэши редактора не принадлежат репозиторию.

## Ресурсы и входы

- Файлы: конфиги Foot, Fish, Neovim и Git; скрипты только с явным владельцем.
- Юниты: отсутствуют по умолчанию.
- Facts: доступные binaries, shell entry, terminal capabilities.
- Preferences: prompt, aliases, editor behavior, Git defaults.
- Secrets: signing keys, credentials и приватная Git identity поступают извне.

## Привилегии и жизненный цикл

Пользовательские конфиги применяются без `sudo`, пакеты устанавливаются после подтверждения. Foot/Fish/Neovim читают конфигурацию при новом процессе; живой shell не мутируется скрытно. Rollback не удаляет плагины, историю shell, репозитории или credentials.

## Проверка и приёмка

Doctor проверяет единственный PATH policy, отсутствие битых aliases, исполнимость scripts, корректный Nerd Font, загрузку Neovim без ошибок, доступность formatter/LSP только для активных языковых профилей и отсутствие секретов в управляемых файлах.

Приёмка: из чистой Session открывается Foot; Fish даёт рабочий prompt и команды; Neovim запускается без ошибок; Git работает после внешнего задания identity; новый terminal получает одинаковое окружение.

Wayland mode: Foot native, остальные инструменты не зависят от display backend.
Providers проверены по официальным upstream-источникам 2026-07-22; модули
остаются `planned` до манифестов и приёмки.
