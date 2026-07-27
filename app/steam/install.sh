#!/usr/bin/env bash
set -euo pipefail

# install.sh модуля steam — игровая станция целиком: клиент Steam и слой Proton,
# 32-битный графический стек, микрокомпозитор gamescope, оверлей MangoHud,
# профиль GameMode, системные параметры ядра и обёртки запуска игр.
#
# Скрипт идемпотентен: повторный запуск переустанавливает конфиги и оставляет
# систему в том же состоянии.

MODULE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$MODULE_DIR/../.." && pwd)"

source "$REPO_ROOT/lib/module.sh"
module_init "$@"

echo "==> Применение модуля $MODULE_NAME"

# --- Репозиторий multilib ------------------------------------------------
#
# Клиент Steam и половина игр — 32-битные, их пакеты живут только в multilib.
# Репозиторий включается один раз и дальше проверка проходит мимо.

if ! module_config_only; then
    if ! pacman-conf --repo-list 2>/dev/null | grep -qx 'multilib'; then
        echo "Репозиторий multilib выключен, включаю..."
        if grep -qx '#\[multilib\]' /etc/pacman.conf; then
            sudo cp /etc/pacman.conf /etc/pacman.conf.bak-steam
            # Раскомментируется ровно пара строк штатного блока: заголовок
            # репозитория и следующая за ним строка Include.
            sudo sed -i '/^#\[multilib\]$/,+1 s/^#//' /etc/pacman.conf
            sudo pacman -Sy
        else
            echo "Ошибка: блок [multilib] не найден в /etc/pacman.conf в ожидаемом виде." >&2
            echo "Включите репозиторий вручную и повторите установку модуля." >&2
            exit 1
        fi
    fi
fi

# --- Пакеты ---------------------------------------------------------------

module_packages

# --- Ресурсы в ~/.config --------------------------------------------------
#
# Умолчания обёрток запуска приходят из флагов module.json: разрешение рендера,
# апскейлер и его резкость объявлены данными, а не зашиты в шаблон.

steam_render_width="$(jq -r '.flags.renderWidth' "$MODULE_DIR/module.json")"
steam_render_height="$(jq -r '.flags.renderHeight' "$MODULE_DIR/module.json")"
steam_upscale_filter="$(jq -r '.flags.upscaleFilter' "$MODULE_DIR/module.json")"
steam_fsr_sharpness="$(jq -r '.flags.fsrSharpness' "$MODULE_DIR/module.json")"
export steam_render_width steam_render_height steam_upscale_filter steam_fsr_sharpness

module_render

# --- Обёртки запуска и пункт меню ----------------------------------------

echo "Установка обёрток запуска игр..."
BIN_DIR="$HOME/.local/bin"
for script in gamescope-run steam-bigpicture; do
    render_file "$MODULE_DIR/resources/bin/$script" "$BIN_DIR/$script"
    chmod 0755 "$BIN_DIR/$script"
done

render_file "$MODULE_DIR/resources/applications/steam-bigpicture.desktop.in" \
    "$HOME/.local/share/applications/steam-bigpicture.desktop"

# --- Системные файлы ------------------------------------------------------
#
# Параметры ядра, автозагрузка модулей и права на драйвер синхронизации живут
# в /etc. Сборка идёт во временный каталог, оттуда файлы переносятся под sudo
# с явными правами — так частично записанный файл не попадает в систему.

echo "Установка системных параметров..."
staging="$(mktemp -d)"
trap 'rm -rf "$staging"' EXIT

render_file "$MODULE_DIR/resources/system/99-gaming.conf" "$staging/99-gaming.conf"
render_file "$MODULE_DIR/resources/system/gaming-modules.conf" "$staging/gaming-modules.conf"
render_file "$MODULE_DIR/resources/system/71-ntsync.rules" "$staging/71-ntsync.rules"

sudo install -Dm 0644 "$staging/99-gaming.conf" /etc/sysctl.d/99-gaming.conf
sudo install -Dm 0644 "$staging/gaming-modules.conf" /etc/modules-load.d/gaming.conf
sudo install -Dm 0644 "$staging/71-ntsync.rules" /etc/udev/rules.d/71-ntsync.rules

echo "Применение параметров ядра..."
sudo sysctl --system >/dev/null

echo "Загрузка модулей ядра ntsync и uinput..."
# Отсутствие ntsync не ошибка: на ядре без драйвера Proton откатывается на
# fsync, а всё остальное в модуле работает по-прежнему.
sudo modprobe ntsync 2>/dev/null || echo "Внимание: модуль ntsync недоступен, Proton останется на fsync."
sudo modprobe uinput

echo "Перечитывание правил udev..."
sudo udevadm control --reload-rules
sudo udevadm trigger --subsystem-match=misc --subsystem-match=input

# --- Группа gamemode ------------------------------------------------------
#
# Повышенный приоритет процесса игры (renice) демон отдаёт только членам
# группы gamemode; без неё профиль работает, но без приоритета.

if ! module_config_only; then
    if getent group gamemode >/dev/null; then
        if ! id -nG "$USER" | grep -qw gamemode; then
            echo "Добавление пользователя $USER в группу gamemode..."
            sudo usermod -aG gamemode "$USER"
            echo "Внимание: приоритет процессов заработает после перезахода в систему."
        fi
    else
        echo "Внимание: группа gamemode не создана пакетом — приоритет процессов будет пропущен."
    fi
fi

# --- Служба GameMode ------------------------------------------------------
#
# gamemoded — пользовательская служба: она меняет параметры от имени сессии
# через polkit, системный экземпляр ей не нужен.

module_units
module_reload

# --- Проверка состояния ---------------------------------------------------

echo
echo "Состояние игрового стека:"

vulkan_driver="$(vulkaninfo --summary 2>/dev/null | awk -F'= ' '/driverName/ {print $2; exit}')"
echo "  Vulkan-драйвер:   ${vulkan_driver:-не определён}"

if [[ -r /dev/ntsync ]]; then
    echo "  NT-синхронизация: /dev/ntsync доступен"
else
    echo "  NT-синхронизация: недоступна, Proton использует fsync"
fi

echo "  vm.max_map_count: $(sysctl -n vm.max_map_count)"

if systemctl --user is-active --quiet gamemoded.service; then
    echo "  GameMode:         служба активна"
else
    echo "  GameMode:         служба не запущена"
fi

echo
echo "==> Модуль $MODULE_NAME успешно применён"
