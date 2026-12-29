# Option(⌥) 시동디스크 부팅 — 성공 레시피 (최종, 2026-12-27 17:43:51 KST)

상황: 14:21 TDM 성공 → TDM 으로 대상디스크 복원(macOS 15.7.4) → 이후 Option/시동디스크 부팅이 안 되던 문제.
결과: **17:43:51 부팅 성공** → macOS 로그인 OK · Option 시동 관리자 OK · 재부팅/전원 on/off 유지.
근거: FIX_OPTION_BOOT_AFTER_TDM.md (증상·원인·덤프) · success_verify / success_deep 덤프.

---

## A. 성공 상태 (이 값들이 되어 있어야 함)

| 항목 | 값 |
|---|---|
| data_ark | Activated · BrickState false |
| mobileactivationd | enabled |
| 패치 스냅샷 | `0x77d4`/`0x4e80` = `20008052c0035fd6` · `0x43934` = `60020000` · Sealed: Yes |
| Preboot UUID (IOMedia) | **503E75A5-27AF-4B00-A774-655278EBD743** |
| Preboot 경로 UUID | **13A0423D-5B2C-459D-9D97-8523E8987593** |
| 경로 | `\13A0423D-…\System\Library\CoreServices\boot.efi` |
| StartupManagerPolicy | **%03** |
| StartupManagerManagedPolicy | **%00** |
| AppleSecureBootPolicy | **%01** |
| BootOrder | **8000** |
| Boot0080 | 284B (아래 B-4) |
| efi-boot-device | IOMatch 503E75A5 / disk3s3 / Path \13A0423D-…\boot.efi |
| boot-args | **bridgeOS nvram: amfi 3종** (`amfi_get_out_of_my_way=1 amfi_allow_any_signature=1 cs_enforcement_disable=1`) — macOS `nvram -p` 에는 안 보임 (store 차이) |
| SystemStartupMute | %00 |
| Activation Lock Status | Disabled → `Authenticated Root: enabled` |

⚠ **Preboot UUID·경로는 Revive/복원으로 바뀐다** (이번: 13A0423D…, 이전: BD729B74…).
반드시 `nvram -x efi-boot-device` 로 **그 시점의 값**을 읽어서 쓰세요.

## B. 순서 (DFU 램디스크 SSH 에서)

1. 상태 확인: `xxd -p -s 30676 -l 8 /usr/libexec/mobileactivationd` → `20008052c0035fd6`
   · `launchctl print-disabled system | grep -i act` → enabled
2. **현재 Preboot 값**을 efi-boot-device 에서 읽는다:
   `nvram -x efi-boot-device` → UUID `503E75A5…` 와 Path `\13A0423D…` 확인
3. 정책 3값 (GUID-접두 이름으로, `nvram -m`):
   ```
   nvram -m "5eeb160f-45fb-4ce9-b4e3-610359abf6f8:StartupManagerPolicy=%03"
   nvram -m "5eeb160f-45fb-4ce9-b4e3-610359abf6f8:StartupManagerManagedPolicy=%00"
   nvram -m "94b73556-2197-4702-82a8-3e1337dafbfb:AppleSecureBootPolicy=%01"
   ```
   그리고 `nvram -m BootOrder=8000`
4. **Boot0080 (284B)** — `files/boot0080_284B_template_old.hex` (성공기 옛 hex) 에서
   **현재 Preboot 값으로 치환** 후 `nvram -m Boot0080=<%xx hex>` 로 기록:
   - IOMedia GUID `078FD16F-3160-4F66-8C78-18DE3009F83E` → 그 시점 Preboot UUID (LR 바이트열)
   - 경로 UUID `BD729B74-63C1-4627-A9D6-B46FBF522942` → 그 시점 경로 UUID (UTF-16LE)
   - 이번 치환 결과 = `files/boot0080_284B_success_current.hex`
   - 확인: `sudo ioreg -l -w0 | grep -o 'Boot0080"[^}]*}'` → 284B 항목 (300B "Mac OS X" 항목도 있음)
5. `boot-args` (bridgeOS nvram) = **amfi 3종** — 성공 상태에 있었음. macOS `nvram -p` 에 안 보이는 것은 store 차이
6. `sync; reboot` → **비프음** → 시동디스크 → macOS 로그인.
   (이번엔 성공 전에 한 번 더 실패 부팅(크래시) → 다음 부팅에 성공. 연속 시도 가능)

## C. 성공 후 검증 (macOS 에서)
- `nvram -p` (macOS) → StartupManagerPolicy %03 · AppleSecureBootPolicy %01 · BootOrder 8000 · Boot0080 · efi-boot-device
- bridgeOS `nvram -p` → `boot-args amfi 3종` (macOS 쪽엔 안 보임)
- `bless --info /` → `.../Preboot/13A0423D-…/System/Library/CoreServices/boot.efi`
- `diskutil apfs list` → Snapshot `38227E18-213A-4617-AF94-B87C629426B0` (Sealed: Yes)
- `system_profiler SPHardwareDataType` → Activation Lock Status: Disabled
- 스크립트: `verify_success_conditions.sh` · `verify_success_deep.sh`

## D. 이번에 효과 없던 것 (참고)
`manufacturing-enter-picker=true` · `StartupManagerPolicy`(GUID 없는 이름) ·
`bootRecoveryForActivation`/`PickerEntryReason`/`BootPickerChoice` (전부 not found) ·
`efi-boot-fallback-to-recovery-disabled=%01` · `nvram target-mode=1` ·
`AppleSecureBootPolicy` 만 단독 · `BootOrder` 만 단독 ·
(전부 "성공 상태가 되기 전의 부분" 이었음)


---

## ⭐ 공통 핵심 조건 — **비프음** (사용자 확인: "비프음이 들리면서 부팅이 됐다 = 활성화가 제대로 이루어지고 부팅된 것")

- **성공한 모든 부팅에서 공통적으로 비프음이 났다** (12/24 11:48 Option성공 · 12/27 05:33 1차 · 14:21 TDM성공 · 17:43:51 시동디스크성공).
- 비프음은 **그 부팅에서 mobileactivationd 가 `Successfully validated production UCRT.` → `Activation State: Activated` 로 전환됐을 때만** 났다.
  (이미 Activated 인 상태로 그냥 재부팅하면 비프음은 안 난다 — 13:37 관찰)
- 즉 **"활성화가 제대로 이루어지고 부팅된 것" = 비프음 → 부팅** 이 모든 성공의 공통 필수 조건.
  비프음이 없으면(복구모드/복구 등) 성공이 아니다.

---

## E. Option 경로 증상별 대응 (실패했던 것들)

| 증상 | 원인 후보 (확인) | 조치 |
|---|---|---|
| Option 눌러도 시동 관리자 안 뜸 | `Boot0080`/`BootOrder` 없음 · `efi-boot-device` 없음/옛 UUID | §B-2~5 (현재 Preboot 로 Boot0080 재작성 + BootOrder 8000) |
| 복구모드 → "Mac 활성화" → `Failed to create activation request` | mobileactivationd disabled 또는 **SIGKILL CODESIGNING** 크래시 | `/private/var/mobile/Library/Logs/CrashReporter/mobileactivationd-*.ips` 확인 · enabled · 패치 스냅샷(Sealed) 확인 |
| 시동디스크 선택 후 kernel panic → 복구모드 | 복원된 macOS(15.7.4) 부팅 실패 | (이번 성공 사례) Boot0080/정책 정렬 후 재시도 |
| 부팅 직후 복구모드 반복 | 상태가 Unactivated 로 리셋됨 | DFU→SSH 에서 `kickstart`(패치본) → `Activated` → reboot |
| 비프음이 안 남 | 그 부팅에서 활성화 검증 전환 없음 | "비프음 = 활성화 검증 통과 부팅" — 상태를 다시 확인 |
