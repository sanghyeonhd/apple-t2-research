#!/bin/bash
# READ-ONLY success-condition verifier (2026-12-27, after success).
# nvram/disk/ioreg/... 모두 읽기만 함. 아무것도 변경하지 않음.
OUT="$HOME/success_verify_$(date +%Y%m%d_%H%M%S).txt"
exec > >(tee "$OUT") 2>&1

echo "== 0. meta"; date; echo "output: $OUT"
echo "== 1. macOS / T2"
sw_vers
system_profiler SPiBridgeDataType | sed -n '1,20p'

echo "== 2. nvram -p (full)"
nvram -p

echo "== 3. key nvram vars"
for k in StartupManagerPolicy StartupManagerManagedPolicy AppleSecureBootPolicy BootOrder boot-args SystemStartupMute auto-boot bootdelay target-mode; do
  printf '%-30s | ' "$k"; nvram -x "$k" 2>/dev/null | tr -d '\n' | cut -c1-160; echo
done

echo "== 4. EFI vars via ioreg (grep)"
sudo ioreg -l -w0 | grep -E 'Boot0080|BootOrder|efi-boot-device|StartupManagerPolicy|AppleSecureBootPolicy|boot-args' | cut -c1-500

echo "== 5. Boot0080 details (size / path check)"
sudo ioreg -l -w0 | grep -o 'Boot0080"[^{}]*{[^}]*}' | cut -c1-200
echo "--- Boot0080 hex decode (path strings only):"
sudo ioreg -l -w0 | grep 'Boot0080" = <' | sed 's/.*<\([0-9a-fA-F]*\)>.*/\1/' | python3 -c '
import sys,re
for line in sys.stdin:
    b=bytes.fromhex(line.strip())
    s=b.decode("utf-16le","ignore")
    print("len",len(b)," has 13A0423D:",("13A0423D" in s)," has 503E75A5:",("503E75A5" in s), " path-ok:", "boot.efi" in s)
    print("  path:", re.findall(r"[\\/][0-9A-Fa-f-]{36}[^\x00]*boot\.efi", s)[:1])
'

echo "== 6. efi-boot-device (hex decode)"
nvram -x efi-boot-device 2>/dev/null | head -20 | cut -c1-300

echo "== 7. bless --info /"
bless --info / 2>&1 | sed -n '1,20p'

echo "== 8. disk / snapshots"
diskutil list
diskutil apfs list | grep -E 'APFS Volume|APFS Snapshot|Snapshot|Sealed|FileVault|Container|Name|Role' | head -40
diskutil apfs listSnapshots / 2>&1 | head -30

echo "== 9. security / amfi status (read-only)"
csrutil status 2>&1
spctl --status 2>&1
sudo kmutil showloaded 2>/dev/null | grep -i -E 'amfi|AppleMobileFileIntegrity' | cut -c1-200

echo "== 10. activation-related log (last 1h)"
log show --last 1h --predicate 'eventMessage CONTAINS[c] "activation"' --style compact 2>/dev/null | tail -20 | cut -c1-220

echo "== 11. mobileactivationd (macOS) status"
launchctl print system/com.apple.mobileactivationd 2>&1 | head -20 | cut -c1-200
ls -la /usr/libexec/mobileactivationd* 2>/dev/null | cut -c1-200

echo "== done: $OUT"
