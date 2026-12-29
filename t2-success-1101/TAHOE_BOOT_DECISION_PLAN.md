# Macintosh HD2( Tahoe ) 부팅 시도 전 대비 — 두 갈래의 결과별 조치

시도: 재시동 → **Option(⌥)** → 시동 관리자 → **Macintosh HD2**(Tahoe) 선택.
현재 Sequoia 부팅 설정은 성공값으로 되어 있음 (Boot0080 284×3 · efi-boot-device 446B 503E75A5/13A0423D · efi-boot-device-data 622B · 정책 03/00/01 · BootOrder 8000 · boot-args amfi 3종).
※ Option 선택은 boot entry 를 Tahoe 쪽으로 바꿔 놓을 수 있음 → 결과에 따라 아래 중 하나.

---
## 준비 (시도 전, 지금)
1. Sequoia 성공값 백업은 이미 있음: `dumps/success_dump_1750.txt` · `files/boot0080_284B_success_current.hex` · `dumps/success_verify_*.txt`
2. Tahoe 값 (2026-12-28 검사, `dumps/tahoe_hd2_boot_info_20261228.txt`):
   - Preboot 볼륨 UUID (IOMatch) = **C321CC62-5C67-492C-9B6F-ABA99E94AC98**
   - Path UUID (볼륨그룹/폴더) = **977FBBBF-1DCF-4F84-AA7E-9C29E8E0054B**
   - Path = `\977FBBBF-…\System\Library\CoreServices\boot.efi`
   - 시스템 볼륨 2283E372-2EC7-4225-9991-B77A118904D6 · 스냅샷 3DC2E396-96CB-476C-A603-7D63CE6AA485
   - macOS 26.7.5 (25G450) · FileVault 꺼짐 · 기본 시스템 볼륨 Sealed Broken
3. bridgeOS 확인: 24P6010 (24/11.0.1) — 바뀌면 이 계획 적용 불가.
4. 15.7.4 볼륨은 절대 Erase 하지 말 것.

---
## 갈래 A. HD2(Tahoe) 부팅 **성공** 했을 때

1. (※ 12/29 Astra 재검사: HD2 Data 에 설정 완료 표식+사용자 홈 1개 → 초기 설정 화면이 아닐 수 있음.) 로그인·데스크톱 도달이 성공 기준 → 진행.
2. **Tahoe 를 기본 시동으로 (재부팅 유지)** — Sequoia 기준으로 되어 있는 boot entry 를 Tahoe 로 바꿔야 함:
   - Tahoe 안에서: **시스템 설정 → 일반 → 시동 디스크 → Macintosh HD2 → 재시동** (또는 `sudo bless --setBoot --volume "/"`)
   - 그게 안 되면 DFU SSH 로 Tahoe 용 boot entry 를 구성:
     - efi-boot-device: 성공 XML 템플릿에서 UUID 치환 — 503E75A5→C321CC62, 13A0423D→977FBBBF (BLLastBSDName 은 그대로/무시; IOMatch 가 UUID 매치)
     - efi-boot-device-data: 622B 템플릿에서 같은 UUID 치환
     - 표준 EFI Boot0080: 284B 템플릿에서 같은 치환
3. 그리고 Sequoia 로 돌아가야 할 일(자료 백업 등)이 있으면 **Option → Macintosh HD (15.7.4)** 로 선택.
4. 성공 후: `system_profiler SPiBridgeDataType | grep -i firmware` → 24P6010 인지 확인. data_ark/enabled/패치 확인.
5. ⚠ Tahoe 로 부팅 후 Tahoe 업데이트(Hahoe/26.x) 하지 말 것 — bridgeOS 가 바뀌면 패치 무효.

---
## 갈래 B. HD2(Tahoe) 부팅 **실패** (복구모드 / 패닉) — 15.7.4 로 되돌리기

1. 재시동 → **Option(⌥)** → 시동 관리자에서 **Macintosh HD (15.7.4)** 선택 → 부팅 시도.
   - 되면 성공 (boot entry 는 그 선택으로 다시 15.7.4 로).
2. 안 되면 → **DFU 0x1227 → gaster → SSH** (`EXECUTION_SHEET §1` / `tmp_archive/t2ssh.exp`)
3. 상태: `cat /System/Library/CoreServices/SystemVersion.plist` → 11.0.1/24P6010 · `xxd -p -s 30676 -l 8 /usr/libexec/mobileactivationd` → 20008052c0035fd6 · enabled.
4. **성공값 3개 복원** (자세한 명령: TAHOE_RECOVERY_HOWTO_DETAIL.md):
   a. `nvram -m "8BE4DF61-93CA-11D2-AA0D-00E098032B8C:Boot0080=<files/boot0080_284B_success_current.hex>"` + `nvram -m Boot0080=…` (284B)
   b. efi-boot-device = `dumps/success_dump_1750.txt` 의 **446B(%00 포함)** — hex→xxd→파일→`nvram -m efi-boot-device="$(cat …)"`
   c. efi-boot-device-data = **622B** — 같은 방식 (값에 '·) 있어 직접 인용 금지)
   d. 정책 03/00/01 · BootOrder 8000 (그대로일 것) · boot-args amfi 3종 그대로
5. ioreg `Boot0080` **284×3** 확인 → `sync; reboot` → 비프음 → Option → **Macintosh HD (15.7.4)**.
6. 만약 boot entry 가 다시 Tahoe 로 바뀌어 있는 채라면 → 위 4·5 반복.

---
## 공통 주의
- 시동 관리자에서 `Macintosh HD2`(Tahoe) / `macOS Installer` 를 고를 때는 목록 이름을 꼭 확인 (이름이 바뀜: macOS Installer ↔ Macintosh HD2).
- `Macintosh HD` = 15.7.4 (Sequoia) — 이걸 고르면 항상 안전.
- 부팅 실패해도 위 DFU 복원으로 15.7.4 성공 상태는 돌아온다 (지금까지 여러 번 복원 성공).

---
## 미리 만들어 둔 Tahoe 용 후보 값 (검증 전 · UUID 치환만 한 것)
성공 템플릿의 UUID 를 Tahoe 값으로 바꾼 후보 (아직 적용·시험 안 함):
- `files/efi_boot_device_tahoe_candidate.txt` — efi-boot-device (446B, 503E75A5→C321CC62, 13A0423D→977FBBBF 치환, `%00` 포함)
- `files/efi_boot_device_data_tahoe_candidate.bin`(.txt) — efi-boot-device-data 276B (같은 치환)
- `files/boot0080_284B_tahoe_candidate.hex` — Boot0080 284B (같은 치환)
⚠ 이 후보는 **치환만 한 것** — Boot0080 안의 다른 GUID 2개(15.7.4 값 그대로)가 Tahoe 에서도 맞는지 미확인.
→ 갈래 A(HD2 성공) 후 "Tahoe 로 기본 시동"을 만들 때만 사용하거나, 시험 없이 쓰지 말 것.

---

# ★ 2026-12-28 17:51 상태 기준 — 복원 Tahoe 이미지 (macOS 26.5.2 · 볼륨명 "Macintosh") 시도 전 대비

현재: Sequoia 15.7.4 로 부팅 중 · Tahoe 26.5.2 (25F84) 이미지를 512GB(disk1s8 · **Macintosh**)에 복원 완료.
Tahoe 값: Preboot **BAD3D8D2-1202-47F0-B7A2-C934046E65F3** · 그룹폴더/Path **AB6C43DB-FAC6-464A-B7F0-74143336A0C6**
  · System B372F755-… · 스냅샷 FEBF0BC2-22E0-413F-A408-52171D4E8E94.
**시동 관리자: Tahoe=`Macintosh` / Sequoia=`Macintosh HD`** (이름 혼동 주의!)
준비된 Tahoe 후보값: `files/efi_boot_device_tahoe_candidate.txt` · `…data…bin/.txt` · `boot0080_284B_tahoe_candidate.hex`
  (BAD3D8D2 / AB6C43DB 로 치환; 검증 전)

시도: 재시동 → Option(⌥) → 시동 관리자 → **Macintosh** (Tahoe) 선택.

## 갈래 1 — 실패 (복구모드/패닉) → Sequoia 로 복귀
1. 재시동 → Option → **Macintosh HD (15.7.4)** 선택 → 부팅 시도.
2. 안 되면 **DFU→gaster→SSH** (EXECUTION_SHEET §1 / tmp_archive/t2ssh.exp)
3. 상태 확인: `cat /System/Library/CoreServices/SystemVersion.plist` → 11.0.1/24P6010 ·
   `xxd -p -s 30676 -l 8 /usr/libexec/mobileactivationd` → 20008052c0035fd6 · enabled.
   **Tahoe 시도로 바뀐 값**: ioreg Boot0080 size(284/300/…) · efi-boot-device UUID (BAD3D8D2?) · efi-boot-device-data.
4. **Sequoia 성공값 3개 복원** (TAHOE_RECOVERY_HOWTO_DETAIL.md):
   - Boot0080: plain `nvram -m Boot0080=<284 hex>` + **표준EFI** `nvram -m "8BE4DF61-…:Boot0080=<284 hex>"`
     (files/boot0080_284B_success_current.hex) → ioreg **284×3**
   - efi-boot-device: 성공덤프 **446B** (끝 %00) — hex→xxd→파일→`nvram -m …="$(cat …)"`
   - efi-boot-device-data: 성공덤프 **622B** — 같은 방식 (값에 '·) 있어 직접 인용 금지)
   - 정책 03/00/01 · BootOrder 8000 · boot-args amfi 3종 그대로
5. `sync; reboot` → (안 되면) 전원 껐다 켜기 → 비프음 → Option → **Macintosh HD**.

## 갈래 2 — Tahoe 부팅에 성공했는데 "재부팅 때" 실패 (다시 Tahoe 로 못 감)

부팅 성공 시: 초기 설정 → 데스크톱 가능. 이때 **아직 기본 시동디스크는 Sequoia 값** 그대로일 것.
→ Tahoe 를 기본으로 하려면:
   - Tahoe 안: **시스템 설정 → 일반 → 시동 디스크 → Macintosh → 재시동** (또는 `sudo bless --setBoot --volume "/"`)
   - 그게 안 되면 DFU SSH 로 **Tahoe 후보값 3개** 적용 (§ 위 후보파일): efi-boot-device 446B→Tahoe,
     efi-boot-device-data, Boot0080 284(표준 EFI GUID 포함) → reboot.

재부팅 뒤 Tahoe 가 안 되면(= "성공 후 재부팅 실패"):
  a) 당황하지 말고 **Option → 시동 관리자 → Macintosh** 다시 선택 (일시적일 수 있음).
  b) 안 되면 복구모드 → **DFU→SSH** → 먼저 상태: 24P6010 유지? 0x77d4=20008052c0035fd6? data_ark Activated? enabled?
  c) 상태가 성공 그대로면 → Tahoe 후보값 3개를 다시 덮어쓰기 (efi-boot-device=BAD3D8D2/AB6C43DB, Boot0080 GUID 포함, efi-boot-device-data)
  d) 상태가 Unactivated 면 → 1차 blitz (ret1+ucrt→kickstart→Activated) → disable/재적용 후 reboot → 비프음
  e) 그래도 안 되면 → Sequoia 복귀(갈래 1-4) 후 다시 시도.
  ※ 재부팅 실패 원인이 T2 활성화 검증이면 (c)로 안 될 수 있음 — 그때는 로그/문구 확보.

## 참고 (변화가 생겼다면)
- `efi-boot-device-data` 를 잊지 말 것 (이전 HD2 시도 때 627B 로 바뀌어 있어서 복원이 필요했던 적 있음)
- 3개 값 다 맞는데 복구모드 → **전원 껐다 켜기** → 비프음 → 부팅 (지난 경험)
- 모든 실패 경로는 결국 성공값 3개 복원 → Option → Macintosh HD.
