#!/usr/bin/env bash
#
# Единый состав основного workstation bundle.
#
# Файл содержит только данные и предназначен для подключения через source.
# Официальные пакеты и AUR recipes остаются разными границами установки.
#

# shellcheck disable=SC2034  # Публичные data-переменные намеренно объявлены здесь.

readonly CHEZMOI_PACKAGE="chezmoi"

readonly -a AUR_BUILD_PACKAGES=(
    base-devel
    git
)

readonly -a OFFICIAL_PACKAGES=(
    # Bootstrap и ручная сборка AUR
    "${AUR_BUILD_PACKAGES[@]}"
    "$CHEZMOI_PACKAGE"

    # Operations: read-only инвентаризация .pacnew/.pacsave
    pacman-contrib

    # Foundation: сеть и звук
    networkmanager
    iwd
    pipewire
    pipewire-audio
    pipewire-alsa
    pipewire-pulse
    wireplumber

    # Session: Hyprland, UWSM, portals и базовые приложения
    hyprland
    uwsm
    xdg-desktop-portal-hyprland
    xdg-desktop-portal-gtk
    hyprpolkitagent
    gnome-keyring
    libsecret
    foot
    fish

    # Desktop shell
    waybar
    mako
    fuzzel
    hyprpaper
    hyprlock
    hypridle
    wl-clipboard
    cliphist
    grim
    slurp
    swappy
    hyprshot

    # Display manager & Desktop integration
    sddm
    qt6-svg
    qt6-declarative
    brightnessctl
    pavucontrol
    nm-connection-editor
    bluez
    bluez-utils
    blueman
    qt5-wayland
    qt5ct
    qt6ct
    kvantum
    kvantum-qt5
    adwaita-icon-theme
    adwaita-cursors
    ttf-jetbrains-mono-nerd
    ttf-nerd-fonts-symbols
    noto-fonts
    noto-fonts-emoji
    glib2
    xdg-utils
    xdg-user-dirs

    # Workbench
    git-delta
    ripgrep
    fd
    fzf
    jq
    btop
    eza
    bat
    neovim
    python
    direnv
    cmatrix

    # Повседневные приложения и файловая интеграция
    telegram-desktop
    thunar
    thunar-archive-plugin
    thunar-volman
    gvfs
    gvfs-mtp
    gvfs-gphoto2
    gvfs-smb
    gvfs-nfs
    udisks2
    file-roller
    zathura
    zathura-pdf-mupdf
    imv
    mpv
)

readonly -a AUR_PACKAGES=(
    # Dashboard с конфигурацией и user unit в Chezmoi state
    eww

    # Выбранный браузер и provider MIME-ассоциаций
    google-chrome
)

readonly -a DEV_OFFICIAL_PACKAGES=(
    # Python (ADR 0027/0028)
    uv
    pyright

    # JS/TS (ADR 0027/0028)
    nodejs
    npm
    fnm

    # Go (ADR 0027/0028)
    go
    gopls

    # Rust (ADR 0027/0028)
    rustup

    # PHP (ADR 0027/0028)
    php
    composer

    # Rootless Docker (ADR 0026)
    docker
    docker-compose
    docker-buildx
    slirp4netns
    fuse-overlayfs
)

readonly -a DEV_AUR_PACKAGES=(
    # Rootless Docker extras (ADR 0026)
    docker-rootless-extras

    # PHP LSP (ADR 0028)
    phpactor
)

