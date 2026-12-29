#!/bin/bash
# t2bootguard — 15.7.4(24G517) 성공 상태의 T2 부팅 항목을 부팅 때마다 확인·복구
# 설치 위치: /usr/local/etc/t2bootguard/   (com.t2.bootguard LaunchDaemon 이 RunAtLoad+5분마다 호출)
# 사용법:  sudo bash bootguard.sh            (고치기)
#          sudo bash bootguard.sh --check    (확인만)
BASE="${0%/*}"
LOG=/var/log/t2bootguard.log
NVRAM=/usr/sbin/nvram
MODE="${1:-fix}"

log(){ printf '%s %s\n' "$(/bin/date '+%F %T')" "$*" >> "$LOG" 2>/dev/null; }

# exact-value check: nvram -p 는 canonical %-escape 로 출력 (전체 일치로만 OK)
nvget(){ $NVRAM -p 2>/dev/null | /usr/bin/grep "^$1"$'\t' | /usr/bin/head -1 | /usr/bin/cut -f2-; }
is_ok_dev(){ [ "$(nvget efi-boot-device)" = "$(cat "$BASE/efi_boot_device.txt")" ]; }
is_ok_data(){ [ "$(nvget efi-boot-device-data)" = "$(cat "$BASE/efi_boot_device_data.txt")" ]; }
is_ok_b80(){ [ "$(nvget Boot0080)" = "$(cat "$BASE/boot0080.txt")" ]; }

bad=0
is_ok_dev || { bad=1; log 'BAD efi-boot-device'; }
is_ok_data || { bad=1; log 'BAD efi-boot-device-data'; }
is_ok_b80 || { bad=1; log 'BAD Boot0080'; }

if [ "$MODE" = "--check" ]; then
  if [ $bad -eq 0 ]; then echo 'OK: boot entries match the 15.7.4 success state'; else echo 'MISMATCH — run without --check to repair'; fi
  exit 0
fi

if [ $bad -eq 0 ]; then exit 0; fi

# --- repair ---
if ! is_ok_dev; then
  $NVRAM efi-boot-device="$(cat "$BASE/efi_boot_device.txt")" && log 'RESTORED efi-boot-device'
fi
if ! is_ok_data; then
  $NVRAM efi-boot-device-data="$(cat "$BASE/efi_boot_device_data.txt")" && log 'RESTORED efi-boot-device-data'
fi
if ! is_ok_b80; then
  V="$(cat "$BASE/boot0080.esc")"
  $NVRAM "Boot0080=$V" && log 'RESTORED Boot0080 (plain)'
  # GUID 자리별 사본 — macOS nvram 이 GUID 접두 이름을 받는지는 미검증 (결과를 로그에 남김)
  for g in A5CE328C-769D-11E9-94C7-8C85906BAC48 8BE4DF61-93CA-11D2-AA0D-00E098032B8C 7C436110-AB2A-4BBB-A880-FE41995C9F82; do
    $NVRAM "$g:Boot0080=$V" && log "RESTORED $g:Boot0080" || log "FAILED $g:Boot0080"
  done
fi
$NVRAM -p 2>/dev/null | /usr/bin/grep -q '^BootOrder.*8000' || { $NVRAM BootOrder=8000 && log 'RESTORED BootOrder=8000'; }
if [ -x /usr/sbin/bless ]; then
  /usr/sbin/bless --setBoot --volume / >> "$LOG" 2>&1 && log 'bless --setBoot --volume / done'
fi
log 'repair done (next reboot applies)'
exit 0
