#!/bin/bash
# Deep READ-ONLY success-evidence script (logs around the success boot).
OUT="$HOME/success_deep_$(date +%Y%m%d_%H%M%S).txt"
exec > >(tee "$OUT") 2>&1

echo "== boot time"; date; sysctl -n kern.boottime; uptime
echo "== last reboots"; last reboot | head -8

echo "== system_profiler SPHardwareDataType (activation/lock)"
system_profiler SPHardwareDataType | grep -i -E 'Model|Serial|Chip|activation|lock|UDID' | cut -c1-200

echo "== sealed root / SIP"
csrutil status
csrutil authenticated-root status 2>&1

echo "== snapshot list (full names)"
diskutil apfs listSnapshots / 2>&1 | head -40

echo "== activation-related unified log around success boot (last 2h)"
log show --last 2h --style compact --predicate 'eventMessage CONTAINS[c] "UCRT" OR eventMessage CONTAINS[c] "mobileactivationd" OR process == "mobileactivationd"' 2>/dev/null | tail -120 | cut -c1-230

echo "== bridge / T2 related log (last 2h)"
log show --last 2h --style compact --predicate 'eventMessage CONTAINS[c] "AppleBridgeOS" OR eventMessage CONTAINS[c] "T2" OR eventMessage CONTAINS[c] "bridgeos"' 2>/dev/null | tail -40 | cut -c1-230

echo "== pmset / sleep"; pmset -g | head -15

echo "== mobileactivationd (macOS) pid & launchctl"
pgrep -l mobileactivationd
launchctl print system/com.apple.mobileactivationd 2>&1 | sed -n '1,25p'

echo "== /var/db activation files"
ls -la /var/db/ 2>/dev/null | grep -i -E 'activation|ma-' | head

echo "== done: $OUT"
