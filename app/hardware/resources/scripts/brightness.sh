#!/usr/bin/env bash
set -euo pipefail

ACTION="${1:-}"
OSD_ID=8889

function show_osd() {
    local brightness
    brightness=$(brightnessctl info | grep -oP "(?<=\()\d+(?=%)" || true)
    if [[ -z "$brightness" ]]; then
        local info
        info=$(brightnessctl info)
        brightness=$(echo "$info" | grep -o "[0-9]*%" | tr -d '%' | head -n1 || true)
    fi
    notify-send -a osd -r "$OSD_ID" -t 1500 "Яркость: ${brightness}%" -h int:value:"$brightness"
}

case "$ACTION" in
    up)
        brightnessctl set 5%+
        show_osd
        ;;
    down)
        brightnessctl set 5%-
        show_osd
        ;;
    *)
        echo "Usage: $0 {up|down}"
        exit 1
        ;;
esac
