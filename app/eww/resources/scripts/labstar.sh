#!/usr/bin/env bash
set -euo pipefail

# Публичная проверка и данные с VPS независимы. Ошибка SSH не означает простой.
health=$(curl -qsS --max-time 5 --write-out '\n%{time_total}' \
    --fail https://labstar.com.ua/health 2>/dev/null || :)
status="нет ответа"
if jq -es '.[0].status == "ok" and .[0].postgres == "ok"' <<<"$health" >/dev/null 2>&1; then
    status=$(jq -rs '"OK · \(.[1] * 1000 | round) мс"' <<<"$health")
fi

data=$(timeout 8s ssh -nT -o BatchMode=yes -o StrictHostKeyChecking=yes \
    -o ConnectTimeout=5 -o ForwardAgent=no deploy@104.248.95.165 \
    'cat /var/lib/labstar-monitor/metrics.json' 2>/dev/null || :)
jq -cn --arg status "$status" --arg data "$data" '
    (try ($data | fromjson) catch {}) as $v
    | (now - ($v.ts // 0) < 180) as $fresh
    | {status:$status, ok:($status | startswith("OK")), fresh:$fresh}
    + (if $fresh then $v + {
        net:"↓ \($v.rx)  ↑ \($v.tx) КиБ/с",
        http:"404  \($v.missing)    5xx  \($v.failed)",
        saved:(if $v.backup > 0 then $v.backup | strflocaltime("%d.%m %H:%M") else "—" end),
        late:(now - $v.backup > 93600)
      } else {cpu:0,ram:0,disk:0,io:0,net:"",http:"",saved:"",failed:0,queue:false,late:false} end)'
