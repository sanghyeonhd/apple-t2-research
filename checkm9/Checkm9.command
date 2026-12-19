#!/bin/zsh
cd -- "$(dirname -- "$0")" || exit 1
report_dir="reports/checkm9-$(date +%Y%m%d-%H%M%S)-$$"
python3 -m checkm9 report --out "$report_dir" --last 24h --timeout 120
checkm9_status=$?
if [[ -f "$report_dir/report.html" ]]; then
  /usr/bin/open "$report_dir/report.html"
fi
exit "$checkm9_status"
