# [새 세션 지시] MacBookPro16,1 — Layer 3: 프리부트 안전망 (OpenCore NVRAM write + BootProtect)

전제: **Layer 1(자동업데이트 차단) + Layer 2(bootguard 설치, --check OK) 완료** · 지금 macOS 15.7.4 (24G517) Sequoia 성공 부팅.
bridgeOS 11.0.1 (24P6010) · data_ark Activated · mobileactivationd enabled · 패치됨.

## 목표 (Layer 3)
macOS 가 못 뜨는 상태(복구모드)에서도 **다음 부팅 때** Sequoia 성공값으로 자동 복귀 — macOS 보다 먼저 도는 OpenCore 로.
1. OpenCore `NVRAM → Add` : 매 부팅마다 성공값 기록
2. `Misc → Security → BootProtect = Bootstrap` (+ UEFI→Quirks→RequestBootVarRouting=true) : OC 부팅옵션 유지
3. (이번엔 안 함) RefindPlus sync_trust / Tahoe 시도 — 나중.

## golden 성공값 (bootguard/ 에 파일 있음)
- `efi-boot-device` 446B: bootguard/efi_boot_device.txt — 503E75A5-27AF-4B00-A774-655278EBD743 / 13A0423D-5B2C-459D-9D97-8523E8987593 (끝 %00)
- `efi-boot-device-data` 622: bootguard/efi_boot_device_data.txt (원 바이너리 276B)
- `Boot0080` 284B: bootguard/boot0080.hex / boot0080.txt / build from .esc
  **GUID 사본 3개**: 8BE4DF61-93CA-11D2-AA0D-00E098032B8C · A5CE328C-769D-11E9-94C7-8C85906BAC48 · 7C436110-AB2A-4BBB-A880-FE41995C9F82
- `BootOrder`: 8BE4DF61 쪽 0x8000 (2B), 7C436110 쪽 "8000" (ASCII 4B)
- 정책: StartupManagerPolicy %03 · StartupManagerManagedPolicy %00 · AppleSecureBootPolicy %01 · AppleSecureBootUefiPolicy %02
- boot-args(bridgeOS) : amfi_get_out_of_my_way=1 amfi_allow_any_signature=1 cs_enforcement_disable=1
- ▲ 위 값은 이 state 기준. Revive/재설치로 UUID 가 바뀌면 재생성.

## 할 일
0) **기록/백업 먼저**: `nvram -p` 저장 · `sudo bless --info /` · `diskutil list` · `diskutil apfs list`
   · **ESP(disk0s1) 전체 백업** (mount 후 cp -R 전 EFI 폴더) — 되돌리기용
1) **보안 설정**: Recovery → 유틸리티 → 시작 보안 유틸리티 → **"보안 없음(No Security)" + "외부/제거 가능한 미디어에서 시동 허용"**
   → 변경 전 값 기록 (AppleSecureBootPolicy 가 %01→0x00 으로 바뀜, StartupManagerPolicy 도)
2) **OpenCore config**:
   - `NVRAM → Add` (base64 `<data>`):
     · 7C436110-…: efi-boot-device, efi-boot-device-data
     · 8BE4DF61-…: Boot0080, BootOrder
     · A5CE328C-…: Boot0080
     (이름은 bootguard golden 값 — base64 로 변환: `base64 -i <file>` / python plistlib)
   - `NVRAM → Delete` 같은 키 먼저 · `NVRAM → WriteFlash=true`
   - `Misc → Security → BootProtect = Bootstrap` · `UEFI → Quirks → RequestBootVarRouting = true`
     (`BootProtect` 는 top-priority Boot9696 항목을 만들어 NVRAM reset 에도 유지)
   - `ocvalidate` 통과 확인
3) **설치**: ESP(disk0s1)에 EFI/OC (백업 후). (먼저 외장 USB EFI 로 시험해도 됨)
4) 재시동 → **Option → EFI Boot → OpenCore** → Sequoia 로 (picker 에서 선택) → 부팅 후 `nvram -p` 의 값들이 golden 그대로인지 확인.
5) 검증(가능하면): efi-boot-device 를 일부러 Tahoe 후보로 바꿔 → 재시동 → OpenCore 가 golden 으로 되돌리는지 확인 → 성공 확인.
6) **문서화**: config 파일·백업 위치·시험 결과·rollback (EFI 백업 복원 / 보안 원복 / DFU `TAHOE_RECOVERY_HOWTO_DETAIL.md`).

## 제약
- **볼륨 Erase · `nvram -c` · Tahoe 부팅 시도 금지**. Layer 3 작업만.
- 성공 상태를 잃지 말 것. 문제 시: 전원 OFF→ON → 비프음 → Option → Macintosh HD / `docs/TAHOE_RECOVERY_HOWTO_DETAIL.md`.
- 보안 없음으로 바꾸는 것 = 부팅 서명 완화 (SIP/SSV·bridgeOS 코드서명과는 별개). 원래 값 기록 필수.
- Layer 2 bootguard 는 계속 켜 둔다 (macOS 뜨면 그쪽이 먼저 잡음).


## 추가 — L4 T2 완화 (필수 포함): RefindPlus sync_trust
(L1·L2 완료, bootguard 재부팅 검증 완료 상태에서 L3 와 함께/이어서)

- 왜: L3 로 매 부팅 third-party(OpenCore) 경유 → T2 Boot Chain of Trust 가 깨져 "선택한 항목 거부/무응답" 가능 → 대비.
- RefindPlus (RefindPlusRepo/RefindPlus, rEFInd 포크) — latest release, x86_64.
  ESP 에 **/EFI/RefindPlus/RefindPlus.efi + config.conf** (또는 /EFI/BOOT/BOOTx64.efi) 로 설치. OpenCore 는 /EFI/OC 유지.
  config.conf Section 1 에:
      sync_trust macos verify
  (기타 선택: disable_check_compat / disable_check_amfi)
  → 3rd-party 로 Chain of Trust 가 깨진 경우 native reboot 로 선택한 macOS target 으로 부팅.
  Secure Boot "보안 없음" 은 L3 설정 그대로.
- 시험: Option → EFI Boot → RefindPlus 메뉴 → Macintosh HD → 정상 부팅 확인.
- CoT 증상(부팅 거부/무응답)이 있을 때 이 경로로 우회.
- 문서화 + rollback (EFI 백업 / EFI/RefindPlus 삭제 / 보안 원복).


## [추가] 내장 ESP(disk0s1) 에 직접 설치 (외장/USB 선행 없음)
- Sequoia 켜진 상태에서 `sudo diskutil mount disk0s1` → /Volumes/EFI
- **먼저 EFI 폴더 백업** (cp -R → ~/Desktop/EFI-BACKUP-*)
- 16,1 용 OpenCore EFI (BridgePatcher 4.0.0.2024000 재빌드 / 또는 generic OC + T2TahoeFixup -t2tahoeforce) 를
  `/Volumes/EFI/EFI/OC` 에 복사 (기존 EFI/Boot/bootx64.efi · Microsoft 폴더는 안 건드림)
- config: NVRAM Add golden + BootProtect=Bootstrap + RequestBootVarRouting · ocvalidate
- `diskutil unmount /Volumes/EFI` → 재시동 → **Option → EFI Boot → OpenCore picker → Macintosh Tahoe**
- 옛 "외장 EFI 먼저 → Option → EFI Boot" 방식이 아니라 내장 EFI 로 바로 부팅 — USB 필요 없음.
