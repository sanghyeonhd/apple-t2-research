# Ghidra 결과 (kernelcache.release.ibridge2p.dec)

분석 완료 19:46 (1시간). FindPolicyRefs + DecompileFuncs (logs/ghidra-findrefs.log, logs/ghidra-decomp-policy.log).

## 정책 로더: FUN_fffffff00664f41c

- nvramGetVariableBridgeOS 로 다음을 읽어 정책 구조체(param_1)에 저장:
  AppleSecureBootPolicy → +0x22f
  AppleSecureBootUefiPolicy → +0x230
  StartupManagerPolicy, StartupManagerManagedPolicy,
  AppleSecureBootManagedPolicy, AppleSecureBootWindowsPolicy, AppleSecureBootWindowsManagedPolicy,
  FirmwareSecurityMitigationsPolicy, AppleSecureVariableWriteInRecoveryTest, …
- **boot-args 로 덮어쓰기 가능한 이름** (FUN_fffffff00664e4e4 로 boot-args 파서 조회):
  macefi.secure_boot_policy
  macefi.startup_manager_policy
  macefi.secure_boot_managed_policy
  macefi.secure_boot_windows_managed_policy
  macefi.startup_manager_managed_policy
  macefi.firmware_security_mitigations_policy
  → boot-args 에 "macefi.startup_manager_policy=3 macefi.secure_boot_policy=0 ..." 를 넣으면
    nvram 을 안 거치고 정책이 적용되는 코드 경로 (실험 가치 있음).
- "AppleSecureBoot 'dmsb' tag found in MacEFI.img4" 로그 → MacEFI.img4 안 "dmsb" 태그가
  있으면 AppleSecureBootPolicy 를 0 으로 강제하는 분기 (param_1+0x261 bit0 검사).

## 다른 함수

- FUN_fffffff006652700: AppleSecureBootPolicy/AppleSecureBootUefiPolicy 를 다시 읽는 별개 로직.
- FUN_fffffff00664dbe8: AppleSecureBootPolicy 를 읽는 소비자 (MacEFI/IOMemoryMap 관련).
- FUN_fffffff006792d48: AppleSecureBootPolicy 를 읽는 소비자 (또 다른).
- FUN_fffffff0066530cc: efi-boot-args 를 읽는 함수
  ("%s - boot-args does not contain efi-boot-args").
- efi-boot-device / BootOrder / Boot0080 문자열은 kernelcache 에 **없음** →
  UEFI boot manager 는 iBoot/X86 UEFI 쪽.

## 다음

1. +0x22f/+0x230 필드를 소비하는 코드(조건 분기) 찾기 → 정책값 의미 (0/1/2/3) 확정.
2. boot-args macefi.* 로 정책 세팅 실험 (nvram -m 대신).
3. boot target 선택/지구본 분기 코드 찾기.
4. iBSS/iBoot image4 verifier 패치 (h4ck.kr/Hoolock 방법).

## FindFieldUse 스캔 (5,318,595 insns, 1863 hits)

0x22f (AppleSecureBootPolicy) 실제 ldrb 소비처:
  FUN_fffffff00664eb80 — getter: OSNumber::withNumber(policy, 0x20) → property 노출
  FUN_fffffff00664f41c — 로더 자신
  FUN_fffffff0066510b8 — **MacEFIManager multiboot/보안 상태 전이 머신**
  FUN_fffffff006652700 — 정책 재읽기
  FUN_fffffff0075101b8 / FUN_fffffff007514e10 — 다른 kext 쪽 (필드 우연 가능)

FUN_fffffff0066510b8 (MacEFIManager):
- 0..0xf "MultiBoot state" (X86BootState 로 publish).
- state 0xd -> ExitBS trigger (flag +0x22c=1)
- state 9,10 / 14 -> "OS booted state" -> +0x22b=1, publish X86OSBooted
- state 0xb: if (AppleSecureBootPolicy - 1 < 2)  (값 1 또는 2) -> OS booted 로 간주
  else (0 = No Security) -> 보안 상태 전이 로직으로 (LAB_00665136c)
- state 0xc 도 OS booted 경로.
=> AppleSecureBootPolicy=0(No Security)는 보안상태 전이를 다르게 타는 코드 경로가 있음.
   이 부분이 "외부부팅 막는 요소"와 연결되는지 다음에 더 봐야.

## 사용자 보고 (2026-12-25 ~19:50 KST)

인터넷 복구 화면을 마치고 부팅 시 **verbose 로그가 화면에 뜨고 → Mac 활성화 화면**으로 넘어갔다.
(그동안은 애플 로고 → 바로 지구본)  → boot-args(=-v) / 정책 변경이 어느 단계에서 효력?
DFU 는 잠시 미연결. 다음 DFU 시 nvram 상태 확인 (boot-args, StartupManagerPolicy 03 유지? etc)

## 추가 (19:5x KST)

* "Failed to create activation request" 는 mobileactivationd (bridgeOS) 에 없음 → macOS Recovery/Setup
  Assistant 쪽 문구. 외장 설치미디어는 지금 타겟에 연결되어 호스트에서 검색 불가.
* kernelcache strings: `FvAppSlingShot`, `40A0DDD2-77F8-4392-B4A3-1E7304206516:recovery-boot-mode`,
  "Failed to write recovery-boot-mode to NVRAM.", `BaseSystem`, `_vfs_is_basesystem`
  → 인터넷 복구(SlingShot)/globe 분기 관련 후보. 다음 FindPolicyRefs 같은 스크립트로 xref → 디컴파일.

## X86BootState 이름 (FUN_006652fe8 의 테이블 @ fffffff006f1da90) — 2026-12-25

0 Invalid, 1 Off, 2 PEI, 3 DXE, 4 EarlyBDS, 5 FvAppBootPicker, 6 FvAppTDM,
7 FvAppSlingShot, 8 FvAppPasswordUI, 9 LateBDS, 10 RecoveryOS, 11 Diags,
12 MacOS, 13 OtherOS, 14 ExitBS, 15 S3, 16 S4

→ 지구본 = 7 (FvAppSlingShot) · Option 선택 UI = 5 (FvAppBootPicker) · TDM = 6 (FvAppTDM)
→ 과거 로그 "X86BootState=6" = TDM 단계까지 진입 (05ac:1800 노출은 안 됨)
→ FUN_0066510b8 전이: 9/10 -> OS booted; 12 (MacOS) -> OS booted; 11 (Diags) -> policy 1/2 이면 OS booted;
  13 (OtherOS) -> ExitBS trigger; 14 -> ...; 15/16 = S3/S4.
