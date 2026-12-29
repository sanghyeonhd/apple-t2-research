# TDM 성공 이후 — "되살리기"에서 Option/시동디스크 부팅 성공까지 전과정 + 성공 조건

기간: 2026-12-27 14:21 (TDM 성공) → 15:12 (대상디스크 복원) → Revive 2회 → 17:43:51 (시동디스크 부팅 성공)
대화록 원문: `SESSION_LOG_20261227_PART2_AFTER.md` (14:24~18:10, 2,820줄 — 사용자 발화+어시스턴트 답변+툴콜 전부)
성공 레시피: `OPTION_BOOT_SUCCESS_RECIPE.md` · 경위: `FIX_OPTION_BOOT_AFTER_TDM.md` · 덤프: `success_verify_*.txt` / `success_deep_*.txt`

## 0. 타임라인 (핵심 사건)

| 시각 | 사건 |
|---|---|
| 14:21 | TDM 성공 (비프음 → T 키 → TDM) |
| ~15:0x | TDM 으로 **대상디스크 복원** (macOS 15.7.4) → 15:12 "복원 완료" |
| 15:12 | 상태 확인: Activated · enabled · 패치 스냅샷 (상태는 성공때 그대로) |
| 15:12–15:34 | 이 reboot 부터 **복구모드**, "Mac 활성화" → `Failed to create activation request` · Option 키 안 뜸 · kernel panic. 여러 시도(Unactivated/kickstart, target-mode, manufacturing-enter-picker, nvram -m 정책(비GUID), 등) → 전부 실패 |
| **15:35** | **Revive #1** → bridgeOS 11.0.1(24P6010) 유지 · data_ark **Unactivated** · **디스크 패치 원복**(0x77d4=ff4301…) · 스냅샷 이름 **EB19119B…** (새 이름) |
| 15:35–16:35 | 블리츠(ret1+ucrt→kickstart→Activated→disable) → dd 5패치 → PERSIST6 → rename → enable → reboot → 또 실패(복구모드 / Failed to create activation request) |
| **16:40** | **Revive #2** → 같은 재적용 시퀀스 반복 (이때 스냅샷 이름은 EB19119B…) → 계속 실패 |
| 16:5x–17:2x | **GUID-접두 정책** `nvram -m "5eeb160f-…:StartupManagerPolicy=%03"` 등 → `BootOrder=8000` → **Boot0080(284B)을 현재 Preboot 로 치환해 nvram -m** → ioreg 에서 284B·300B 확인 |
| ~17:3x | **CrashReporter 로그 발견**: mobileactivationd 가 `SIGKILL - CODESIGNING · Invalid Page` (15:09 UTC 이후) → "Failed to create activation request" 의 원인. fault 페이지는 __TEXT 의 __OBJC 카테고리 메타데이터 |
| ~17:4x | `boot-args` amfi 3종 설정 → reboot → 또 crash(08:41 UTC) → DFU→gaster→SSH(검사만) → 전원 ON |
| **17:43:51** | **부팅 성공: 비프음 → 시동디스크 → macOS 15.7.4 로그인** · 이후 Option 시동 관리자 OK · 재부팅/전원 off-on 도 OK |

## 1. 성공 조건 (성공 덤프에서 확인 — 빠짐없이)

### (a) UEFI 부팅 항목 (가장 핵심 — erase/Revive 후 없어졌던 것)
- `Boot0080` **284B** — 성공기 옛 hex 기반, **현재 Preboot로 치환**:
  - IOMedia GUID `078FD16F-3160-4F66-8C78-18DE3009F83E` → `503E75A5-27AF-4B00-A774-655278EBD743`
  - 경로 UUID `BD729B74-63C1-4627-A9D6-B46FBF522942` → `13A0423D-5B2C-459D-9D97-8523E8987593`
  - 경로 `\13A0423D-5B2C-459D-9D97-8523E8987593\System\Library\CoreServices\boot.efi`
  - 파일: `files/boot0080_284B_template_old.hex` → 치환본 `files/boot0080_284B_success_current.hex`
- `BootOrder` = **8000**
- `efi-boot-device` / `efi-boot-device-data`: IOMatch UUID `503E75A5-…` · `BLLastBSDName disk3s3` · Path `\13A0423D-…\boot.efi`
- `bless --info /` → `/System/Volumes/Preboot/13A0423D-…/System/Library/CoreServices/boot.efi`

### (b) 정책 (bridgeOS `nvram -m`, GUID-접두 이름)
- `5eeb160f-45fb-4ce9-b4e3-610359abf6f8:StartupManagerPolicy` = **%03**
- `5eeb160f-…:StartupManagerManagedPolicy` = **%00**
- `94b73556-2197-4702-82a8-3e1337dafbfb:AppleSecureBootPolicy` = **%01**
  (macOS `nvram -p` 에서는 접두 없이 `StartupManagerPolicy %03` 등으로 보임)

### (c) 상태 (성공 때 유지되어야 할 것)
- data_ark **Activated** · BrickState false
- mobileactivationd **enabled**
- 패치 스냅샷: `0x77d4`/`0x4e80`=`20008052c0035fd6`, `0x43934`=`60020000` · **Snapshot Sealed: Yes**
  (스냅샷 `38227E18-213A-4617-AF94-B87C629426B0`, disk1s1s1, mount /)
- ucrt 1613
- `SystemStartupMute %00`
- Activation Lock Status: **Disabled** · SIP enabled · Authenticated Root enabled

### (d) 성공 상태에 **없는** 것 (조건 아님)
- **`boot-args` = amfi 3종** (bridgeOS nvram) — macOS `nvram -p` 에는 안 보임 (store 차이)
- auto-boot / bootdelay / target-mode 등 없음 (`nvram -p` 에 안 보임)
- `manufacturing-enter-picker` (초기에 set 했지만 후에 사라짐)
- GUID 없는 `StartupManagerPolicy` 등 (초기 시도)
- `bootRecoveryForActivation` · `PickerEntryReason` · `BootPickerChoice` · `internet-recovery-mode` : **not found**
- `efi-boot-fallback-to-recovery-disabled` (시도 후 삭제)

### (e) 당시 환경
- macOS 15.7.4 (24G517) · T2 fw 24P6010 (11.0.1) · Model MacBookPro16,1 · Serial C02CF0NRMD6W
- **외장 Elements 1TB (Catalina/Sequoia 설치미디어 + APFS 76GB) 연결 상태**
- internal disk0: EFI + APFS Container + `Install macOS Sequoia` 33.1GB

## 2. 성공 순서 (요약)
1. (Revive 후) 1차 blitz → dd 5패치 → 스냅샷 create/rename → enable → Activated
2. `efi-boot-device` 에서 그 시점 Preboot 값(UUID·경로)을 읽음
3. GUID-접두 정책 3값 + `BootOrder=8000`
4. Boot0080 284B (현재 Preboot 로 치환) `nvram -m Boot0080=<hex>`
5. (그 시점엔) `boot-args` amfi 3종 → reboot 1회 crash → DFU→gaster→SSH(검사) → 전원 ON
6. **17:43:51 → 비프음 → 시동디스크 → macOS 로그인 → Option OK**

※ 정직한 한계: 단독 원인을 A/B 로 분리하지 못함 (사용자 요청으로 A/B 안 함) — 위 "성공 상태 세트"가 확정 조건.


---

## ⭐ 공통 핵심 조건 — **비프음** (사용자 확인: "비프음이 들리면서 부팅이 됐다 = 활성화가 제대로 이루어지고 부팅된 것")

- **성공한 모든 부팅에서 공통적으로 비프음이 났다** (12/24 11:48 Option성공 · 12/27 05:33 1차 · 14:21 TDM성공 · 17:43:51 시동디스크성공).
- 비프음은 **그 부팅에서 mobileactivationd 가 `Successfully validated production UCRT.` → `Activation State: Activated` 로 전환됐을 때만** 났다.
  (이미 Activated 인 상태로 그냥 재부팅하면 비프음은 안 난다 — 13:37 관찰)
- 즉 **"활성화가 제대로 이루어지고 부팅된 것" = 비프음 → 부팅** 이 모든 성공의 공통 필수 조건.
  비프음이 없으면(복구모드/복구 등) 성공이 아니다.


> 참고: 15:12 "대상디스크 복원 완료" 의 **복원 세부 절차(어떤 도구로 어떤 볼륨을 복원했는지)는 세션 로그에 기록 없음** — 사용자가 TDM 상태에서 수행. 이 문서는 그 이후부터의 기록.
