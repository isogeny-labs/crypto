#!/usr/bin/env bash
# Offline verification of the completed panel. Never compile or run support.cpp.
set -euo pipefail
export LC_ALL=C
cd "$(dirname "$0")"
sha256sum --check results.sha256
test "$(cat exit.txt)" = 0
test "$(cat verdict.txt)" = AGREE
bash ../validate.sh all_sizes
jq -e '
  .source.commit=="676ee43ce1f0cd1787abc4e92f1433db9b9d1548" and
  .flow=={planned:12,attempted:12,completed:12,not_completed:0,interrupted:0,resumed:0,excluded:[]} and
  (.runs|length)==12 and all(.runs[]; .attempts==1 and .resumed==0 and .seed==null)
' export.json >/dev/null
# CROSSCHECK.md sums counts over sizes. The old horizontal column covers m=2..4.
awk -F, '
  NR==FNR {
    if ($1>=1 && $1<=4 && $2>=2 && $2<=4) old[$1,$2]=$4
    next
  }
  FNR==1 {
    if ($1!="run_id" || $2!="arm" || $3!="instance_id" || $4!="replicate" || $5!="total") exit 1
    for (m=0; m<=24; ++m) if ($(6+m)!="h" m) exit 1
    next
  }
  {
    t=substr($3,2)+0
    total=19^t+42*t*19^(t-1)-2*(13^t-12^t)-6*t*12^(t-1)-(6*t-1)
    if ($5!=total) {print "Total mismatch", $1; exit 1}
    for (m=2; m<=4; ++m)
      if (!((t,m) in old) || $(6+m)!=old[t,m]) {print "Calibration mismatch", $1, m; exit 1}
    ++checked
  }
  END {if (checked!=12) exit 1}
' ../data/bounds.csv rows.csv
echo "All 12 rows passed the total and calibration checks."
