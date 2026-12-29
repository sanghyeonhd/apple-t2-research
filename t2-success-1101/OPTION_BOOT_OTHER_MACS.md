# 다른 맥북프로에서도 Option(⌥)·시동디스크 부팅 성공 — 적용 문서

전제: `APPLICABILITY_OTHER_MACS.md` 의 TDM 성공 조건(bridgeOS 11.0.1 24P6010 + 패치 offset 일치)을
만족하는 T2 Mac. 이 문서는 그 뒤 **"TDM/복원 이후 Option 키 → 시동디스크 부팅"** 을 다른 기기에서도 뚫는 법.

## 0. 결론 — 무엇이 기기 독립이고 무엇이 기기별인가

| 공통(그대로 쓰는 것) | 기기별(반드시 그 기기의 값을 읽어서) |
|---|---|
| 절차·순서 (이 문서 §2) | **Preboot IOMedia UUID** (예 503E75A5-…) |
| `BootOrder=8000` | **Preboot 경로 UUID** (예 13A0423D-…) — efi-boot-device 의 Path 앞 |
| GUID 정책 3값: StartupManagerPolicy %03 · ManagedPolicy %00 · AppleSecureBootPolicy %01 | `efi-boot-device` 값 |
| Boot0080 의 **구조**(284B EFI_LOAD_OPTION) | Boot0080 hex 안의 UUID/경로 |
| boot-args amfi 3종 · SystemStartupMute %00 | 스냅샷 이름·컨테이너(uuid, data_ark) |
| Activated · enabled · 패치 스냅샷(Sealed) | Serial/UDID/UCRT |

⚠ **우리 기기의 UUID/hex 를 그대로 다른 기기에 쓰면 안 된다** (그 기기의 Preboot 는 다른 UUID).

## 1. 기기별 값 뽑기 (그 기기의 DFU 램디스크 SSH 에서)

```sh
nvram -x efi-boot-device
```
→ `IOMatch` 의 `UUID` (= Preboot IOMedia UUID) 와 `Path` = `\<경로UUID>\System\Library\CoreServices\boot.efi` 를 읽는다.
(없으면: 부팅 → 복구모드의 Startup Disk 에서 그 볼륨 선택 → 재시동 → 다시 확인. 이 선택이 efi-boot-device 를 만든다)

추가 확인:
- `bless --info /` (macOS 에서) → blessed system file 경로
- `diskutil apfs list` → Preboot 볼륨/스냅샷 이름 (Sealed: Yes)
- 패치: `xxd -p -s 30676 -l 8 /usr/libexec/mobileactivationd` → `20008052c0035fd6` 등 (APPLICABILITY 문서의 자가진단)

## 2. 순서 (DFU 램디스크 SSH, 그 기기에서)

1. 상태: data_ark Activated · mobileactivationd **enabled** · 패치 스냅샷(Sealed) · ucrt
2. GUID-접두 정책 3값 (`nvram -m`, 세미콜론 없이 그대로):
   ```
   nvram -m "5eeb160f-45fb-4ce9-b4e3-610359abf6f8:StartupManagerPolicy=%03"
   nvram -m "5eeb160f-45fb-4ce9-b4e3-610359abf6f8:StartupManagerManagedPolicy=%00"
   nvram -m "94b73556-2197-4702-82a8-3e1337dafbfb:AppleSecureBootPolicy=%01"
   nvram -m BootOrder=8000
   ```
3. **Boot0080 (284B) 재구성** — 그 기기의 Preboot UUID/경로로:
   ```
   python3 make_boot0080.py --preboot-uuid <그 기기 IOMedia UUID> --path-uuid <그 기기 경로 UUID>
   ```
   - 템플릿: `files/boot0080_284B_template_old.hex` (성공기 284B 구조)
   - 이 스크립트가 GUID(LE)·UTF-16 경로 UUID 를 치환하고 `nvram -m Boot0080=%01…` 명령줄 파일(`…new.hex.cmd`)을 만든다
   - 그 명령을 DFU SSH 에서 실행 → `sudo ioreg -l -w0 | grep -o 'Boot0080"[^}]*}'` 로 284B 존재 확인
   - (결과 예: 이번 기기 = `files/boot0080_284B_success_current.hex`)
4. **boot-args (bridgeOS) = amfi 3종** — 성공 상태 값 (macOS `nvram -p` 에는 안 보임).
5. `sync; reboot` → **비프음** → 시동디스크 → macOS → Option 시동 관리자 OK.

## 3. 기기별로 반드시 다시 확인 (공통 아님)

- Preboot UUID 는 **Revive/복원 때마다 바뀐다** (우리: BD729B74… → 13A0423D…).
  `nvram -x efi-boot-device` 로 그 시점 값을 매번 읽어서 Boot0080 을 다시 치환해야 한다.
- 스냅샷 이름: `snapctl list` 로 그 기기 이름 (우리: EB19119B… → com.apple.os.update-… 등)
- 컨테이너 경로: `/private/var/containers/Data/System/<uuid>/…/data_ark.plist`
- ucrt: 기기 serial/UDID 기준 1613B 파일
- **외장 디스크 연결 여부** (우리 성공 때 Elements 1TB 연결되어 있었음 — 조건은 아니라고 보지만 기록)
- macOS 버전: 우리 15.7.4 (24G517), fw 24P6010

## 4. 성공 판정 (공통)
**비프음이 들리면서 부팅 = 활성화 검증 통과·정상 부팅**. 비프음 없이 복구모드/복구 = 실패.
- 부팅 후: `nvram -p` (StartupManagerPolicy %03 등) · `bless --info /` · `diskutil apfs list` (Snapshot Sealed) ·
  Activation Lock Status: Disabled · `csrutil authenticated-root status` enabled.
- 검증 스크립트: `verify_success_conditions.sh` · `verify_success_deep.sh` (읽기 전용)

## 5. 이번에 효과 없던 것 (다른 기기에서도 시도할 가치 없음)
Option 키만 · manufacturing-enter-picker · GUID 없는 정책 이름 · `bootRecoveryForActivation`/`PickerEntryReason`/
`BootPickerChoice`/`internet-recovery-mode`(not found) · `efi-boot-fallback-to-recovery-disabled` ·
`target-mode=1` · AppleSecureBootPolicy 단독 · BootOrder 단독 ·
`AppleSecureBootUefiPolicy`(not found) — 모두 실패했던 부분.
