# UEFI (MacEFI J152F) BDS / BootPicker 분석 (2026-12-25 ~20:1x KST)

## 추출

- `uefi_firmware` (pip, uefi-firmware-parser) 로 `J152F.RELEASE.payload` (Intel SPI flash) 파싱.
  `uefi-firmware-parser -e -o uefi_out J152F.RELEASE.payload` → 1734 files, regions bios/me/gbe/pdr.
- BootPicker 관련 모듈: `uefi_out/regions/region-bios/volume-0x31000-.../file-.../section1/section1/
  volume-a881d567-.../file-d0caf5ca-.../section1.pe` (148,484 B) → copy
  `t2-boot-control/BDS_BootPicker.pe`.
- Ghidra project `ghidra-uefi/UEFI`, program `BDS_BootPicker.pe` (x86-64 PE).

## 문자열 (BDS 모듈)

- `BootPickerChoice` ×3, `CreateBootPickerChoiceVariable`, `Clear_BootPickerChoice`
- `#[BDS|>] BootPickerChoice set to:`, `#[BDS|>] BootNext set to:` ...
- `internet-recovery-mode` (변수) + 값: `RecoveryModeDisk`, `RecoveryModeNetwork`,
  `DiagsModeDisk`, `DiagsModeNetwork`, `DiagsOSModeNetwork`
- TDM 관련: `TDM ContH`, `TDM AKS H`, `TDM EFCBH/L`, `UTDM2.00H`, `#[TDM:USB+]`, `#[TDM:TB+]`
- `SetBootDevicePreference`, `BootPolicyBridgeOSUpdateFailed setting BootOrder to:`

## FUN_0000e841 (BootPicker 결과 처리)

- `FUN_0000ded2(L"BootPickerChoice", &local_38)` 로 BootPickerChoice 를 읽음
- `FUN_000177bb(L"internet-recovery-mode", ...)` 로 인터넷 복구 모드 값을 읽음
- 그 값을 `RecoveryModeDisk` / `RecoveryModeNetwork` / `DiagsModeDisk` / `DiagsModeNetwork` /
  `DiagsOSModeNetwork` 와 비교해 분기 → FUN_0000e075 / FUN_0000aec3 등 호출.
- 즉 BootPickerChoice / internet-recovery-mode 는 부트 선택을 조정하는 NVRAM 변수.

## 아직

- 이 변수들의 **정확한 저장 위치/GUID** — ioreg EFI Variables 덤프(70개)에는 없음(미설정/기본).
  `FUN_0000ded2` 의 내부(어떤 GUID/스토리지) 확인 필요 → 그러면 nvram -m 으로 set 시도 가능.
- BootPickerChoice 를 특정 값으로 넣으면 시동 디스크 선택이 강제되는지 실험.
- TDM 문자열 관련 TDM 진입 조건 함수 (TDM ContH 등) 확인.
