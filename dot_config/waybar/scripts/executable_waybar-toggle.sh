#!/bin/bash
# Переключатель панели по биндy SUPER+W. Панель — systemd user unit, поэтому
# скрипт не ищет процесс и никого не убивает: состоянием владеет systemd.

set -euo pipefail

unit=waybar.service

if systemctl --user --quiet is-active "$unit"; then
	systemctl --user stop "$unit"
else
	systemctl --user start "$unit"
fi
