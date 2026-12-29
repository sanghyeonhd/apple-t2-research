#!/bin/bash
# T2 조사용 grep helper
# usage: survey.sh "pattern" [path]
PAT="$1"; P="${2:-/Users/deniallee/Desktop/apple-t2-research}"
if command -v rg >/dev/null 2>&1; then
  rg -n --no-messages "$PAT" "$P" | grep -v '/\.git/' | head -200
else
  grep -rn --no-messages -E "$PAT" "$P" 2>/dev/null | grep -v '/\.git/' | head -200
fi
