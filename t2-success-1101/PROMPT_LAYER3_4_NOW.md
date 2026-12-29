# [새 세션 지시] MacBookPro16,1 — Layer 3 + Layer 4 (내장 ESP 에 OpenCore + RefindPlus) — 현재 상태

지금: macOS 15.7.4 (24G517) Sequoia 정상 부팅 · bridgeOS 11.0.1 (24P6010) · data_ark Activated · mobileactivationd enabled.
**완료됨**: Layer1 (자동업데이트 차단) · Layer2 bootguard 설치·재부팅 검증 · **보안 없음(AppleSecureBootPolicy 0x00)+외부부팅허용 설정, 부팅 OK**.
**할 차례**: Layer3 (OpenCore NVRAM write + BootProtect) · Layer4 (RefindPlus sync_trust) — **외장/USB 선행 없이 내장 ESP(disk0s1)에 직접 설치**.

## golden 성공값 (bootguard/ 폴더)
- efi-boot-device 446문자(444B) — bootguard/efi_boot_device.txt (503E75A5… / 13A0423D…)
- efi-boot-device-data 622문자(276B) — bootguard/efi_boot_device_data.txt
- Boot0080 284B — bootguard/boot0080.hex .txt .esc — GUID 3개: 8BE4DF61-93CA-11D2-AA0D-00E098032B8C · A5CE328C-769D-11E9-94C7-8C85906BAC48 · 7C436110-AB2A-4BBB-A880-FE41995C9F82
- BootOrder: 8BE4DF61 쪽 0x8000 (2B) / 7C436110 쪽 "8000"
- BootOrder/정책: StartupManagerPolicy %03 · StartupManagerManagedPolicy %00 · AppleSecureBootPolicy **0x00 (지금)** · AppleSecureBootUefiPolicy %02
- boot-args(bridgeOS): amfi_get_out_of_my_way=1 amfi_allow_any_signature=1 cs_enforcement_disable=1
- OpenCore NVRAM Add 용 plist 조각: files/opencore_nvram_add.plist (7C436110/8BE4DF61/A5CE328C, plutil OK, base64) — 사용/병합

## 할 일
1) ESP 백업·마운트: `diskutil list` → disk0s1 · `sudo diskutil mount disk0s1` → /Volumes/EFI
   `sudo cp -R /Volumes/EFI/EFI ~/Desktop/EFI-BACKUP-$(date +%m%d-%H%M)`  ← 필수
   (EFI/Boot/bootx64.efi · EFI/Microsoft … 기존 건드리지 않기)
2) **16,1 용 OpenCore EFI**: BridgePatcher 4.0.0.2024000 (OCLP-T2) 를 MacBookPro16,1 로 재빌드 (15,1 EFI 그대로 X).
   native 빌드가 안 되면 generic OpenCore + T2TahoeFixup `-t2tahoeforce` (+ `-t2acmfallback` 시험) · ocvalidate 통과.
3) `/Volumes/EFI/EFI/OC` 로 복사 + config:
   - NVRAM→Add golden (files/opencore_nvram_add.plist) · NVRAM→Delete 같은 키 · WriteFlash=true
   - Misc→Security→**BootProtect = Bootstrap** · UEFI→Quirks→**RequestBootVarRouting = true**
4) `/Volumes/EFI/EFI/RefindPlus/` (+ config.conf `sync_trust macos verify`) — L4
5) `diskutil unmount /Volumes/EFI` → 재시동 → **Option → EFI Boot (BridgePatcher (SSD)) → OpenCore picker → Macintosh Tahoe**
   → 성공 시 BootProtect 로 매 부팅 OC 경유. 실패 시 Option → Macintosh HD / 전원 OFF→ON / EFI 백업 복원
6) 검증·기록: `nvram -p` golden 유지? `--check` OK? · 문서화 · rollback 절차

## 제약
- Erase · nvram -c · Tahoe 볼륨 삭제 금지. 실패 시 성공 상태(Sequoia) 복귀 필수.
- 자세한 배경/절차: SAFETY_NET_PLAYBOOK.md · MASTER_PROCEDURE_DFU_TO_LAYER4.md · SIX_LAYER_SIMULATION_20261229.md ·
  NEXT_SESSION_LAYER3_PROMPT.md · OPENCORE_15INCH_PROCEDURE.md
