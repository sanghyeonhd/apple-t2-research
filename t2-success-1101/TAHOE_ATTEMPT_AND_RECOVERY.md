# Tahoe(26) 새 볼륨 설치 시도 → 복구기 → 15.7.4 시동디스크 부팅 회복 (2026-12-27 밤)

## 무슨 일이 있었나
- 15.7.4 부팅 성공 상태에서 **새 볼륨(512GB 파티션)에 macOS 26 Tahoe 설치** 시도.
- 설치 후 부팅 → **복구모드** (비프음 없음).
- DFU→SSH 확인: bridgeOS **11.0.1 (24P6010) 그대로**, 패치 5개 유지(`20008052c0035fd6`/`60020000`) ·
  data_ark **Activated** · mobileactivationd **enabled** · 스냅샷(EB19119B…, old-EB19) 그대로.
  ⇒ **bridgeOS 는 안 바뀌었고 패치도 살아 있었음** — 이번엔 이전처럼 "bridgeOS 업그레이드" 는 없었음.
- 그러나 Tahoe 설치가 **부팅 항목을 Tahoe 로 바꿔놓음**:
  - `Boot0080` : 284B(15.7.4) → **182B (Tahoe 볼륨)** 으로 변경
  - `efi-boot-device`: 성공 값(503E75A5/13A0423D) → **Tahoe UUID C321CC62-… / disk2s4** 로 변경
  - (efi-boot-device-data 도 따로 변경)
  - 메모: mobileactivationd CODESIGNING 크래시 로그가 다시 생김 (10:53~10:54 UTC) · boot-args(amfi 3종) present
  - `BootOrder 8000`, StartupManagerPolicy %03, AppleSecureBootPolicy %01 은 그대로

## 복구 조치 (성공 값으로 되돌림)
1. **Boot0080 284B** 를 `files/boot0080_284B_success_current.hex` 으로 `nvram -m Boot0080=%01…` (W=0)
   → ioreg 에서 GUID 3종 전부 DataSize 284 확인 (성공 때와 같음)
2. **efi-boot-device**: 성공 덤프(`dumps/success_dump_1750.txt`) 값 그대로 기록.
   - 처음 443B 로 넣음(끝 `%00` 를 뺐음) → 실패
   - **446B (끝 %00 포함)로 다시 기록** → 성공
3. **efi-boot-device-data**: 성공 덤프 값 622B.
   - 바로 `nvram -m ...=<값>` 은 **셸 인용 깨짐** (`sh: syntax error: unexpected ')'` — 값에 `'`·`)` 가 들어있음)
   - → **hex → xxd -r -p → /tmp 파일 → `nvram -m efi-boot-device-data="$(cat 파일)"`** 로 성공 (D2=0, 622바이트)
4. reboot → (며칠? 몇 번의 reboot/DFU 램디스크 부팅 후) 그 부팅에서 **비프음** →
   바로 **Option(⌥)** → 시동디스크 **Macintosh HD (15.7.4)** 부팅 성공.
   (사용자: "그대로 한 상태로 비프음이 들려서 바로 Option 눌렀습니다")

## 교훈 / 주의
- Tahoe 설치가 bridgeOS 를 안 바꿨으면 **부팅 항목만 되돌리면(성공 덤프) 15.7.4 로 돌아온다**.
  - Boot0080(284B) + efi-boot-device(446B, %00 포함) + efi-boot-device-data(622B) — **셋 다** 성공 덤프값으로
  - 셸 인용이 깨지는 값(efi-boot-device-data)은 **hex → xxd → 파일 → "$(cat)"** 로 우회
  - 성공 값은 `dumps/` · `files/boot0080_284B_success_current.hex` 에 있음
- 부팅 항목이 Tahoe 로 바뀌면 **복구모드 → 시동 디스크(Startup Disk) 목록에서 Macintosh HD(15.7.4) 선택**으로도 돌아올 수 있음 (사용자 확인)
- Tahoe 볼륨은 아직 남아 있음 — 지금 15.7.4 로 성공 부팅된 상태. 지우려면 Disk Utility 에서 Tahoe 볼륨만 삭제 (15.7.4 볼륨·부팅항목 건드리지 말 것)

## 다시 실패하면
1) 먼저 DFU→SSH 로 bridgeOS 버전 확인 (24P6010 인가: 11.0.1 유지)
2) `xxd -p -s 30676 -l 8 /usr/libexec/mobileactivationd` → `20008052c0035fd6` 인지
3) 위 §복구 조치 1–3 재실행 → reboot → 비프음 → Option → 15.7.4

성공 조건 전반: `OPTION_BOOT_SUCCESS_RECIPE.md` · `CAUTIONS_AFTER_SUCCESS.md`

---

## 2차 복구 — macOS Installer 시도 후 (최종 성공, 20:5x KST)

1차 복구(위) 후 15.7.4 부팅 성공 → 다시 **macOS Installer** 로 들어가 봄 → 로딩 후 자동 재부팅(커널 패닉).
그 후 여러 번 복원해도 곧바로 복구모드로 갔다.

### 결정적 원인: **표준 EFI Boot0080 (GUID 8BE4DF61-93CA-11D2-AA0D-00E098032B8C)**
- Installer 가 쓴 300B "Mac OS X" Boot0080 의 경로가
  `\5FD6627C-7329-441E-AD22-AAEE524E3AA2\System\Library\CoreServices\boot.efi` (**Installer 볼륨**, 15.7.4 의 13A0423D 도 Tahoe 의 C321CC62 도 아님)
- `BootOrder=8000` 이 바로 이 **표준 EFI Boot0080** 을 참조 → 계속 Installer/복구로 감 (비프음 없음)
- `nvram -m Boot0080=…` (GUID 없는 이름) 은 **다른 GUID 쪽만** 바꿔서 이 300B 는 그대로 남아 있었음

### 조치 (실제 성공 순서)
1. 표준 EFI Boot0080 을 GUID-접두 이름으로 덮어쓰기:
   `nvram -m "8BE4DF61-93CA-11D2-AA0D-00E098032B8C:Boot0080=<284B 성공 hex>"` (=치환 `files/boot0080_284B_success_current.hex`)
   → ioreg Boot0080 `284 / 284 / 284` 확인 (300B Installer 항목 사라짐)
2. (중간에 Installer 300B 를 다시 넣어 시험했다가) 다시 284 로 복원 → reboot
3. → **비프음** → **Option(⌥)** → 시동 관리자 → **Macintosh HD (15.7.4)** 선택 → **부팅 성공**
   ⚠ 사용자 정정(최종): 처음 시동 관리자에는 **macOS Installer** 로 보였고 그걸 잘못 선택 → 다시 복구모드.
   그 뒤 정상 시동된 시점에는 그 볼륨(같은 Tahoe 쪽)이 **`Macintosh HD2`** 로 이름이 바뀌어 보였음.
   (최종 성공은 `Macintosh HD` (15.7.4) 선택)

### 교훈
- `Boot0080` 은 GUID 가 여러 개다: `A5CE328C-…` · `8BE4DF61-93CA-11D2-AA0D-00E098032B8C` (표준 EFI, BootOrder 8000 이 참조) · `7C436110-…`.
  **표준 EFI 쪽을 GUID-접두 이름으로 따로 확인/복원**해야 한다.
- Installer 시도 후엔 반드시 ioreg 로 `Boot0080` 각 GUID 의 DataSize/path 를 본다 (300B Installer 경로면 실패).
- chime → Option 시동 관리자에서는 **Macintosh HD (15.7.4)** 를 선택 — Tahoe 볼륨은 **Macintosh HD2** 로 보임 (고르지 말 것).
- data_ark Unactivated 전환 유도는 이번엔 미적용 (gaster `-8 Mux error`, device not DFU) — 상태는 복원 후 그대로였음.

---

## Tahoe 볼륨 식별자 (2026-12-28 05:07 KST, Codex 검사 기록: dumps/tahoe_hd2_boot_info_20261228.txt)

- macOS Tahoe **26.7.5 (25G450)** · boot.efi PE32+ x86-64 · 723,512 B · SHA-256 7238ca9b…
- **Preboot 볼륨 UUID = C321CC62-5C67-492C-9B6F-ABA99E94AC98**  (← efi-boot-device IOMatch UUID, Tahoe 설치 직후 관찰한 값과 일치)
- **볼륨그룹 / 폴더 UUID = 977FBBBF-1DCF-4F84-AA7E-9C29E8E0054B**  (← Path 앞 UUID — Tahoe 의 Preboot 경로)
  → Path: `\977FBBBF-1DCF-4F84-AA7E-9C29E8E0054B\System\Library\CoreServices\boot.efi`
- 시스템 볼륨 UUID 2283E372-2EC7-4225-9991-B77A118904D6 · 데이터 볼륨 977FBBBF-… · 스냅샷 3DC2E396-96CB-476C-A603-7D63CE6AA485
- 스냅샷 이름 com.apple.os.update-CFC5626A... · XID 1667 · APFS container B85B549F-CCE6-4266-9D84-3B1D2FCAB5CF · disk0s3 (512GB)
- bless: blessed system file `/Volumes/Preboot/977FBBBF-…/System/Library/CoreServices/boot.efi` (blessed volume Macintosh HD2)
- .disk_label 류 이름을 Macintosh HD2 로 변경(옵션 메뉴 표시) 후 검증.
- FileVault 꺼짐 · 설치 로그 Install Succeeded · (당시 기록) 사용자 홈 0개·초기 설정 전으로 추정 · **기본 시스템 볼륨 Sealed Broken** (시동 스냅샷 sealed 확인)
  ※ 12/29 Astra 재검사에서 **HD2 Data 에 초기 설정 완료 표식·사용자 홈 1개** 확인 → 위 "홈 0개" 는 정정됨
- 과거 Fusion 물리디스크 시험: `Cannot retrieve key from boot args for root: 2` / `cannot mount root, errno = 19` (실기 해당 여부 미확인)
- 본체 변수 6개는 변경 전후 동일. bless --getBoot 경고 "Boot option does not match XML representation" 있음.

---

## HD2( Tahoe ) Option 부팅 시도 실패 → Sequoia 복귀 (2026-12-28 05:4x~06:0x)

- Option → Macintosh HD2 → (비프음 없이) 복구모드 → "이미지 자체가 잘못된 것 같다".
- DFU SSH 확인: **Boot0080 이 284/300/284 (300B=Tahoe 쪽)** → GUID-접두 `8BE4DF61…:Boot0080` 284 로 덮어씀 → 284×3
- 추가로 **efi-boot-device-data 가 627자(Tahoe)로 바뀌어 있었음** (성공 622) → 성공 덤프 622 값으로 복원
  (efi-boot-device 는 503E75A5 그대로, Boot0080 284×3, 정책/ BootOrder 그대로)
- 그런데도 reboot → 복구모드 (값은 다 맞는데 안 됨 → **bless/스냅샷 포인터** 의심)
- **사용자 정정**: 시동 디스크 선택을 한 게 아니라 **그냥 (전원) 다시 켰더니 비프음이 나면서 정상 부팅 성공**.
  (한 번 실패 후, 다시 전원 ON → 비프음 → 15.7.4 부팅)

교훈: Tahoe 시도 후엔 Boot0080·efi-boot-device·efi-boot-device-data 3개를 매번 대조해야 하고,
값이 다 맞는데도 복구모드면 **전원을 껐다 다시 켜 보기**(비프음 → 15.7.4 부팅) — 이번 성공도 그렇게 됐다(사용자).

---

## 2026-12-28 07:01 — 재파티션 후 재설치 (진행 중 기록)
- 새 512GB container C8E6BFDD-… · disk0s3 B25D52AD-… · APFS 볼륨그룹 4FC81698-C7BC-404A-8833-22D265AED7BE
- **Preboot 볼륨 UUID = BAD3D8D2-1202-47F0-B7A2-C934046E65F3** · System 056F81AF-… · Data=group 4FC81698-… · Recovery 43567819-… · Update 432B8E82-… · VM 590896C7-…
- Preboot 폴더 = 4FC81698-… · 설치 진행 PREPARING_UPDATE 29.7% (07:01) · System 사용량 9.7GB · 스냅샷 0개 · boot.efi 미확인(설치중)
- 설치 이미지 BridgeProductBuildVersion = **24P6010** (현재와 같은 빌드 — bridgeOS 변경 없을 것) · OSISPrepareBridgeOSUpdateOperation 성공 로그 있음
- Sequoia 쪽(13A0423D / 38227E18) 값은 작업 전과 동일 · T2 24P6010 유지
- tbl: files/efi_boot_device_tahoe_candidate.* · boot0080_284B_tahoe_candidate.hex → **새 UUID 로 재생성됨**

---

## 2026-12-28 17:51 — 다른 곳에서 만든 Tahoe 설치 이미지를 512GB 에 복원 → 시도 직전

- 대상: macOS **26.5.2 (25F84)** · 볼륨 이름 **Macintosh** (disk1s8, B372F755-D466-497E-9A6C-8F57BF7965B0) · 512GB
- Preboot BAD3D8D2-1202-47F0-B7A2-C934046E65F3 · **그룹폴더 AB6C43DB-FAC6-464A-B7F0-74143336A0C6** · Data(그룹)=AB6C43DB-…
- 시동 스냅샷 **FEBF0BC2-22E0-413F-A408-52171D4E8E94** (XID 378, RootTo true)
  · 이름 com.apple.os.update-5B92CE4BA1034457A0921532291F4A4AD939CBE48D3A1381163A9AD3687D5694
  · 스냅샷 sealed (기반 System Sealed Broken — 이전과 같음)
- boot.efi (Preboot 경로) SHA-256 064211a6…64ec9c · PlatformSupport.plist 에 MacBookPro16,1 포함 · bless 그룹 경로/스냅샷 일치
- 출처 흔적: **AppleQEMUGuestAgent** 있고 가상 이더넷 기록 — 다른(VM/QEMU) 설치본에서 온 이미지.
- 15.7.4 (Sequoia) 값 그대로 (13A0423D/38227E18) · 24P6010.
- 후보값 재생성: `files/efi_boot_device_tahoe_candidate.*` (Preboot BAD3D8D2, path AB6C43DB), `boot0080_284B_tahoe_candidate.hex`.
⚠ 시동 관리자에서 Tahoe 볼륨 이름은 **Macintosh** — Sequoia 는 **Macintosh HD** (비슷, 주의).

---

## 2026-12-28 18:1x — "Macintosh"(Tahoe 26.5.2 복원본) Option 부팅 시도 → 꺼짐 → Sequoia 복귀

- Option → Macintosh (Tahoe) → "그냥 맥북프로가 꺼짐" (부팅 초반 실패)
- 이후 DFU 확인: Boot0080 284×3 · efi-boot-device 503E75A5 (Sequoia) 그대로; **efi-boot-device-data 만 625자로 바뀜**
  → 성공 덤프의 622자로 복원 (D2=0) → reboot → 또 복구모드
- 이후 **전원을 눌러 (DFU 들어가려고) → 비프음 → 시동디스크 부팅 성공 (Sequoia 15.7.4)** (사용자)
- ⇒ 또 확인: Tahoe 시도 뒤엔 efi-boot-device-data 가 바뀌고(625), 622 복원 후에도 바로는 복구모드 → **전원 껐다 켜기** 로 성공.

---

## 2026-12-29 09:32 KST — Astra 읽기전용 조사 (16인치 Sequoia 에서) 결과

- T2 보고서 요약 33건 대조: mobileactivationd 정지 **19건 전부 `SIGKILL - CODESIGNING` / `CODESIGNING 2 / Invalid Page`**
  (18:14~18:19 · 01:17~02:14 · 02:44~03:36 KST 구간) — 한 프로세스가 거듭 죽은 횟수.
- `Boot failure count = 1` 14건 (`Boot stage` 0x30 12건 · 0xfe 2건) — 내부 의미 근거 없음(원인 특정 불가).
- **12/22 UCRT 재발급 403 기록은 MacBookPro15,1(15인치) 것 — 이 16인치 아님.** 이 기기에서 UCRT HTTP 403 근거 없음.
- 이 기기에서 Sequoia 실행 중 UCRT 문자열 행 41·43개 — 행 수는 요청 횟수 아님.
- 09:12:41 Sequoia 재실행. DumpPanic: bridgeOS 패닉 파일 0 → 커널 패닉 문구는 확보 안 됨.
- Tahoe 데이터 볼륨 로그에 해당 시간대 새 기록 없음 → **최초 전원차단 순간의 문구 특정 불가**.
- **정정: HD2 Data 에 초기 설정 완료 표식 + 사용자 홈 1개 확인** → "사용자 홈 0개 · 설정 지원 화면이 뜬다" 는 틀림.
  성공 기준은 **로그인·데스크톱에 실제로 도달** 했는지.
- `.root_uuid` 불일치는 사실이지만 **실패 원인이라는 증거는 없음**(읽다 실패한 기록·Apple 안내 없음) · 수정 안 함.
- bootguard: 설치 안 함(권고 안 함). 검사 버그: Boot0080 은 %-escape 라 `105b120e` 문자열이 안 맞음 → **고침(%10%5b%12%0e)**.
  보안 설정(StartupManagerPolicy 등)을 쓰는 줄도 제거 (Astra 우려 반영).
- 권고: Sequoia 유지 · 반복 시도 중단 · 독립 백업 확인 · Apple 지원 상담 · (나중에) 별도 볼륨에 정상 설치.

---

## 2026-12-29 10:0x — 웹 사례 조사 (mobileactivationd CODESIGNING / T2 Tahoe activation)

- **BridgePatcher #602** (MacBookPro 15" 2018-19, Tahoe 26) — "Activation lock status could not be determined"
  : T2 에서 Recovery Assistant 가 mobileactivationd `getUCRTActivationLockState...` 로 T2 UCRT(ECID·serial·BridgeOS key)를
  Apple 서버(albert.apple.com/tbsc.apple.com)에 확인 → activation lock 조회 실패. (우리 CODESIGNING 과는 다른 증상; activation 계열 사례)
  https://github.com/bridgepatcher/BridgePatcher/issues/602
- **T2TahoeFixup** — "dropped" T2 모델(15,1 등) 전용 Lilu kext. README: "Genuinely natively supported T2 Macs running
  their own board IDs remain dormant unless forced." → **MacBookPro16,1 (native Tahoe support) 🡒 해당 없음**.
  https://github.com/cook0001/T2TahoeFixup
- **BridgePatcher discussions #519** — Tahoe installer stage2 T2: `com.apple.mobileactivationd.bridge` 서비스 /
  BridgeVersion(예 24.16.6005.0.0,0) · mobileactivationd.bridge 버전 문제 다룸. https://bridgepatcher.github.io/discussions/519.html
- **BridgePatcher #1081** — BridgeVersion.bin / AppleFailedBootPolicy ("A critical software update is required for your Mac") 사례
  https://github.com/bridgepatcher/BridgePatcher/issues/1081
- **Bypass T2** (scribd) — checkra1n 로 root → mobileactivationd 교체하는 T2 activation bypass 고전 자료 (우리 방식 계열, Tahoe 언급 없음)
  https://www.scribd.com/document/511228523/Bypass-T2
- **vphone-cli patch 비교** — mobileactivationd 에 `mov x0,#1; ret` (Activation bypass) — 흔한 패치 방식
  https://github.com/lakr233/vphone-cli/blob/f6da0bd8001ca9fb7f564b28ea4b7a21657ef045/Research/0_binary_patch_comparison/cfw-installation.md
- 검색으론 **"T2 activation-patch 상태에서 Tahoe 부팅 시 mobileactivationd SIGKILL CODESIGNING" 과 직접 일치하는 사례는 못 찾음.**
