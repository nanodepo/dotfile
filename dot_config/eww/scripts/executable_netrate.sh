#!/usr/bin/env bash
# Скорость приёма и передачи (КБ/с) по указанному интерфейсу, строка в секунду.
# Интерфейса нет — печатается жалоба, и дашборд показывает её как недоступный
# источник.
#
# Использование: netrate.sh <интерфейс>

set -u
IFACE="${1:-CloudflareWARP}"

read_bytes() {
  awk -v i="${IFACE}:" '$1==i {print $2, $10; found=1} END {if(!found) print "-", "-"}' /proc/net/dev
}

read -r prev_rx prev_tx < <(read_bytes)
while :; do
  sleep 1
  read -r rx tx < <(read_bytes)
  if [[ "$rx" == "-" || "$prev_rx" == "-" ]]; then
    echo "iface ${IFACE} not found"
    prev_rx=$rx; prev_tx=$tx
    continue
  fi
  drx=$(( (rx - prev_rx) / 1024 ))
  dtx=$(( (tx - prev_tx) / 1024 ))
  printf '↓ %4d KB/s    ↑ %4d KB/s\n' "$drx" "$dtx"
  prev_rx=$rx; prev_tx=$tx
done
