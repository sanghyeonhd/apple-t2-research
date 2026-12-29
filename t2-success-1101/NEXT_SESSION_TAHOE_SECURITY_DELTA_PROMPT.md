# [추가 지시] Tahoe 26.7.5 ↔ Sequoia 15.7.4 전환 시 보안 관련 변경사항 전수 파악 (읽기 전용)

(앞선 "512GB Tahoe 기록 전수조사" 를 진행하면서 같은 세션에서 이 항목도 조사)

## 상황
- 지금 16인치 MacBookPro16,1 은 macOS **15.7.4 (24G517)** Sequoia 로 부팅, **512GB 파티션에 Tahoe 26.7.5 (25G450)** 설치본.
- T2 활성화 패치 상태 (bridgeOS 11.0.1 / 24P6010).
- 우리가 Tahoe↔Sequoia 를 오갈 때 보안관련 값이 바뀌는 게 관찰됨:
  예) AppleSecureBootPolicy 가 "보안 없음(0x00)" → %01 로 바뀜 · SystemStartupMute 0x00↔0x80 · AppleFailedBootVolumeUUID …
- **목표: "Tahoe 에서 Sequoia 로 넘어갈 때" 변하는 보안 관련 설정·값을 빠짐없이 목록화.**
  (어느 값이 어느 방향으로, 어느 타이밍에, 어떤 파일/로그 근거로)

## 절대 금지
- 읽기 전용!! nvram 쓰기·재설정·erase·재시동·시동시도·업데이트 설치 금지. Sequoia 볼륨/부팅 상태 변경 금지.
- 이 조사는 **관찰**만; 변경 없는 정찰.

## 조사 대상 (다층)
### 1) NVRAM / EFI Variables (지금 Sequoia 부팅 상태에서 읽기)
- `nvram -p` · `ioreg -l -w0` 의 Variables 전체(이름·GUID·값·크기) 덤프 → 파일로.
- 보안 관련: AppleSecureBootPolicy, AppleSecureBootUefiPolicy, AppleSecureBootWindowsPolicy, AppleSecureBootManagedPolicy,
  StartupManagerPolicy, StartupManagerManagedPolicy, AppleSecureBootFailureReason, AppleSecureBootKernelFailureReason,
  AppleFailedBootVolumeUUID, BootState, boot-args(bridgeOS + 7C43), csr-active-config, run-efi-updater,
  IAS_ENV_SKIP_ATTESTATION, HW_BOOT_DATA, SystemStartupMute, SecureBoot* 가족 등 (이름中含 Secure/Boot/CSR).
- 정책 값들의 **의미 분류**는 Apple 문서(T2 Startup Security)와 대조.
- "성공 기준값" (15.7.4 성공시): AppleSecureBootPolicy %01 · StartupManagerPolicy %03 · StartupManagerManagedPolicy %00 ·
  AppleSecureBootUefiPolicy %02 · AppleSecureBootPolicy 등 — **현재 값과 다른 항목을 특히 표시**.
  (이 기준값은 15인치 호스트의 t2-success-1101 대화록 기준: 위 참조)
- **어떤 타이밍에 바뀌는지**: 이전 시도 기록에서 알려진 것 — 실패한 Tahoe 부팅 후, Option 선택 후, "보안 없음" 설정 후 등.

### 2) macOS 보안 상태 (Sequoia 와 Tahoe 각각)
- `csrutil status` · `csrutil authenticated-root status` · `csrutil all`(가능히)
- FileVault: `fdesetup status` (Tahoe 볼륨 쪽은 파일/설정 검사)
- `system_profiler SPiBridgeDataType` · `nvram` 정책
- APFS: 스냅샷 sealed 여부 / `diskutil apfs list`, Volume Role; root snapshot 이름
- SIP/SSV 관련 설정파일: `/System/Library/CoreServices/CoreTypes.bundle...`? 가능한 범위
- Tahoe 쪽의 설정/펌웨어 요구: `System/Library/CoreServices/PlatformSupport.plist`, 보안 관련 plist
  ('SecureBoot', 'Security' 키워드 등)
- Tahoe 의 `/var/db/` 에 남은 보안 관련 기록: `/var/db/csrutil*`? `/var/db/...
- FileVault 설정 상태 (Tahoe Data: /Volumes/…/private/var/db/...?)

### 3) 로그에서 "전환 순간 변경" 찾기 (Tahoe 데이터 볼륨의 unified log·system.log·install.log)
- `grep -a` / `log show --archive …` (가능한 방법)으로 키워드: AppleSecureBootPolicy, csr-active-config,
  StartupManagerPolicy, "secure boot", "Secure Boot", "No Security", "Medium Security", "authentication", "UCRT",
  "mobileactivationd", "CODESIGNING", "activation" 등.
- 시각: KST 12/28 18:14~18:19 · 12/29 01:17~02:14 · 02:44~03:36 (UTC 는 −9h) — 그 주변.
- "보안 없음" 설정 → 재부팅 → 값 복귀 같은 데 대한 흔적.
- 부트 중 NVMe/EFI write log가 nvram 에 반영되는 부분: (boot-breadcrumbs?).

### 4) 비교표 산출
`SECURITY_DELTA.md`:
| 항목 | Sequoia 15.7.4 현재값 | Tahoe 26.7.5 (볼륨/파일 기준) | 전환 시 변동 | 근거(파일·로그) |
- 변경이 관측된 것만이 아니라, **확인 못 한 것도 "미확인"으로** 명시.
- "Tahoe 에서 Sequoia 로 넘어갈 때" 어떤 값이 'Tahoe 상태 → Sequoia 상태' 로 돌아가는지 시간순 타임라인으로.

### 5) 의미 해석(가설)
- 이 차이가 boot 실패(T2 CODESIGNING)와 관계있을지 가설·근거 정리 (단정 금지).

## 제약
- 쓰기·변경·재시동 없다. 결과는 `~/Desktop/tahoe512_evidence_<시각>/SECURITY_DELTA.md` (+ 덤프 파일들).
- 읽기만; 이 세션 뒤에도 Sequoia 성공 상태 유지.
