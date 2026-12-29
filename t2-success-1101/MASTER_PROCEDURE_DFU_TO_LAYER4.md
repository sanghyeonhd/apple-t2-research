# 전체 절차 — DFU 복원 → Option 부팅 성공 → Layer1 → bootguard(L2) → 복구모드 보안 설정 → Layer3 → Layer4

(2026-12-29 기준 · MacBookPro16,1 · macOS 15.7.4 24G517 · bridgeOS 11.0.1 24P6010)

## 0. DFU → Sequoia 복원 (시작점)
1. 16인치 DFU(USB 0x1227) 확인. (호스트 15인치에서)
   ```
   cd /Users/deniallee/Desktop/apple-t2-research/checkm9
   GASTER_TIMEOUT=900 .venv/bin/python -u ../gaster-build/run_gaster.py ../bin/palera1n-macos-x86_64 \
     -r ../t2-analysis/ramdisk/ramdisk_patched.dmg -f -v      # 0x1227 → 0x8600
   ```
2. SSH 로 성공값 복원: `T2CMD='...' /usr/bin/expect -f /tmp/t2ssh.exp` (pw alpine, iproxy 2222 44)
   - Boot0080 284 — plain `nvram -m Boot0080=<%xx>` + **표준EFI GUID** `nvram -m "8BE4DF61-93CA-11D2-AA0D-00E098032B8C:Boot0080=<%xx>"` → ioreg **284×3**
     (A5CE328C… / 7C436110… 도 성공값인지 확인 — 과거 A5CE 만 Tahoe 값이던 적 있음)
   - efi-boot-device 446 (성공덤프) · efi-boot-device-data 622 → hex→xxd→`nvram -m …="$(cat …)"`
   - BootOrder 8000 · 정책 03/00/01 · boot-args(bridgeOS) amfi 3종
   - `sync; reboot`
3. 부팅: 안 되면 **전원 OFF → (수초) → 전원 ON** → **비프음** → **Option(⌥)** → **Macintosh HD (15.7.4)** → 부팅 완료.
   (복구모드가 뜨면 Option → Macintosh HD, 또는 전원 OFF→ON 재시도)

## 1. Sequoia 진입 확인 (부팅 후)
```bash
sw_vers | grep -E 'ProductVersion|BuildVersion'        # 15.7.4 / 24G517
nvram -p | grep -E 'efi-boot-device|Boot0080|BootOrder'
sysctl -n hw.model                                       # MacBookPro16,1
```
- 성공값 상태면 다음으로.

## 2. Layer 1 — 자동 업데이트 차단
```bash
sudo softwareupdate --schedule off
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticCheckEnabled -bool false
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticDownload -bool false
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate CriticalUpdateInstall -bool false
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticallyInstallMacOSUpdates -bool false
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate ConfigDataInstall -bool false
```
+ 시스템 설정 → 일반 → 소프트웨어 업데이트 → 자동 업데이트 모두 OFF. Tahoe 업데이트 알림 절대 금지.

## 3. Layer 2 — bootguard 설치
(zip: SAFETYNET_DEEPSEEK_BUNDLE_20261229.zip → bootguard/)
```bash
cd bootguard
sudo bash install.sh
sudo bash /usr/local/etc/t2bootguard/bootguard.sh --check      # → "OK: boot entries match the 15.7.4 success state"
sudo launchctl print system/com.t2.bootguard | head -20
sudo cat /var/log/t2bootguard.log
```
→ **재시동 1회** → 다시 `--check` · 로그 확인 (RunAtLoad 동작).  ← 사용자 확인 완료됨

## 4. 복구모드에서 보안 옵션 변경 (Layer 3 전제)
1. 재시동 → **⌘R** (Intel Mac) 길게 → macOS 복구.
2. 상단 메뉴 **유틸리티 → 시작 보안 유틸리티(Startup Security Utility)** → 관리자 인증.
3. **"보안 시동" → "보안 없음(No Security)"** · **"외부 또는 제거 가능한 미디어에서 시동 허용"** 체크 → 재시동.
   - 변경 전 기록: AppleSecureBootPolicy %01 → **0x00** / StartupManagerPolicy %03 → (값 확인)
   - bootguard 는 정책 검사 안 하므로 계속 OK 여야 함 (확인: `--check`)
4. 부팅 후 확인: `nvram -p | grep -E 'AppleSecureBoot|StartupManager'` → 00 등.

## 5. Layer 3 — OpenCore NVRAM write + BootProtect
- 백업(ESP disk0s1, nvram) → config.plist:
  - `NVRAM → Add`: 7C436110…(efi-boot-device 444B, efi-boot-device-data 276B) ·
    8BE4DF61…(Boot0080 284B, BootOrder 0x8000) · A5CE328C…(Boot0080 284B) (base64 data; `/tmp/sim_opencore_nvram_add.plist` 형식)
  - `NVRAM → Delete` 같은 키 · `WriteFlash=true`
  - `Misc → Security → BootProtect = Bootstrap` · `UEFI → Quirks → RequestBootVarRouting=true`
  - `ocvalidate` 통과 → ESP에 EFI/OC 설치
- 재시동 → Option → EFI Boot → OC → Sequoia → verify 값 그대로.
- (자세히: NEXT_SESSION_LAYER3_PROMPT.md)

## 6. Layer 4 — RefindPlus sync_trust (T2 완화)
- ESP `/EFI/RefindPlus/RefindPlus.efi + config.conf`; config.conf: `sync_trust macos verify`
- Option → EFI Boot → RefindPlus → Macintosh HD → 정상 부팅 확인.
- (자세히: NEXT_SESSION_LAYER3_PROMPT.md 추가 부분)

## 7. 기록/검증
- `nvram -p` · `ioreg` Variables · `bless --info /` · `diskutil apfs list` 새 덤프
- `/var/log/t2bootguard.log`, `--check` 출력
- 실패하면: 전원 OFF→ON → 비프음 → Option → Macintosh HD · TAHOE_RECOVERY_HOWTO_DETAIL.md

---

## [추가 · 2026-12-29] 내장 EFI(disk0s1) 에 OpenCore 를 "직접" 설치해서 부팅 — 외장하드 선행 없이

지금까지는 15인치에서 하던 방식(외장 EFI/USB 먼저 → Option → EFI Boot …)을 그대로 했지만,
16,1 에서는 **Sequoia 가 켜진 상태에서 내장 ESP(disk0s1)에 OpenCore(OCLP-T2= BridgePatcher) EFI 를 바로 심고,
그 EFI 로 부팅**하는 “내장 설치” 방식으로 간다. (USB 의존 없음 · 외장 없이도 가능)

### 0) 전제
- 방금 "보안 없음(AppleSecureBootPolicy 0x00) + 외부 부팅 허용" 설정 완료 → **Sequoia 정상 부팅 확인됨** ✓
- Layer2 bootguard 설치·`--check` OK ✓
- ▲ 이제 L3(OpenCore NVRAM write + BootProtect) + L4(RefindPlus sync_trust) 를 **모두 내장 ESP** 로.

### 1) ESP 백업·마운트
```bash
diskutil list                                   # disk0s1 = EFI (EFI System Partition)
diskutil info disk0s1 | grep -E 'Mount Point|Partition Type|Volume Name'
sudo diskutil mount disk0s1                     # 보통 /Volumes/EFI 에 마운트
ls -la /Volumes/EFI/EFI                         # 기존 내용 확인 (이전에 내장 OpenCore 넣었던 흔적 있을 수 있음)
sudo cp -R /Volumes/EFI/EFI   ~/Desktop/EFI-BACKUP-$(date +%m%d-%H%M)   # 필수. 롤백용.
```
- **기존 EFI/Boot/bootx64.efi · EFI/Microsoft/Boot/bootmgfw.efi 등은 건드리지 말 것** (Windows 부트).
  새 폴더 `/Volumes/EFI/EFI/OC` 추가만 한다(이미 OC 있으면 새로 만든 것으로 교체, 먼저 백업).
- 스크립트/복원용 파일은 USB 백업으로도 (Layer5 연계).

### 2) 16,1 용 OpenCore EFI 만들기 (15인치 EFI 그대로는 X)
- **BridgePatcher 4.0.0.2024000 (OCLP-T2 기반)** 를 MacBookPro16,1 로 빌드 (15,1 은 dropped 모델이라 16,1 용으로 재빌드/모델 변경 필요).
  - BridgePatcher 가 native model 로 빌드를 못 하게 하면 → OpenCore generic + `T2TahoeFixup` force 설정:
    `-t2tahoeforce` ( + 시험적으로 `-t2acmfallback`)
  - 15,1 의 `05-EFI-GENERATED/OpenCore-Build-MacBookPro15,1` 은 **참고**만 (SMBIOS/board-id 값이 15,1 것).
- EFI 구성: `/EFI/OC/` (config.plist·Booter·OpenCore.efi …) · 경우에 따라 `System/` (BridgePatcher).
- **ocvalidate** 통과 확인 (부팅 전).

### 3) NVRAM Add + BootProtect (L3 와 동시에)
- `/Volumes/EFI/EFI/OC/config.plist`:
  - NVRAM→Add: 7C436110…/8BE4DF61…/A5CE328C… golden (444/276/284 B) + BootOrder
  - NVRAM→Delete 같은 키 · WriteFlash=true
  - Misc→Security→**BootProtect = Bootstrap** · UEFI→Quirks→**RequestBootVarRouting=true**
- (L4) `/Volumes/EFI/EFI/RefindPlus/` + config.conf `sync_trust macos verify`

### 4) 부팅
1. `diskutil unmount /Volumes/EFI`
2. 재시동 → **Option(⌥)** → **EFI Boot** (또는 BridgePatcher (SSD)) → **OpenCore picker** → `Macintosh Tahoe` (또는 Sequoia)
3. 성공하면: 이 EFI 가 "내장 기본" (BootProtect 로 매 부팅 OC 경유) — **외장하드 없이** 동작.
4. 실패 시: Option → Macintosh HD (Sequoia) / 전원 OFF→ON / EFI 백업 복원 (`sudo diskutil mount disk0s1` → 원복 복사).

### 주의
- 내장 ESP 에 EFI 를 쓰는 것 = Windows/기존 부트 파일을 실수로 덮지 않게 이름 확인.
- BootProtect 를 켜면 매 부팅 OC 경유 (예전 15인치의 "외장 먼저" 방식과 다름, USB 상관없음).
