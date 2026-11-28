#!/usr/bin/env bash
# Checks every URL in urls.txt. A URL fails only after 3 attempts (20 s apart) so a single slow response
# does not raise an alert. Writes results.md (table) and failing.txt (one name per line); exits 1 on any failure.
set -uo pipefail
UA='Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0 Safari/537.36'
: > failing.txt
{
  echo "| Site | URL | Status | Time | Result |"
  echo "|---|---|---|---|---|"
} > results.md

while read -r name url want; do
  case "$name" in ''|\#*) continue ;; esac
  want=${want:-200}
  code=000; t=0; ok=0
  for attempt in 1 2 3; do
    out=$(curl -sS -o /dev/null -w '%{http_code} %{time_total}' -A "$UA" \
          -H 'Accept: text/html,application/json;q=0.9,*/*;q=0.8' -H 'Accept-Language: en' \
          --connect-timeout 15 --max-time 30 "$url" 2>/dev/null) || true
    code=${out%% *}; t=${out#* }
    [ -n "$code" ] || code=000
    if [ "$code" = "$want" ]; then ok=1; break; fi
    [ "$attempt" -lt 3 ] && sleep 20
  done
  if [ "$ok" = 1 ]; then res="ok"; else res="**DOWN**"; echo "$name $url $code" >> failing.txt; fi
  printf '| %s | %s | %s | %ss | %s |\n' "$name" "$url" "$code" "$t" "$res" >> results.md
  echo "$name $code ${t}s $res"
done < urls.txt

[ ! -s failing.txt ]
