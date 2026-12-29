#!/bin/bash
# sudo bash install.sh   — bootguard 설치 (Sequoia 15.7.4 부팅 상태에서)
set -e
[ "$(id -u)" -eq 0 ] || { echo 'sudo 로 실행하세요'; exit 1; }
BASE="$(cd "$(dirname "$0")" && pwd)"
install -d /usr/local/etc/t2bootguard
install -m 755 "$BASE/bootguard.sh" /usr/local/etc/t2bootguard/bootguard.sh
install -m 644 "$BASE/efi_boot_device.txt" "$BASE/efi_boot_device_data.txt" "$BASE/boot0080.txt" "$BASE/boot0080.esc" /usr/local/etc/t2bootguard/
install -m 644 "$BASE/com.t2.bootguard.plist" /Library/LaunchDaemons/com.t2.bootguard.plist
chown root:wheel /Library/LaunchDaemons/com.t2.bootguard.plist
launchctl bootout system/com.t2.bootguard 2>/dev/null || true
launchctl bootstrap system /Library/LaunchDaemons/com.t2.bootguard.plist
launchctl print system/com.t2.bootguard | head -5
echo "installed. log: /var/log/t2bootguard.log"
