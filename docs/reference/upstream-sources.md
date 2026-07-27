# Upstream-источники

Этот список содержит источники для действующих операционных правил. Он не
хранит подборку вдохновения: модуль ссылается только на upstream, необходимый
для выбора, применения или проверки провайдера.

Все записи ниже проверены 2026-07-24.

| Область | Официальный источник | Что подтверждается |
|---|---|---|
| установка Arch | [Installation guide](https://wiki.archlinux.org/title/Installation_guide) | граница bootstrap после базовой установки |
| kernels Arch | [Kernel](https://wiki.archlinux.org/title/Kernel), [`linux`](https://archlinux.org/packages/core/x86_64/linux/), [`linux-lts`](https://archlinux.org/packages/core/x86_64/linux-lts/) | официальные kernel packages и recovery fallback |
| firmware | [Linux firmware](https://wiki.archlinux.org/title/Linux_firmware) | `linux-firmware` и hardware-specific firmware |
| microcode | [Microcode](https://wiki.archlinux.org/title/Microcode) | выбор `amd-ucode`/`intel-ucode`, ранняя загрузка и VM boundary |
| обслуживание Arch | [System maintenance](https://wiki.archlinux.org/title/System_maintenance) | полный upgrade, Arch News, `.pacnew`, обслуживание пакетов |
| pacman | [pacman](https://wiki.archlinux.org/title/Pacman) | package transactions и работа с cache |
| AUR | [Arch User Repository](https://wiki.archlinux.org/title/Arch_User_Repository) | trust model, PKGBUILD и ручная сборка |
| Hyprland essentials | [Must-have](https://wiki.hypr.land/Useful-Utilities/Must-have/) | notification daemon, PipeWire, polkit, Qt Wayland и fonts как базовые интеграции |
| systemd session | [Hyprland systemd startup](https://wiki.hypr.land/Useful-Utilities/Systemd-start/) | UWSM lifecycle, запуск из TTY и PAM boundary для keyring |
| displays | [Hyprland Monitors](https://wiki.hypr.land/Configuring/Basics/Monitors/) | fallback rule, output descriptions, scale и multi-monitor layout |
| XWayland | [Hyprland XWayland](https://wiki.hypr.land/Configuring/Advanced-and-Cool/XWayland/) | legacy bridge, HiDPI limitations и диагностика fallback |
| environment | [Hyprland environment variables](https://wiki.hypr.land/Configuring/Environment-variables/) | область и ограничения session environment |
| XDG portals | [XDG Desktop Portal Hyprland](https://wiki.hypr.land/Hypr-Ecosystem/xdg-desktop-portal-hyprland/) | возможности XDPH и необходимость fallback для file picker |
| UWSM | [UWSM repository](https://github.com/Vladimir-csp/uwsm) | lifecycle, session entry points и environment |
| portals | [XDG Desktop Portal documentation](https://flatpak.github.io/xdg-desktop-portal/) | модель portal interfaces и backend |
| PipeWire | [PipeWire documentation](https://docs.pipewire.org/) | media graph и диагностика runtime |
| WirePlumber | [WirePlumber documentation](https://pipewire.pages.freedesktop.org/wireplumber/) | session/policy manager для PipeWire |
| graphical session target | [systemd.special](https://www.freedesktop.org/software/systemd/man/latest/systemd.special.html#graphical-session.target) | назначение `graphical-session.target` в user manager |
| polkit | [polkit documentation](https://www.freedesktop.org/software/polkit/docs/latest/) | authentication agent и authorization flow |
| Wayland | [Wayland documentation](https://wayland.freedesktop.org/docs/html/) | базовая client/compositor модель |
| Qt Wayland | [`qt5-wayland`](https://archlinux.org/packages/extra/x86_64/qt5-wayland/), [Qt 6.10 package change](https://archlinux.org/todo/qt6-wayland-dependency-cleanup/) | Qt 5 client plugin и Qt 6 client support в `qt6-base` |
| Qt theme | [Kvantum](https://github.com/tsujan/Kvantum) | Qt 5/6 style plugin и выбор style |
| GTK | [GTK CSS](https://docs.gtk.org/gtk4/css-properties.html), [runtime variables](https://docs.gtk.org/gtk4/running.html) | CSS adapter и запрет session-wide debug theme variable |
| cursor | [`adwaita-cursors`](https://archlinux.org/packages/extra/any/adwaita-cursors/), [Adwaita upstream](https://gitlab.gnome.org/GNOME/adwaita-icon-theme) | официальный package source и имя Adwaita provider |
| Secret Service | [`gnome-keyring-daemon`](https://man.archlinux.org/man/gnome-keyring-daemon.1.en), [Secret Service specification](https://specifications.freedesktop.org/secret-service/latest/) | DBus service, PAM lifecycle и client API |
| audio controls | [`wpctl`](https://pipewire.pages.freedesktop.org/wireplumber/tools/wpctl.html), [`pavucontrol`](https://archlinux.org/packages/extra/x86_64/pavucontrol/) | native policy control и graphical mixer |
| NetworkManager | [`nmcli`](https://networkmanager.dev/docs/api/latest/nmcli.html), [VPN support](https://networkmanager.dev/docs/vpn/) | desktop network control и protocol-specific VPN plugins |
| Bluetooth | [BlueZ](https://www.bluez.org/), [Blueman](https://github.com/blueman-project/blueman) | system protocol stack и desktop manager |
| power profiles | [power-profiles-daemon](https://upower.pages.freedesktop.org/power-profiles-daemon/), [D-Bus API](https://upower.pages.freedesktop.org/power-profiles-daemon/gdbus-org.freedesktop.UPower.PowerProfiles.html) | driver detection и опубликованные profiles |
| media keys | [Hyprland binds](https://wiki.hypr.land/Configuring/Binds/), [MPRIS](https://specifications.freedesktop.org/mpris/latest/) | hardware-key commands и player control без OSD daemon |
| calculator | [libqalculate](https://qalculate.github.io/), [Fuzzel](https://codeberg.org/dnkl/fuzzel) | calculator engine и dmenu frontend |
| PDF | [Zathura](https://pwmt.org/projects/zathura/), [`zathura-pdf-mupdf`](https://archlinux.org/packages/extra/x86_64/zathura-pdf-mupdf/) | viewer и PDF backend |
| media player | [mpv manual](https://mpv.io/manual/stable/) | Wayland context, PipeWire и idle inhibition |
| image viewer | [imv](https://sr.ht/~exec64/imv/) | native Wayland image viewer |
| Google Chrome | [`google-chrome` AUR](https://aur.archlinux.org/packages/google-chrome), [Chrome](https://www.google.com/chrome/) | AUR recipe, vendor artifact и product source |
| GVfs | [GVfs](https://gitlab.gnome.org/GNOME/gvfs), [`gvfs-mtp`](https://archlinux.org/packages/extra/x86_64/gvfs-mtp/) | split backends для GIO resources |
| Docker security | [daemon attack surface](https://docs.docker.com/engine/security/), [port publishing](https://docs.docker.com/engine/network/port-publishing/) | rootful privilege boundary и network hardening |
| Docker на Arch | [Docker](https://wiki.archlinux.org/title/Docker) | Arch packages и rootful daemon setup |
| PHP versions | [supported versions](https://www.php.net/supported-versions.php), [Composer platform dependencies](https://getcomposer.org/doc/articles/composer-platform-dependencies.md) | supported runtime и project constraints |
| Node.js versions | [fnm](https://github.com/Schniz/fnm), [Corepack](https://nodejs.org/download/release/v25.8.0/docs/api/corepack.html) | project-local Node selection и package-manager boundary |
| Go versions | [Go toolchains](https://go.dev/doc/toolchain) | `go.mod`/`go.work` toolchain selection |
| Rust versions | [rustup overrides](https://rust-lang.github.io/rustup/overrides.html) | `rust-toolchain.toml` и selection precedence |
| Python versions | [uv Python versions](https://docs.astral.sh/uv/concepts/python-versions/) | managed Python и project declarations |
| PHP tools | [Phpactor](https://phpactor.readthedocs.io/), [PHP CS Fixer](https://github.com/PHP-CS-Fixer/PHP-CS-Fixer), [Xdebug](https://xdebug.org/docs/) | LSP, formatter и debugger |
| JavaScript tools | [TypeScript Language Server](https://github.com/typescript-language-server/typescript-language-server), [`vscode-js-debug`](https://github.com/microsoft/vscode-js-debug) | LSP и DAP adapter |
| Go tools | [`gopls`](https://go.dev/gopls/), [Delve](https://github.com/go-delve/delve) | LSP, formatting integration и DAP debugger |
| Rust tools | [`rust-analyzer`](https://rust-analyzer.github.io/manual.html) | LSP и `rustfmt` integration |
| Python tools | [Pyright](https://github.com/microsoft/pyright), [Ruff](https://docs.astral.sh/ruff/editors/), [debugpy](https://github.com/microsoft/debugpy) | LSP, formatter и DAP debugger |
| Restic | [documentation](https://restic.readthedocs.io/), [restore](https://restic.readthedocs.io/en/stable/050_restore.html), [retention](https://restic.readthedocs.io/en/stable/060_forget.html) | encrypted backup, test restore и retention |
| AUR workflow | [AUR](https://wiki.archlinux.org/title/Arch_User_Repository), [`makepkg`](https://wiki.archlinux.org/title/Makepkg), [Paru](https://github.com/Morganamilo/paru) | ручная trust boundary и опциональный helper |
| performance metrics | [`/proc` PSS](https://docs.kernel.org/filesystems/proc.html), [systemd resource control](https://www.freedesktop.org/software/systemd/man/latest/systemd.resource-control.html) | измерение PSS и cgroup accounting |
| Network foundation | [NetworkManager](https://networkmanager.dev/docs/), [iwd](https://iwd.wiki.kernel.org/) | network daemon, Wi-Fi backend и диагностика |
| memory compression | [zram-generator](https://github.com/systemd/zram-generator) | systemd-owned zram units и declarative configuration |
| log policy | [`journald.conf`](https://www.freedesktop.org/software/systemd/man/latest/journald.conf.html) | bounded journal settings |
| desktop panel | [Waybar](https://github.com/Alexays/Waybar) | Hyprland, WirePlumber, NetworkManager, Bluetooth и power modules |
| launcher | [Fuzzel](https://codeberg.org/dnkl/fuzzel) | Wayland launcher и dmenu mode |
| notifications | [Mako](https://github.com/emersion/mako) | Wayland notification daemon и control client |
| Hyprland shell | [Hyprpaper](https://github.com/hyprwm/hyprpaper), [Hyprlock](https://github.com/hyprwm/hyprlock), [Hypridle](https://github.com/hyprwm/hypridle) | wallpaper, lock и idle providers |
| clipboard | [wl-clipboard](https://github.com/bugaevc/wl-clipboard), [cliphist](https://github.com/sentriz/cliphist), [wl-clip-persist](https://github.com/Linus789/wl-clip-persist) | Wayland copy/paste, history lifecycle и удержание буфера после закрытия источника |
| screenshots | [grim](https://sr.ht/~emersion/grim/), [slurp](https://github.com/emersion/slurp), [swappy](https://github.com/jtheoof/swappy) | capture, region selection и annotation |
| terminal | [Alacritty](https://github.com/alacritty/alacritty), [`man 5 alacritty`](https://github.com/alacritty/alacritty/blob/master/extra/man/alacritty.5.scd) | native Wayland terminal, TOML-конфигурация и ключи оформления |
| interactive shell | [Fish](https://fishshell.com/docs/current/) | interactive shell lifecycle и configuration |
| editor | [Neovim](https://neovim.io/doc/) | editor runtime, LSP и terminal APIs |
| version control | [Git](https://git-scm.com/docs) | repository client и configuration |
| CLI toolkit | [ripgrep](https://github.com/BurntSushi/ripgrep), [fd](https://github.com/sharkdp/fd), [fzf](https://github.com/junegunn/fzf), [jq](https://jqlang.org/manual/) | search, selection и structured-data tools |
| messaging | [Telegram Desktop](https://github.com/telegramdesktop/tdesktop) | desktop client и source releases |
| file manager | [Thunar](https://docs.xfce.org/xfce/thunar/start), [File Roller](https://gitlab.gnome.org/GNOME/file-roller) | file navigation и archive provider |
| font stack | [JetBrains Mono](https://www.jetbrains.com/lp/mono/), [Nerd Fonts](https://www.nerdfonts.com/) | font family и patched glyph source |
| privilege prompt | [hyprpolkitagent](https://wiki.hypr.land/Hypr-Ecosystem/hyprpolkitagent/) | Wayland polkit authentication agent |
| dracula | [Dracula specification](https://draculatheme.com/spec), [таблица шестнадцати цветов](https://spec.draculatheme.com/) | палитры Dracula Classic и Alucard Classic, ступени UI-фона и акценты; таблица ANSI отдаёт `purple` место обычного синего, `pink` — обычного пурпурного, а ряд `bright_*` — места ярких, поэтому основной ряд семейства обычный, а второй уровень — `Bright`, и ряд `Dim` совпадает с основным; `orange` в шестнадцатицветный набор не входит и яркой пары не имеет; `bright_white`, `current_line`, `bg_darker`, `bg_lighter`, `bg_floating` и функциональные цвета в канон не отображаются и остаются сырьём палитры |
| gruvbox | [gruvbox](https://github.com/morhetz/gruvbox), [gruvbox-contrib](https://github.com/morhetz/gruvbox-contrib), [терминальный порт dark](https://github.com/morhetz/gruvbox-contrib/blob/master/xresources/gruvbox-dark.xresources), [терминальный порт light](https://github.com/morhetz/gruvbox-contrib/blob/master/xresources/gruvbox-light.xresources) | палитра семейства, ступени контраста hard/medium/soft и градации bright/neutral/faded; таблицы шестнадцати цветов задают ряды `Dim` (`neutral_*` при обеих полярностях) и `Bright` (`bright_*` в тёмных вариантах, `faded_*` в светлых) |
| nord | [Nord](https://www.nordtheme.com/docs/colors-and-palettes), [nord](https://github.com/nordtheme/nord), [терминальный порт](https://github.com/nordtheme/xresources/blob/develop/src/nord) | палитра `nord0`–`nord15` (Polar Night, Snow Storm, Frost, Aurora); светлый вариант — bright ambiance (применение той же палитры зеркально), а не отдельная тема; таблица шестнадцати цветов задаёт оттенки `nord11`, `nord14`, `nord13`, `nord9`, `nord15`, `nord8` и единственное отличие яркого ряда — `nord7` в месте яркого бирюзового; `nord12` — оранжевый Aurora вне ANSI-набора; `nord10` в порт не входит и остаётся третичным акцентом интерфейса, для которого канон имени не держит |
| solarized | [Solarized](https://ethanschoonover.com/solarized/), [solarized](https://github.com/altercation/solarized), [таблица шестнадцати цветов](https://github.com/altercation/solarized/blob/master/README.md) | 16-цветная палитра `base03`–`base3` плюс восемь акцентов; dark и light — зеркальное применение базовых тонов, а не два набора цветов; колонка `16/8 TERMCOL` отдаёт `violet` место яркого пурпурного, `orange` — место яркого красного, а `base01`, `base00`, `base0`, `base1` — места ярких зелёного, жёлтого, синего и бирюзового; канон держит `orange` отдельным оттенком круга и выводит концы ANSI из нейтральной лестницы, поэтому ряды `Dim` и `Bright` совпадают всюду, кроме `magenta` |
| catppuccin | [Catppuccin Style Guide](https://github.com/catppuccin/catppuccin/blob/main/docs/style-guide.md), [catppuccin/palette](https://github.com/catppuccin/palette), [терминальный порт foot](https://github.com/catppuccin/foot/blob/main/themes/catppuccin-mocha.ini) | четыре flavor'а (Latte, Frappe, Macchiato, Mocha), базовые роли (crust, mantle, base, surface, overlay, text, subtext) и четырнадцать акцентов; таблица обычных цветов отдаёт `pink` место пурпурного, `teal` — бирюзового, а `peach` остаётся оранжевым вне ANSI-набора; ряд ярких цветов в терминальных портах повторяет обычный по оттенкам и меняет только концы, поэтому семейство одноуровневое и ряды `Dim` и `Bright` берутся умолчанием; `mauve`, `maroon`, `sky`, `sapphire`, `lavender`, `rosewater` и `flamingo` в шестнадцатицветный набор не входят и остаются сырьём палитры; ведущий акцент семейства — `magenta` (`pink`), потому что upstream ведёт семейство `mauve`, а акцентом канон берёт только оттенок круга |

## Правило обновления

При выборе или обновлении провайдера агент открывает его официальный upstream,
проверяет применимость к установленной версии и обновляет дату проверки строки.
Пересказ, блог и чужой dotfiles-репозиторий могут помочь поиску, но не
подтверждают операционное правило.

Если upstream меняет рекомендацию, каноническая страница переписывается в
текущем виде. История изменения остаётся в Git и не добавляется в runbook.
