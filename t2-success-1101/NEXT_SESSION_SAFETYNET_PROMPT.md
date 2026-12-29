# [새 세션 지시] MacBookPro16,1 — DFU 없이 되돌리는 안전망 설치 (Layer 1·2)

지금 이 Mac 은 **macOS 15.7.4 (24G517) Sequoia 로 정상 부팅된 성공 상태**다.
bridgeOS 11.0.1 (24P6010) · data_ark Activated · mobileactivationd enabled · 패치됨(30676·20096=20008052c0035fd6, 276788=60020000).
(512GB 볼륨에 macOS 26.7.5 Tahoe 복제본이 있으나 **이번 세션에서 절대 건드리지 않는다.**)

## 배경 (짧게)
Tahoe 부팅 시도 → 복구모드 → 매번 DFU(0x1227)→gaster→SSH→nvram 수동복원을 반복했다. 이걸 없애는 안전망을 지금 설치한다.
성공값: Boot0080 284×3 (8BE4DF61… / A5CE328C… / 7C436110…) · efi-boot-device 446 (503E75A5-27AF-4B00-A774-655278EBD743,
13A0423D-5B2C-459D-9D97-8523E8987593, 끝 %00) · efi-boot-device-data 622 · BootOrder 8000 ·
StartupManagerPolicy %03 · StartupManagerManagedPolicy %00 · AppleSecureBootPolicy %01 · boot-args(bridgeOS) amfi 3종.

## 이번 세션에서 할 일 (이 순서)
### 1) Layer 1 — 자동 업데이트 차단 (필수)
```bash
sudo softwareupdate --schedule off
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticCheckEnabled -bool false
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticDownload -bool false
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate CriticalUpdateInstall -bool false
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticallyInstallMacOSUpdates -bool false
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate ConfigDataInstall -bool false
```
+ 시스템 설정 → 일반 → 소프트웨어 업데이트 → 자동 업데이트 모두 OFF 확인. Tahoe 업데이트 알림/설치 절대 금지.

### 2) Layer 2 — bootguard 설치
zip 안의 `bootguard/` 를 적당한 곳(예: ~/Downloads)에 풀고:
```bash
cd bootguard
sudo bash install.sh
sudo bash /usr/local/etc/t2bootguard/bootguard.sh --check        # → "OK: boot entries match the 15.7.4 success state"
sudo launchctl print system/com.t2.bootguard | head -20
sudo cat /var/log/t2bootguard.log
```
- 재시동 1회 후 `--check` 와 로그를 다시 확인 (RunAtLoad 로 돌았는지).
- 그 다음(선택·가능하면) **검증**: 일부러 efi-boot-device 등을 바꾸지 말고, 대신 스크립트의 시뮬레이션 결과를 읽어 확인
  (`BOOTGUARD_SIMULATION_20261229.md`). 실제 nvram 변경 실험은 하지 말 것.

### 3) 결과 기록
- 설치 전후 `nvram -p | grep -E 'efi-boot-device|Boot0080|BootOrder|Secure|StartupManager'` 저장.
- `/var/log/t2bootguard.log`, `--check` 출력을 문서로 남길 것.
- 이후 Layer 3 (OpenCore NVRAM write / BootProtect)는 이번 세션 밖 — 문서 `SAFETY_NET_PLAYBOOK.md` 참조만.

## 이 zip 에 든 것
- `PROMPT.md` (이 문서) 
- `SAFETY_NET_PLAYBOOK.md` — 5계층 방어 설계 전체
- `BOOTGUARD_SIMULATION_20261229.md` — 시뮬레이션 결과·한계
- `bootguard/` (bootguard.sh · install.sh · com.t2.bootguard.plist · efi_boot_device.txt · efi_boot_device_data.txt · boot0080.txt · boot0080.esc · README.md)
- `ONE_SHOT_SUCCESS_GUIDE.md` · `TAHOE_RECOVERY_HOWTO_DETAIL.md` · `TAHOE_BOOT_DECISION_PLAN.md` · `OPTION_BOOT_SUCCESS_RECIPE.md`
- `dumps/success_dump_1750.txt` · `files/boot0080_284B_success_current.hex`

## 제약 (반드시)
- **volumes Erase·`nvram -c`·Tahoe 시도 금지**. 이번 세션은 안전망 설치만.
- 성공값(nvram)을 바꾸는 실험 금지. (bootguard 설치는 값 변경 아님)
- 문제가 생기면 상태 보고. 복구: `TAHOE_RECOVERY_HOWTO_DETAIL.md` / 전원 OFF→ON → 비프음 → Option → Macintosh HD.
- bootguard 한계: macOS 가 못 뜨면(복구모드) 못 돈다 / GUID 사본(A5CE…,8BE4…)은 `nvram -p`에 안 보이므로 못 잡을 수 있음 → Layer 3 가 보완.
