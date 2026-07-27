#!/usr/bin/env bash
set -euo pipefail

ACTION="${1:-}"
OSD_ID=8888

function show_osd() {
    local volume_info
    volume_info=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ || true)
    
    local volume
    volume=$(echo "$volume_info" | awk '{print int($2 * 100)}')
    
    local muted=0
    if echo "$volume_info" | grep -q "\[MUTED\]"; then
        muted=1
    fi
    
    if [[ "$muted" -eq 1 ]]; then
        notify-send -a osd -r "$OSD_ID" -t 1500 "Звук выключен" -h int:value:0
    else
        notify-send -a osd -r "$OSD_ID" -t 1500 "Громкость: ${volume}%" -h int:value:"$volume"
    fi
}

function show_mic_osd() {
    local mic_info
    mic_info=$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@ || true)
    
    local muted=0
    if echo "$mic_info" | grep -q "\[MUTED\]"; then
        muted=1
    fi
    
    if [[ "$muted" -eq 1 ]]; then
        notify-send -a osd -r "$OSD_ID" -t 1500 "Микрофон выключен" -h int:value:0
    else
        notify-send -a osd -r "$OSD_ID" -t 1500 "Микрофон включен" -h int:value:100
    fi
}

case "$ACTION" in
    up)
        wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 4%+
        show_osd
        ;;
    down)
        wpctl set-volume @DEFAULT_AUDIO_SINK@ 4%-
        show_osd
        ;;
    mute)
        wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle
        show_osd
        ;;
    mic-mute)
        wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle
        show_mic_osd
        ;;
    *)
        echo "Usage: $0 {up|down|mute|mic-mute}"
        exit 1
        ;;
esac
