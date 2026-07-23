# ADR-0008: Вход в сессию и recovery

Статус: `accepted`

Обновлено 2026-07-23: display manager (SDDM) выбран провайдером входа. UWSM
по-прежнему владеет жизненным циклом Wayland-сессии. Прежняя редакция запрещала
любой display manager; см. раздел «История».

## Контекст

Графический вход не должен закрывать TTY при сбое Hyprland, UWSM либо desktop
shell и не должен подменять собой владельца сессии. UWSM остаётся владельцем
жизненного цикла Wayland-сессии независимо от того, как выполнен вход. Выбранный
display manager обязан предлагать запись сессии, которую запускает и которой
управляет UWSM, а не запуск Hyprland напрямую.

## Решение

Провайдером входа является SDDM. Он входит в базовый профиль (package и
`sddm.service` в desired state) и показывает greeter с выбором сессии. Канонической
записью входа является управляемая UWSM сессия `Hyprland (uwsm-managed)`
(`hyprland-uwsm.desktop`): она поднимает `graphical-session.target`, к которому
привязаны все пользовательские units. Запуск Hyprland напрямую
(`start-hyprland`/`hyprland.desktop`) не является поддерживаемым входом, так как
не даёт UWSM-сессию и оставляет `graphical-session.target` неактивным.

Остальные getty остаются независимыми. Основной recovery entry — вход обычного
пользователя в `tty2` или другую доступную TTY, чтение checkpoint и journal,
затем ручной запуск диагностики. Desktop shell, portal, panel, wallpaper,
notification daemon и пользовательские приложения не являются предусловиями
TTY, UWSM или recovery terminal. При сбое SDDM или самой сессии независимая TTY
остаётся путём восстановления.

Выход из Hyprland завершает UWSM-сеанс (`uwsm stop`) и возвращает управление
SDDM greeter.

## Последствия

- Session устанавливает и включает SDDM; тема и конфигурация — отдельная
  привилегированная группа плана (`scripts/setup-sddm.sh`).
- При входе необходимо выбирать сессию `Hyprland (uwsm-managed)`; doctor
  проверяет активность `graphical-session.target` и помечает вход вне UWSM как
  ошибку.
- Secret-service provider объявляет PAM-интеграцию для auto-unlock; изменение
  соответствующего `/etc/pam.d/*` является отдельной привилегированной группой
  плана.
- Изменение login shell, getty, SDDM или session-entry файла показывается
  отдельной подтверждаемой группой плана с rollback; системные пути
  дополнительно требуют повышенных прав.
- Приёмка включает login через SDDM в `Hyprland (uwsm-managed)`, чистый logout,
  параллельный вход на `tty2` и recovery при намеренно недоступном desktop shell
  или display manager.
- SSH и live media остаются дополнительными путями ниже границы обычной
  Session, но не заменяют обязательную TTY.

## Альтернативы

- **TTY-only вход без display manager** (прежняя редакция) убирает
  привилегированный greeter daemon, но требует ручного автозапуска в login shell
  и не даёт графический chooser сессий/пользователей.
- **Запуск Hyprland напрямую без UWSM** теряет выбранную границу systemd user
  lifecycle и единое окружение сессии; поэтому используется только
  uwsm-managed запись.
- **greetd вместо SDDM** легче, но SDDM уже интегрирован с темой Gruvbox и Qt
  окружением станции.

## История

- Первоначальная редакция (`accepted`) запрещала любой display manager: вход
  выполнялся из login shell на `tty1` через `uwsm check may-start` и
  `exec uwsm start hyprland.desktop`, а SDDM/greetd отсутствовали в desired
  state. Редакция от 2026-07-23 заменила это на вход через SDDM с обязательной
  uwsm-managed записью сессии, сохранив UWSM владельцем жизненного цикла и TTY
  как путь recovery.
