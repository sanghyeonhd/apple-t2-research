#!/bin/bash
# Tahoe VM(VMware Fusion 등) 안에서 실행 — 읽기 전용, 값 추출.
#   실행: bash extract_tahoe_vm_info.sh     (일부는 sudo 필요 → 아래 print 안내)
OUT="$HOME/tahoe_vm_info_$(date +%Y%m%d_%H%M%S).txt"
exec > >(tee "$OUT") 2>&1

echo "== 0. meta"; date; sw_vers; uname -a
echo "== 1. diskutil list"; diskutil list
echo "== 2. diskutil apfs list"; diskutil apfs list | head -250
echo "== 3. system volume info"; diskutil info / | head -40
echo "== 4. Preboot volume info"; diskutil info /System/Volumes/Preboot | head -40
echo "== 5. Preboot listing"; ls -la /System/Volumes/Preboot/ 2>&1
echo "== 6. Preboot UUID folders → boot.efi"
for d in /System/Volumes/Preboot/*/; do
  echo "-- $d"
  ls -la "$d/System/Library/CoreServices/boot.efi" 2>&1
  ls "$d/System/Library/CoreServices/" 2>/dev/null | head -20
done
echo "== 7. bless --info /"; sudo bless --info / 2>&1 | head -20
echo "== 8. snapshots"; diskutil apfs listSnapshots / 2>&1 | head -30
echo "== 9. csrutil"; csrutil status; csrutil authenticated-root status
echo "== 10. nvram (VM — 참고용, 실기 T2 NVRAM 아님)"; nvram -p | head -40
echo "== 11. install log (tail)"; ls -la /var/log/install.log* 2>/dev/null; tail -60 /var/log/install.log 2>/dev/null
echo "== 12. SystemVersion"; cat /System/Library/CoreServices/SystemVersion.plist
echo "== 13. ioreg boot vars (VM 참고)"; ioreg -l -w0 | grep -iE 'Boot0080|BootOrder|efi-boot-device' | cut -c1-500 | head -10
echo "== 14. volume UUIDs"
for v in / /System/Volumes/Data /System/Volumes/Preboot; do
  echo "## $v"
  diskutil info "$v" 2>/dev/null | grep -iE 'Volume UUID|Disk / Partition UUID|Device Identifier|Name \('
done
echo "== 15. prefetch / other startup files"
ls -la /System/Library/CoreServices/ 2>/dev/null | head -30

echo "== 16. diskutil info -plist / (VolumeUUID/DiskUUID)"
diskutil info -plist / | head -120
echo "== 17. diskutil info -plist /System/Volumes/Preboot"
diskutil info -plist /System/Volumes/Preboot | head -120
echo "== 18. diskutil apfs list -plist (head)"
diskutil apfs list -plist | head -200
echo "== 19. APFS snapshots detail"
diskutil apfs listSnapshots / 2>&1 | head -60
echo "== 20. Preboot folder ↔ boot.efi hard check"
for d in /System/Volumes/Preboot/*/; do
  if [ -f "$d/System/Library/CoreServices/boot.efi" ]; then echo "OK $d"; else echo "NO boot.efi $d"; fi
done
echo "== 21. df / mounts"
df -h | head -20; mount | head -20
echo "== 22. reference: host(15.7.4) 성공값 (비교용)"
echo "  15.7.4: IOMatch UUID=503E75A5-27AF-4B00-A774-655278EBD743 · 경로UUID=13A0423D-5B2C-459D-9D97-8523E8987593 · disk3s3"
echo "  => Tahoe 에서는 16/17 의 Volume UUID 들과 5/6 의 폴더이름으로 IOMatch·Path UUID 를 정한다"


echo "== 23. FileVault"; fdesetup status 2>&1 | head -5
echo "== 24. activation/mobileactivationd (VM)"
launchctl print system/com.apple.mobileactivationd 2>&1 | head -15
sudo launchctl print-disabled system 2>/dev/null | grep -i activation | head -3
ls -la /usr/libexec/mobileactivationd 2>/dev/null
echo "== 25. recent activation log"
log show --last 30m --style compact --predicate 'eventMessage CONTAINS[c] "activation" OR eventMessage CONTAINS[c] "UCRT"' 2>/dev/null | tail -30 | cut -c1-220
echo "== 26. install artifacts"
ls -la /Applications 2>/dev/null | grep -i 'install' | head
ls -la /var/log/install.log* 2>/dev/null
ls -la /var/db/.AppleSetupDone 2>/dev/null | head -2
echo "== 27. candidate efi-boot-device values (자동 계산)"
PB_VOL=$(diskutil info /System/Volumes/Preboot 2>/dev/null | awk -F': *' '/Volume UUID/{print $2}' | tr -d ' ')
echo "Preboot Volume UUID = ${PB_VOL:-<unknown>}"
for d in /System/Volumes/Preboot/*/; do
  [ -f "$d/System/Library/CoreServices/boot.efi" ] && echo "PATH_UUID(dir) = $(basename "$d")  boot.efi OK"
done
echo "  -> efi-boot-device IOMatch UUID 후보 = 위 Preboot Volume UUID"
echo "  -> Path = \\<dir UUID>\\System\\Library\\CoreServices\\boot.efi"
echo "== 28. summary of what to send back"
echo "   (a) Preboot Volume UUID  (b) Preboot dir UUID  (c) sw_vers  (d) snapshot sealed?"
echo "   (e) bless --info / 출력  (f) diskutil apfs list 의 Tahoe 볼륨/스냅샷"


echo "== 29. getBoot / sysctl"
sudo bless --getBoot 2>&1 | head -5
sysctl -n kern.bootuuid 2>/dev/null
sysctl -n kern.osproductversion 2>/dev/null; sysctl -n hw.model 2>/dev/null
sysctl -n kern.bootsessionuuid 2>/dev/null | head -1

echo "== 30. boot.efi file info (arch)"
for d in /System/Volumes/Preboot/*/; do
  f="$d/System/Library/CoreServices/boot.efi"
  if [ -f "$f" ]; then file "$f" 2>/dev/null | cut -c1-200; md5 "$f" 2>/dev/null; ls -la "$f"; fi
done

echo "== 31. candidate JSON"
PB_VOL2=$(diskutil info /System/Volumes/Preboot 2>/dev/null | awk -F': *' '/Volume UUID/{print $2}' | tr -d ' ')
DIR=""
for d in /System/Volumes/Preboot/*/; do [ -f "$d/System/Library/CoreServices/boot.efi" ] && DIR=$(basename "$d"); done
cat > "$HOME/tahoe_candidate.json" <<JSON
{"preboot_volume_uuid": "$PB_VOL2", "preboot_dir_uuid": "$DIR",
 "path": "\\\\$DIR\\\\System\\\\Library\\\\CoreServices\\\\boot.efi",
 "note": "efi-boot-device IOMatch UUID = preboot_volume_uuid; Path = 위 path (JSON escape 확인)"}
JSON
cat "$HOME/tahoe_candidate.json"
echo "== 32. macOS version file (product)"
/usr/bin/defaults read /System/Library/CoreServices/SystemVersion ProductVersion 2>/dev/null
/usr/bin/defaults read /System/Library/CoreServices/SystemVersion ProductBuildVersion 2>/dev/null


echo "== 33. all UUID-ish lines (for Boot0080 device path mapping)"
for v in / /System/Volumes/Data /System/Volumes/Preboot /System/Volumes/Recovery; do
  echo "### $v"; diskutil info "$v" 2>/dev/null | grep -i uuid
done
diskutil apfs list 2>/dev/null | grep -i uuid | head -30
diskutil apfs list 2>/dev/null | grep -i -E 'Volume Group|APFS Container Reference' | head -10
echo "== 34. diskutil info -plist /System/Volumes/Data (head)"
diskutil info -plist /System/Volumes/Data | head -120
echo "== 35. 컨테이너 uuid 등 (apfs list -plist grep)"
diskutil apfs list -plist 2>/dev/null | grep -i -E 'UUID|Snapshot|Name' | head -80

echo "== done: $OUT"
echo "(값을 옮길 때는 이 파일 그대로 복사 — 원문 보존)"
