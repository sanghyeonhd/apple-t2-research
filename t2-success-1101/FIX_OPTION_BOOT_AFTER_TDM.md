# "TDM 성공 이후 Option 키로 시동디스크 부팅이 안 되던 문제" — 해결 기록

시점: 2026-12-27 14:21 TDM 성공 → TDM 으로 대상디스크 복원(macOS 15.7.4) → 이후 ~17:49 시동디스크 부팅 성공.
결과: macOS 15.7.4 로그인 OK · **Option(⌥) 시동 관리자 OK** · 재부팅/전원 껐다 켜도 유지.

---

## 1. 증상 (TDM + 복원 이후)
- 부팅 → **복구모드** (지구본 아님), "Mac 활성화" 화면 → `Failed to create activation request`
- Option 키 → **시동 관리자 안 뜸**
- 시동디스크 선택 → reboot → **kernel panic** ("You need to restart your computer…") → 복구모드 fallback
- data_ark 는 Activated · mobileactivationd enabled · 패치 스냅샷 이었다 (상태 자체는 성공 때와 동일)

## 2. 원인으로 확인된 것

### (a) UEFI 부팅 항목이 없었음 — Boot0080 / BootOrder
- erase·Revive 후 UEFI Variables 에서 `Boot0080` · `BootOrder` · `AppleSecureBootUefiPolicy` → **not found**
  (성공한 500GB 기기엔 있었다: Boot0080 284B + 300B "Mac OS X", BootOrder=8000, AppleSecureBootUefiPolicy=02)
- `efi-boot-device` 만 있고 Boot0080/BootOrder 가 없었음

### (b) mobileactivationd 가 SIGKILL (CODESIGNING) 으로 죽음 → "Failed to create activation request"
- `/private/var/mobile/Library/Logs/CrashReporter/mobileactivationd-*.ips` (2026-12-27 06:09 UTC ~)
  ```
  "exception": EXC_BAD_ACCESS, "signal":"SIGKILL - CODESIGNING",
  "subtype":"UNKNOWN_0x32 at 0x104070300",
  "termination": {"namespace":"CODESIGNING","indicator":"Invalid Page"}
  ```
- **성공했던 05:xx UTC (14:21 KST) 구간에는 이 크래시 로그가 없음** → "대상디스크 복원" 이후에 생김
- fault 페이지 0x104070300 = `__TEXT` 의 `__OBJC_$_CATEGORY_INSTANCE_METHODS_NSDictionary_$_MobileActivation`
  (우리 dd 패치 5개 지점 0x77d4·0x4e80·0x42e08·0x43650·0x43934 는 아님)
- → 패치로 LC_CODE_SIGNATURE 페이지 해시가 깨져 AMFI 가 Invalid Page 로 SIGKILL

## 3. 최종적으로 성공한 설정 (macOS 에서 dump 확인, 17:50 KST)

**UEFI 부팅 항목 / bootstrap**
- `Boot0080`(284B) — 성공기(500GB)의 284B hex 에서 **현재 Preboot 값으로 치환**:
   - IOMedia GUID `078FD16F-3160-4F66-8C78-18DE3009F83E` → **`503E75A5-27AF-4B00-A774-655278EBD743`**
   - 경로 UUID `BD729B74-63C1-4627-A9D6-B46FBF522942` → **`13A0423D-5B2C-459D-9D97-8523E8987593`**
   - 경로: `\13A0423D-…\System\Library\CoreServices\boot.efi`
  → `nvram -m Boot0080=%01%00%00%00%14%01%00%00%02%01…` (284B) · 수정 후 ioreg EFI Variables 에 284B·300B 둘 다 존재 확인
- `BootOrder` = **8000**  (`nvram -m BootOrder=8000`)
- `efi-boot-device` (Startup Disk 선택 결과): IOMatch IOMedia `503E75A5-…`, disk3s3,
  Path `\13A0423D-…\System\Library\CoreServices\boot.efi`
- `bless --info /` → Blessed System File `/System/Volumes/Preboot/13A0423D-…/System/Library/CoreServices/boot.efi` ✓

**정책 (bridgeOS 에서 `nvram -m` 으로 GUID-접두 이름으로 설정)**
- `5eeb160f-45fb-4ce9-b4e3-610359abf6f8:StartupManagerPolicy` = `%03`
- `5eeb160f-…:StartupManagerManagedPolicy` = `%00`
- `94b73556-2197-4702-82a8-3e1337dafbfb:AppleSecureBootPolicy` = `%01`
  (macOS `nvram -p` 에서는 `StartupManagerPolicy %03` 처럼 접두 없이 보임)

**boot-args**
- **amfi 3종** (`amfi_get_out_of_my_way=1 amfi_allow_any_signature=1 cs_enforcement_disable=1`) — bridgeOS nvram 에 있음 (macOS `nvram -p` 엔 안 보임)

**그 밖에 그대로 였던 것**
- data_ark **Activated** · mobileactivationd **enabled** · 패치 스냅샷(영구화) · ucrt 1613
- `SystemStartupMute %00`

## 4. 성공까지의 실제 순서 (마지막 구간)
1. (Revive 후) 1차 blitz → dd 5패치 → 스냅샷 생성·원래이름 rename → enable → Activated
2. GUID-접두 정책 3개 `nvram -m` 으로 설정 (StartupManagerPolicy %03 등)
3. `BootOrder=8000`
4. **Boot0080 (284B) 을 현재 UUID 로 치환해 `nvram -m` 으로 기록** → ioreg 에서 284B·300B 둘 다 확인
5. `boot-args` 에 amfi 3종 설정
6. 그 뒤 한 번 더 reboot (그 부팅에서 crash log 08:41) →  DFU → gaster → SSH (검사·덤프만, 변경 없음) → 전원 OFF → ON
   → **비프음** → **시동디스크 부팅 성공**
7. 검증: macOS 로그인 OK · Option 키 시동 관리자 OK · 재부팅·전원 껐다 켜도 유지

## 5. 솔직한 메모 (인과 분리 한계)
성공은 위 설정들이 **모두 들어간 상태**에서 나왔고, 어느 한 항목만 단독으로 원인인지는
A/B 로 분리하지 못했다. 다만 성공 시점의 상태값 전부는 위 §3 에 덤프로 남겼다.
- 14:21(성공) ↔ 15:09 이후(실패) 사이엔 "대상디스크 복원" + reboot 이 있었고,
  그 뒤 Boot0080/BootOrder 부재와 CODESIGNING 크래시가 관찰됐다.
- "Boot0080 추가" 만으로도 "복구모드→시동디스크" 실패가 이어졌고, amfi boot-args 추가 후에도
  한 번은 crash → 그 다음 부팅에 성공 (정확히 어떤 조건이 마지막 문을 열었는지는 미확정).

---

## 6. 성공 덤프 확인 (success_dump.txt, 17:5x KST)

- macOS `nvram -p` 에 `boot-args` 항목이 없음 — **하지만 bridgeOS `nvram -p` 에 amfi 3종이 있었음** (store 차이). → 성공 상태에 포함
- 있는 값: StartupManagerPolicy %03 · StartupManagerManagedPolicy %00 · AppleSecureBootPolicy %01 ·
  BootOrder 8000 · Boot0080(284B, 현재 Preboot 경로) · efi-boot-device(503E75A5/13A0423D) · SystemStartupMute %00
- `bless --info /` → `/System/Volumes/Preboot/13A0423D-…/System/Library/CoreServices/boot.efi`
- APFS 볼륨: Macintosh HD (disk1s1) · APFS Snapshot `com.apple.os.update-…` (disk1s1s1) **Sealed: Yes**
  · Snapshot `38227E18-213A-4617-AF94-B87C629426B0`
- macOS 15.7.4 (24G517) · T2 firmware 24P6010 · Boot UUID 4FC0240F-…
- 디스크: internal disk0 = EFI + APFS Container disk1 + `Install macOS Sequoia` 33.1GB.
  **external disk2 = Elements 1TB (Catalina/Sequoia 설치미디어 + APFS 76GB) 연결 상태였다** (성공 당시 조건).

---

## 7. 성공 후 검증 (verify_success_conditions.sh, 18:00 KST)

- macOS `nvram -p`: boot-args 없음. **bridgeOS `nvram -p` 에는 amfi 3종** (상태 포함).
  StartupManagerPolicy %03 · StartupManagerManagedPolicy %00 · AppleSecureBootPolicy %01 ·
  BootOrder 8000 · Boot0080(284B) · efi-boot-device · SystemStartupMute %00 — 그대로.
- Boot0080 284B 디코드: 경로 `\13A0423D-…\System\Library\CoreServices\boot.efi` ✓ (503E75A5 는 이 데이터에
  이진 GUID 로만 있고 UTF-16 문자열에는 없음 → 문자열 검색은 False 가 정상)
- bless: `/System/Volumes/Preboot/13A0423D-…/System/Library/CoreServices/boot.efi` ✓
- APFS 스냅샷 `38227E18-213A-4617-AF94-B87C629426B0` (disk1s1s1, mount /) — **Snapshot Sealed: Yes** ✓
- SIP enabled · AppleMobileFileIntegrity (1.0.5) 로드됨 · spctl assessments enabled
- macOS mobileactivationd: state = running (/usr/libexec/mobileactivationd, 1789456 B, macOS 쪽 바이너리)
- 로그: activation 관련 정상 동작 · (참고) DCRT OOB "Server error: 400" 로그 있음 — 부팅과 무관한 post-boot 활동
- 외장 disk2 Elements 1TB 그대로 연결

---

## 8. 성공 부팅 시각 · 추가 검증 (deep verify, 18:04)

- kern.boottime: **Sun Dec 27 17:43:51 2026** (uptime 21m at 18:04) — 17:41 부팅(crash) 직후 성공
- last reboot: 17:43
- system_profiler: MacBookPro16,1 · Serial C02CF0NRMD6W · Provisioning UDID 449273BA-…
  **Activation Lock Status: Disabled**
- csrutil: SIP enabled · **Authenticated Root status: enabled** (sealed root)
- unified log 에서 17:43:55~ (부팅 직후) launchd / UserEventAgent 의
  com.apple.mobileactivationd.{UCRT,SDCRT,DCRT}.OOB XPC activity 등록은 보이지만,
  **bridgeOS 쪽 "Successfully validated production UCRT" 로그는 macOS unified log 에 없음**
  (그 로그는 bridgeOS 의 /private/var/mobile/Library/Logs/mobileactivationd/ 에만 있다)
- `diskutil apfs listSnapshots disk1s1` → "A disk with a mount point is required (-69854)" (리스트는 이미
  앞 verify 의 diskutil apfs list 에서 확인: Snapshot 38227E18-…, Snapshot Sealed Yes)


---

## ⭐ 공통 핵심 조건 — **비프음** (사용자 확인: "비프음이 들리면서 부팅이 됐다 = 활성화가 제대로 이루어지고 부팅된 것")

- **성공한 모든 부팅에서 공통적으로 비프음이 났다** (12/24 11:48 Option성공 · 12/27 05:33 1차 · 14:21 TDM성공 · 17:43:51 시동디스크성공).
- 비프음은 **그 부팅에서 mobileactivationd 가 `Successfully validated production UCRT.` → `Activation State: Activated` 로 전환됐을 때만** 났다.
  (이미 Activated 인 상태로 그냥 재부팅하면 비프음은 안 난다 — 13:37 관찰)
- 즉 **"활성화가 제대로 이루어지고 부팅된 것" = 비프음 → 부팅** 이 모든 성공의 공통 필수 조건.
  비프음이 없으면(복구모드/복구 등) 성공이 아니다.
