# plan.md

## Цель

Конфигурация сессии следует принятым desktop-решениям и использует UWSM с
systemd user lifecycle для долгоживущих процессов. Hyprland хранит compositor
policy и бинды, но не дублирует управление сервисами или окружением.

## Контекст

- `docs/decisions/0001-ui-stack.md` выбирает Hyprland, UWSM, Waybar и systemd
  user units; ADR 0002–0004 выбирают Fuzzel, Mako и Thunar.
- `dot_config/hypr/hyprland.lua` запускает Hyprpaper, Mako, Hypridle,
  clipboard watchers и Eww напрямую, хотя для части компонентов уже есть
  unit-файлы.
- `dot_config/dunst/` и `dot_config/wofi/` сосуществуют с активными Mako и
  Fuzzel.
- Бинды Hyprland ссылаются на Nemo, нестандартный путь Foot и Waybar toggle,
  а также на `hyprshot`, `brightnessctl`, `wpctl` и приложения, которые
  должны быть отражены в составе станции.
- `dot_config/uwsm/env-hyprland` дублирует переменные из Hyprland и содержит
  незакавыченное значение `wayland;xcb`.
- `dot_config/hypr/hyprpaper.conf` объявляет systemd-владение процессом, но
  Hyprland также запускает его напрямую.
- Большой Eww dashboard и его unit являются содержательной персональной
  конфигурацией, а не альтернативой Waybar.

## Решения

- Активные провайдеры: Waybar, Mako, Fuzzel, Thunar, Hyprpaper, Hypridle,
  Cliphist и существующий Eww dashboard как дополнительный слой.
- Долгоживущие процессы запускаются ровно одним способом через systemd user
  lifecycle графической сессии. Waybar стартует вместе с сессией и остаётся
  переключаемым через свой unit.
- Окружение Wayland/Qt задаётся в UWSM; Hyprland не повторяет переменные,
  которые уже предоставляет UWSM.
- Бинды используют канонические пути и выбранные приложения. Команды без
  владельца в составе станции либо получают явную зависимость для
  `workstation-setup`, либо исключаются.
- Конфиги Dunst, Wofi и правила Nemo не входят в target state. Удаление
  пользовательских данных этих приложений из живого `$HOME` не является
  частью фичи.

## Фазы

### Фаза 1: Провайдеры и окружение

- [ ] Source state содержит только выбранные уведомитель, launcher и файловый
      менеджер; MIME-ассоциации и Hyprland используют тех же провайдеров.
- [ ] UWSM владеет Wayland/Qt environment без shell-синтаксических ошибок и
      без дублирования в `hyprland.lua`.
- [ ] Список требуемых команд desktop-сессии согласован с будущим основным
      набором пакетов, включая PipeWire/WirePlumber, NetworkManager,
      brightness и screenshot tooling.

### Фаза 2: Жизненный цикл сессии

- [ ] Waybar, Mako, Hyprpaper, Hypridle, Eww и clipboard watchers имеют по
      одному определённому пути запуска в UWSM-managed graphical session.
- [ ] User units находятся в каноническом каталоге Chezmoi, связаны с
      `graphical-session.target` и не требуют запуска дочерних daemon из
      Hyprland.
- [ ] Waybar toggle управляет тем же unit, который поднимает панель при старте
      сессии.

### Фаза 3: Команды и проверка

- [ ] Терминал, launcher, файловый менеджер, браузер, Telegram, блокировка,
      буфер обмена, звук, яркость и снимки экрана запускаются по существующим
      каноническим путям.
- [ ] Правила окон соответствуют выбранным приложениям и не содержат активных
      правил для отсутствующих альтернатив.
- [ ] Конфигурация Hyprland не сообщает ошибок, unit-файлы проходят проверку
      systemd, а старт сессии не создаёт дублирующихся процессов или
      конкурентов за D-Bus notifications.

## Хвосты

- Установка выявленных пакетов и включение units выполняются через
  `workstation-setup` после отдельного подтверждения.
- Изменение визуальной темы Waybar, Eww, Mako или Fuzzel не входит в эту фичу.
- Проверка на живой графической сессии требует разрешения пользователя на
  reload или следующий вход.
