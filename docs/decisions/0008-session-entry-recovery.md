# ADR-0008: Вход в сессию и recovery

Статус: `accepted`

## Контекст

Графический вход не должен добавлять обязательный display manager или закрывать
TTY при сбое Hyprland, UWSM либо desktop shell. UWSM остаётся владельцем
жизненного цикла Wayland-сессии.

## Решение

Session запускается из login shell на `tty1` через защищённую последовательность
`uwsm check may-start` и `exec uwsm start hyprland.desktop`. Display manager не
входит ни в один базовый профиль, его package и system unit отсутствуют в
desired state.

Остальные getty остаются независимыми. Основной recovery entry — вход обычного
пользователя в `tty2` или другую доступную TTY, чтение checkpoint и journal,
затем ручной запуск диагностики. Desktop shell, portal, panel, wallpaper,
notification daemon и пользовательские приложения не являются предусловиями
TTY, UWSM или recovery terminal.

Конфигурация автозапуска принадлежит session-entry provider и срабатывает только
для локального интерактивного входа на `tty1`, когда `uwsm check may-start`
разрешает новый сеанс. Выход из Hyprland завершает UWSM-сеанс и возвращает
`tty1` к getty.

## Последствия

- Session не устанавливает и не включает SDDM, greetd или другой display
  manager.
- Secret-service provider объявляет PAM-интеграцию для auto-unlock при TTY
  login; изменение `/etc/pam.d/login` является отдельной привилегированной
  группой плана.
- Изменение login shell, getty или session-entry файла показывается отдельной
  подтверждаемой группой плана с rollback; системные пути дополнительно требуют
  повышенных прав.
- Приёмка включает login на `tty1`, чистый logout, параллельный вход на `tty2`
  и recovery при намеренно недоступном desktop shell.
- SSH и live media остаются дополнительными путями ниже границы обычной
  Session, но не заменяют обязательную TTY.

## Альтернативы

- **Display manager** даёт графический chooser и greeter, но добавляет
  привилегированный daemon и ещё одну точку отказа до recovery terminal.
- **Запуск Hyprland напрямую без UWSM** теряет выбранную границу systemd user
  lifecycle и единое окружение сессии.
- **Автозапуск на любой TTY** мешает параллельной диагностике и создаёт цикл
  перезапуска при ошибке compositor.
