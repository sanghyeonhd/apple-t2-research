# 2026-12-26 15:00 KST — UEFI 변수 + hactivation 게이트 + 조합 재검증

## UEFI BDS UTF-16 변수 (BDS_BootPicker.pe)
PickerEntryReason(FUN e841, GetVariable 4byte), KeyPressRecoveryOS, picker-target-mode/multi-target-mode
(FUN 36bb, e5ea), bootRecoveryForActivation / BridgeOSActivationSupported (FUN 1c635, 변수 8byte ==1 체크),
AppleFailedBootPolicy/VolumeUUID, efi-boot-fallback-to-recovery-disabled, VersionBootNext/BootNext/BootPickerChoice.

## hactivation (bridgeOS mobileactivationd 11.0.1)
DeviceType::should_hactivate = *(self+0x14).
- 4 production-status chosen 값 비교 (certificate_production_status 등 == 특정 상수 조합) → true 가능
- is_internal_build (self+0x15) 일 때만: Gestalt ShouldHactivate, boot-arg iFPGA, allow_hactivation DT,
  DisableHactivation(defaults), /AppleInternal/Lockdown/.hactivateoff, VM ...
→ 생산 기기(is_internal_build false)에서는 사실상 비활성.
dealwith_activation: verify 실패→handle_deactivate→_use_hactivation 명시 돼 있으면 Activated 재설정.
data_migration_supported() == 0 (상수) → main 의 `(iVar2==0)` 조건 true → performMigration 항상 실행
→ dealwith_activation 항상 호출. (PreSydroDataMigrationCompleted 로 skip 불가)

## 성공 조합 재검증
- verify_ucrt PASS (anchor+UIK) 만이 정상 Activated 상태를 만든다.
- hactivation: production → 불가
- migration skip: 불가 (상수 0)
- daemon disabled: XPC 오류로 실패 화면
- FactoryActivated: KRA 는 ==kMAActivationStateActivated 만 true → false
- uchg: disk 만 보호, in-memory state Unactivated

## 2026-12-27 01:3x~ QEMU VM 재개 — 패치 daemon 이 AMFI 로 죽는 문제
- VM 재시작 → Terminal 열림(메뉴 시퀀스) → SHARE mount → /Volumes/SHARE/probe → hang (응답 없음)
- launchctl: com.apple.mobileactivationd state "spawn scheduled", last exit -9
- DiagnosticReports: exception "SIGKILL (Code Signature Invalid)" — EXC_BAD_ACCESS at module base+...
  → 바이트 패치한 mobileactivationd가 실행 거부됨.
- codesign -s - --force 로 ad-hoc 재서명 → kickstart 시 pid 221 로 잠깐 실행되나, probe 요청 시 또 죽음(같은 예외).
- boot-args 확인: "-v keepsyms=1 amfi_get_out_of_my_way=1" — 효과 없음.
- csrutil disable (SIP off; Apple Internal disabled, NVRAM protections disabled…) → reboot → 여전히 code signature invalid (16:40 .ips)
- 다음: AMFI 우회 옵션 더 (amfi=0x80, DYLD_INSERT_LIBRARIES after SIP off), 또는 자체 서명 XPC 서비스 대체
