#!/usr/bin/env bash
set -euo pipefail

# Connects to ~/.config/menu/lib.sh
source "$(dirname "$0")/lib.sh"

wifi_device=$(nmcli -t -f DEVICE,TYPE device | awk -F: '$2=="wifi"{print $1}' | head -n 1)
if [[ -z "$wifi_device" ]]; then
    notify_fail "Wi-Fi" "Устройство Wi-Fi не найдено"
    exit 1
fi

radio_state=$(nmcli radio wifi)

show_menu() {
    local entries=""
    if [[ "$radio_state" == "disabled" ]]; then
        entries="[Включить Wi-Fi]"
    else
        entries="[Выключить Wi-Fi]\n[Пересканировать]\n[Скрытая сеть...]\n[Забыть сеть...]\n[Отключиться]"
        
        local list
        list=$(nmcli -t -e yes -f IN-USE,SIGNAL,SECURITY,SSID dev wifi list | awk -F: '
            {
                in_use = $1
                signal = $2
                security = $3
                
                ssid = $4
                for (i = 5; i <= NF; i++) {
                    ssid = ssid ":" $i
                }
                gsub(/\\:/, ":", ssid)
                
                if (ssid == "") next
                
                if (in_use == "*") {
                    active[ssid] = 1
                    best_sig[ssid] = signal
                    sec[ssid] = security
                } else if (!active[ssid]) {
                    if (!(ssid in best_sig) || signal > best_sig[ssid]) {
                        best_sig[ssid] = signal
                        sec[ssid] = security
                    }
                }
            }
            END {
                for (ssid in best_sig) {
                    sig = best_sig[ssid]
                    is_sec = sec[ssid] != "" ? "" : " "
                    is_act = active[ssid] ? "" : " "
                    
                    if (sig >= 80) icon = "󰤨"
                    else if (sig >= 60) icon = "󰤥"
                    else if (sig >= 40) icon = "󰤢"
                    else if (sig >= 20) icon = "󰤟"
                    else icon = "󰤯"
                    
                    sort_key = active[ssid] ? "0" : "1"
                    printf "%s|%s %s %s  %s\n", sort_key, icon, is_sec, is_act, ssid
                }
            }
        ' | sort | cut -d'|' -f2-)
        
        if [[ -n "$list" ]]; then
            entries="$entries\n$list"
        fi
    fi

    echo -e "$entries" | run_menu "Wi-Fi"
}

selection=$(show_menu)
[[ -z "$selection" ]] && exit 0

if [[ "$selection" == "[Включить Wi-Fi]" ]]; then
    nmcli radio wifi on
    notify_ok "Wi-Fi" "Радиомодуль включен"
    exit 0
elif [[ "$selection" == "[Выключить Wi-Fi]" ]]; then
    nmcli radio wifi off
    notify_ok "Wi-Fi" "Радиомодуль выключен"
    exit 0
elif [[ "$selection" == "[Пересканировать]" ]]; then
    nmcli device wifi rescan || true
    notify_ok "Wi-Fi" "Сканирование эфира..."
    exit 0
elif [[ "$selection" == "[Отключиться]" ]]; then
    nmcli device disconnect "$wifi_device"
    notify_ok "Wi-Fi" "Отключено от сети"
    exit 0
elif [[ "$selection" == "[Забыть сеть...]" ]]; then
    saved_networks=$(nmcli -t -e yes -f TYPE,NAME connection show | awk -F: '
        $1=="802-11-wireless" {
            name = $2
            for(i=3; i<=NF; i++) name = name ":" $i
            gsub(/\\:/, ":", name)
            print name
        }
    ')
    if [[ -z "$saved_networks" ]]; then
        notify_fail "Wi-Fi" "Нет сохраненных сетей"
        exit 0
    fi
    to_forget=$(echo -e "$saved_networks" | run_menu "Забыть сеть")
    [[ -z "$to_forget" ]] && exit 0
    
    if nmcli connection delete "$to_forget"; then
        notify_ok "Wi-Fi" "Сеть '$to_forget' удалена"
    else
        notify_fail "Wi-Fi" "Не удалось удалить '$to_forget'"
    fi
    exit 0
elif [[ "$selection" == "[Скрытая сеть...]" ]]; then
    ssid=$(echo "" | fuzzel --dmenu --prompt="SSID: " --lines=0 --width=30)
    [[ -z "$ssid" ]] && exit 0
    
    password=$(echo "" | fuzzel --dmenu --prompt="Пароль: " --password --lines=0 --width=30)
    
    notify_ok "Wi-Fi" "Подключение к '$ssid'..."
    if [[ -n "$password" ]]; then
        nmcli device wifi connect "$ssid" password "$password" hidden yes >/dev/null 2>&1 &
    else
        nmcli device wifi connect "$ssid" hidden yes >/dev/null 2>&1 &
    fi
    target_ssid="$ssid"
else
    target_ssid="${selection:7}"
    
    notify_ok "Wi-Fi" "Подключение к '$target_ssid'..."
    
    is_saved="no"
    while IFS= read -r line; do
        if [[ "$line" == "$target_ssid" ]]; then
            is_saved="yes"
            break
        fi
    done <<< "$(nmcli -t -e yes -f TYPE,NAME connection show | awk -F: '$1=="802-11-wireless"{name=$2; for(i=3; i<=NF; i++) name=name ":" $i; gsub(/\\:/, ":", name); print name}')"
    
    if [[ "$is_saved" == "yes" ]]; then
        nmcli connection up "$target_ssid" >/dev/null 2>&1 &
    else
        if [[ "$selection" == *""* ]]; then
            password=$(echo "" | fuzzel --dmenu --prompt="Пароль: " --password --lines=0 --width=30)
            if [[ -z "$password" ]]; then
                notify_fail "Wi-Fi" "Подключение отменено (нет пароля)"
                exit 0
            fi
            nmcli device wifi connect "$target_ssid" password "$password" >/dev/null 2>&1 &
        else
            nmcli device wifi connect "$target_ssid" >/dev/null 2>&1 &
        fi
    fi
fi

# Verification
timeout=15
while (( timeout > 0 )); do
    sleep 1
    current_ssid=$(nmcli -t -e yes -f IN-USE,SSID dev wifi list | awk -F: '
        $1=="*" {
            ssid=$2
            for(i=3; i<=NF; i++) ssid=ssid ":" $i
            gsub(/\\:/, ":", ssid)
            print ssid
            exit
        }
    ')
    
    if [[ "$current_ssid" == "$target_ssid" ]]; then
        notify_ok "Wi-Fi" "Подключено к '$target_ssid'"
        exit 0
    fi
    ((timeout--))
done

notify_fail "Wi-Fi" "Не удалось подключиться к '$target_ssid'"
exit 1
