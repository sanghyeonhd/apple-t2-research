# 한 번에 성공하기 위한 체크리스트 (재시도 유발 요인 전부 제거)

17:43:51 (TDM 후 복원 → Option/시동디스크 부팅) 성공까지 **여러 번 재시도**를 하게 만든 요인들을 전부 정리.
아래를 그대로 지키면 한 번에 성공한다. (요약: 각 문서의 함정 부분을 여기 한 장에 모음)

---
## A. 초기화(Mac 지우기) → TDM 성공

1. **초기화 후 상태** (확인): data_ark Unactivated/BrickState true · activation_records 없음 · mobileactivationd enabled · /cores/a 51136.
2. DFU 0x1227 → gaster → ramdisk SSH (`EXECUTION_SHEET §1`).
3. 1차 blitz: ret1_110 → `/cores/a` + `ldid -S` → ucrt 1613 → kickstart → Activated → disable → reboot → **비프음**.
4. 영구화: `mount -u -w /` → dd 5패치 → **xxd 3값 확인** → `snapctl list` 로 **그 기기의 스냅샷 이름**으로 rename → reboot.
5. enable → reboot → **비프음 → T 키 → TDM**.

### ★ 여기서 재시도하게 만든 함정 (반드시)
- dd 는 **`/cores/binpack/bin/dd`** (usr/bin 아님) | `mount -u -w /` 먼저.
- **스냅샷 이름을 그 기기의 원래 이름으로 rename**을 안 하면 booter 가 안 봄 (booter 는 "최신"이 아니라 원래 name 을 봄).
- **Revive 후엔 스냅샷 이름이 바뀐다** (EFC6… → EB19119B…). `snapctl list` 로 매번 확인.
- Revive 후 **디스크 패치 원복** (0x77d4=ff4301…) · data_ark Unactivated → **blitz 다시**해야 함.
- `/cores/a` 는 부팅마다 초기화 (ramdisk 내장 51136 final_patch 는 verify ret1 없음 → Invalid UDID) → **매번 ret1_110(50728B) 로 교체**.
- `/private/var/tmp` 는 부팅마다 지워짐 → snapctl·ents 다시 업로드(ldid).
- `launchctl enable` 후 kickstart 가 "Could not find service" → bootstrap 또는 reboot.

## B. TDM 성공 → 대상디스크 복원 → Option(⌥)/시동디스크 부팅 성공

성공 상태: data_ark Activated · enabled · 패치 스냅샷(Sealed) · boot-args(amfi 3종) · SystemStartupMute %00.

### 해야 하는 것 (전부 성공값 그대로)
1. GUID-접두 정책 (nvram -m):
   `5eeb160f-45fb-4ce9-b4e3-610359abf6f8:StartupManagerPolicy=%03`
   `5eeb160f-…:StartupManagerManagedPolicy=%00`
   `94b73556-2197-4702-82a8-3e1337dafbfb:AppleSecureBootPolicy=%01`
   + `nvram -m BootOrder=8000`
2. **Boot0080 284B** = `files/boot0080_284B_success_current.hex` (현재 Preboot 503E75A5/13A0423D 로 치환된 것)
   `nvram -m Boot0080=<%01…>`  → ioreg `284` 로 확인.
3. **efi-boot-device** = 성공 덤프 값 **446B — 끝 `%00` 포함** (443B 로 빼면 안 됨!)
4. **efi-boot-device-data** = 성공 덤프 값 **622B** — 값에 `'`·`)` 가 있어서 직접 인용하면
   `sh: syntax error: unexpected ')'` → **hex → xxd -r -p → 파일 → `nvram -m …="$(cat 파일)"`** 로.
5. reboot → **비프음** → Option(⌥) → 시동 관리자 → **Macintosh HD (15.7.4)**.

### ★ 여기서 재시도하게 만든 함정
- `efi-boot-device` 를 **443B**(끝 %00 제거) 로 넣어 실패 → **446B** 로 해야 성공.
- `efi-boot-device-data` 직접 인용 → 셸 syntax error → **hex→xxd→$(cat)**.
- `nvram -m Boot0080` (GUID 없는 이름)은 **Apple GUID 쪽만** 바뀜.
  **표준 EFI Boot0080 (8BE4DF61-93CA-11D2-AA0D-00E098032B8C)** 를 따로 GUID-접두 이름으로 써야 함.
  → 안 하면 300B "Mac OS X" 항목(Installer/Tahoe 경로)이 남아 계속 복구모드.
- 시동 관리자에서 **Macintosh HD(15.7.4) 를 고를 것**. Tahoe 볼륨은 `Macintosh HD2` 로 보임 (처음엔 "macOS Installer" 로 보였다).
- 복원 직후 첫 reboot 는 안 될 수도 → DFU 확인 → reboot 반복 (chime = 활성화 검증 통과 신호).

## C. Tahoe/macOS Installer 시도 후 → 15.7.4 복귀 (자세히: TAHOE_RECOVERY_HOWTO_DETAIL.md)

1. DFU→SSH 에서 **bridgeOS 24P6010 · 0x77d4=20008052c0035fd6 · enabled · data_ark Activated** 인지 확인.
   (24P6010 아니면 이 방법 말고 새 offset 분석.)
2. Boot0080 284 (표준 EFI GUID 포함!) + efi-boot-device 446 + efi-boot-device-data 622 복원.
3. ioreg `Boot0080` DataSize **284 ×3** (284/300/284 = Installer 300B 남아있으면 실패) 확인.
4. reboot → 비프음 → Option → **Macintosh HD(15.7.4)** (Macintosh HD2 / macOS Installer 고르지 말 것).

### ★ Tahoe 시도가 남긴 것 (재시도 원인)
- Boot0080 이 **182B (Tahoe)** 또는 **300B (Installer, 5FD6627C…)** 로 바뀜 → 우리가 284B 로 덮어써야.
- efi-boot-device 가 Tahoe UUID(C321CC62…) 또는 Installer 로 바뀜 → 성공값 503E75A5 로.
- efi-boot-device-data 622 도 같이 바뀜.
- Tahoe 설치는 bridgeOS 를 **안 바꿈** (11.0.1 그대로) → 부팅항목만 되돌리면 됨. (만약 bridgeOS 가 바뀌면 새 offset 분석.)
- data_ark Unactivated 전환 시도는 무의미 (gaster `-8 Mux error` 로 적용 안 됨).

---
## 최종 한 줄
**성공 상태 = Activated · enabled · 284×3 Boot0080 · efi-boot-device 446B(503E75A5/13A0423D) · efi-boot-device-data 622B · 정책 %03/%00/%01 · BootOrder 8000 · boot-args amfi 3종 · SystemStartupMute %00.**
부팅에서 **비프음**이 나면 반드시 **Option → Macintosh HD(15.7.4)**.
