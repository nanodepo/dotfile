#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LIB_FILE="${DIR}/lib.sh"
TSV_FILE="${DIR}/keybinds.tsv"

if [[ -f "$LIB_FILE" ]]; then
    # shellcheck source=lib.sh
    source "$LIB_FILE"
else
    echo "Ошибка: не найден lib.sh" >&2
    exit 1
fi

# Выравниваем колонки через column и передаём в fuzzel.
# Поиск идёт по всей строке. Выбор закрывает список и ничего не делает.
column -t -s $'\t' "$TSV_FILE" | run_menu "Keybinds" 100 >/dev/null || true
