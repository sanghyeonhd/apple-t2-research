# [새 세션 지시] MacBookPro16,1 — 외장 USB EFI + 최소 config OpenCore 로 시험

## 현재 상태 (2026-12-29 14:3x)
- **Sequoia 15.7.4 (24G517) 정상 부팅 복귀** (L3 실패로 추가된 nvram 8개 삭제 후) ✓
- L1 완료 · L2 bootguard 설치·검증 완료. nvram = 성공 baseline (변수 92 · Boot0080 284×3 일치 · efi-boot-device 503E75A5/13A0423D · data 622 golden).
- ⚠ **AppleSecureBootPolicy = %01** (L3 중 "보안 없음(0x00)" 이 풀림) → 다시 "보안 없음" 필요.
- L3 실패의 원인 후보: BridgePatcher config 가 NVRAM 에 쓴 **csr-active-config(03080000) · boot-args "keepsyms=1 -no_compat_check" · IAS_ENV_SKIP_ATTESTATION 1 · run-efi-updater No · BridgePatcher-* · Boot0001(OpenCore)** → 이걸 삭제하니 Sequoia 복귀.
- 내장 ESP(disk0s1) 에 L3 때의 OpenCore/BridgePatcher 파일이 남아있을 수 있음 (정리 필요).

## 목표 — "최소 config 외장 EFI" 한 번의 깨끗한 시험
내장 ESP 는 건드리지 않고 **외장 USB EFI(OpenCore)** 로 부팅.
**NVRAM Add 에서 위 충돌 항목들을 모두 빼고**, golden + BootProtect 만.

## 할 일 (순서)
0) (필요 시) **보안 없음 다시**: 복구모드 시작 보안 유틸리티 or `sudo nvram AppleSecureBootPolicy=%00` → 재시동 → `nvram -p | grep AppleSecureBootPolicy` 로 0x00 확인.
   (이번에도 %01 이면 OpenCore 는 못 뜸.)
1) **내장 ESP 정리(선택)**: `sudo diskutil mount disk0s1` → /Volumes/EFI → L3 때 추가된 `EFI/OC` 등을 백업 후 제거/이름변경(원 EFI 백업과 대조). 
   - Option 시동 관리자의 "EFI Boot" 가 내장/외장 중 어느 것인지 구분해야 함 — 내장 것을 정리해 두면 헷갈리지 않음.
   - **EFI/Boot/bootx64.efi · EFI/Microsoft 는 건드리지 말 것.**
2) **외장 USB(ESP, FAT32)**: `/EFI/OC/…` + `/EFI/BOOT/BOOTx64.efi` (OpenCore) — 최소 구성.
   - 기반: BridgePatcher 4.0.0.2024000 의 OpenCore 구조 / 또는 OpenCore 1.0.x 표준.
   - **kext 최소**: Lilu/WhateverGreen 등 불필요한 것 · **T2TahoeFixup 은 제외/비활성** (16,1 은 native Tahoe 지원 모델, dropped 전용 kext).
   - drivers 최소 (OpenRuntime 등 기본).
3) **config.plist (최소 NVRAM)**:
   - `NVRAM → Add` : **golden 만** — `files/opencore_nvram_add.plist` (7C436110…: efi-boot-device 444B·efi-boot-device-data 276B / 8BE4DF61…: Boot0080 284B·BootOrder 0x8000 / A5CE328C…: Boot0080 284B)
   - **넣지 말 것**: csr-active-config · boot-args(7C436110) · IAS_ENV_SKIP_ATTESTATION · run-efi-updater · BridgePatcher-* · Boot0001
   - `NVRAM → Delete` : 같은 golden 키
   - `Misc → Security → BootProtect = Bootstrap` (+ UEFI→Quirks→RequestBootVarRouting=true) — ※ Bootstrap 은 Boot9696 엔트리를 만듦
   - `ocvalidate` 통과
4) **시험**: 재시동 → **Option → EFI Boot (외장 USB)** → OpenCore picker →
   - 먼저 **Macintosh HD (Sequoia)** 선택: 이 최소 OC 로 Sequoia 가 정상 부팅되는지.
   - 성공하면 → **Macintosh Tahoe** 선택: Tahoe 결과 (성공/복구모드/꺼짐).
5) **결과 기록**: 어디서 멈추는지(OC picker? 부팅중? 커널?), 화면 사진, nvram 새로 생긴 항목(8개 재발?).
6) **실패 시 복귀**: 그 새 변수들 삭제 → 성공 baseline (필요시 DFU) · USB 뽑고 Option → Macintosh HD · Boot9696 있으면 정리.
   - 이 최소 구성에서도 Sequoia 가 안 뜨면 → **"OpenCore 경로는 이 기기에서 안 됨" 결론** (그때 손 떼기 OK).

## 참고
- golden·값: `bootguard/efi_boot_device.txt`(446) · efi_boot_device_data.txt(622) · boot0080.hex · `files/opencore_nvram_add.plist`
- 배경: SAFETY_NET_PLAYBOOK.md · MASTER_PROCEDURE_DFU_TO_LAYER4.md · SIX_LAYER_SIMULATION_20261229.md
- 제약: Erase · nvram -c · Tahoe 볼륨 삭제 금지. 내장 ESP 원본 백업 필수.
