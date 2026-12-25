#!/usr/bin/env bash
set -euo pipefail

# install.sh модуля network — установка NetworkManager, iwd, nm-connection-editor
# и wireless-regdb, а также настройка параметров Wi-Fi и драйвера rtw89.

MODULE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$MODULE_DIR/../.." && pwd)"

source "$REPO_ROOT/lib/module.sh"
module_init "$@"

echo "==> Установка модуля network"

module_packages
module_render

echo "Настройка NetworkManager (бэкенд iwd и отключение энергосбережения Wi-Fi)..."
sudo mkdir -p /etc/NetworkManager/conf.d
sudo tee /etc/NetworkManager/conf.d/wifi_backend.conf >/dev/null <<'EOF'
[device]
wifi.backend=iwd
EOF
sudo tee /etc/NetworkManager/conf.d/powersave.conf >/dev/null <<'EOF'
[connection]
wifi.powersave = 2
EOF

echo "Отключение энергосбережения Wi-Fi в iwd..."
sudo mkdir -p /etc/iwd
sudo tee /etc/iwd/main.conf >/dev/null <<'EOF'
[DriverQuirks]
PowerSaveDisable=*
EOF

echo "Настройка параметров драйвера rtw89 (отключение PS и PCIe ASPM)..."
rtw89_tmp="$(mktemp)"
trap 'rm -f "$rtw89_tmp"' EXIT
cat >"$rtw89_tmp" <<'EOF'
options rtw89_core disable_ps_mode=y
options rtw89_pci disable_aspm_l1=y disable_aspm_l1ss=y disable_clkreq=y
EOF
if ! cmp -s "$rtw89_tmp" /etc/modprobe.d/rtw89.conf; then
    sudo install -Dm 0644 "$rtw89_tmp" /etc/modprobe.d/rtw89.conf
    echo "Обновление initramfs..."
    sudo mkinitcpio -P
fi

echo "Перезапуск iwd и NetworkManager..."
sudo systemctl try-restart iwd.service
sudo systemctl try-restart NetworkManager.service

module_units

echo "==> Модуль network успешно применён"
