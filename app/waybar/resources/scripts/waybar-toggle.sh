#!/bin/bash
# Переключает waybar.service по бинду SUPER+W; lifecycle панели управляет
# systemd.

set -euo pipefail

unit=waybar.service

if systemctl --user --quiet is-active "$unit"; then
	systemctl --user stop "$unit"
else
	systemctl --user start "$unit"
fi
