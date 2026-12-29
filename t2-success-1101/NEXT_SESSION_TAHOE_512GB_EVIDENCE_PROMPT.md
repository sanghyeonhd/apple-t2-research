# [새 세션 지시] MacBookPro16,1 — 512GB 파티션의 Tahoe 기록을 최대한 전수 조사 (읽기 전용)

## 상황
- 지금 이 Mac 은 **macOS 15.7.4 (24G517) Sequoia 로 정상 부팅** 된 성공 상태 (bridgeOS 11.0.1 / 24P6010, data_ark Activated, 패치됨, bootguard 설치됨).
- **512GB 파티션(disk0s3 쪽 컨테이너)에 macOS 26.7.5 (25G450) Tahoe 복제본**이 있다.
  여러 차례 재파티션·복원·재설치를 했으니 지금 상태(볼륨 이름·UUID)는 먼저 확인해야 한다.
- Tahoe 부팅은 계속 실패 → T2(bridgeOS) `mobileactivationd` **SIGKILL CODESIGNING / Invalid Page**.
- 목적: 512GB 쪽 **모든 기록을 읽기 전용으로 최대한 확보** → 원인 분석에 쓸 증거.

## 절대 금지 (이번 세션)
- **쓰기 금지**: 파티션 재구성·Erase·`nvram` 변경·업데이트·시동 시도·Revive 금지. Sequoia 볼륨(`Macintosh HD`) 건드리지 말 것.
- 검사 도중 파일/볼륨을 변경하지 말 것. (읽기 전용 mount 만)
- 작업 결과는 별도 폴더에 저장 (예: `~/Desktop/tahoe512_evidence_<시각>/`).

## 0) 먼저: 지금 512GB 에 뭐가 있나
```bash
diskutil list
diskutil apfs list
diskutil info -all 2>/dev/null | head -200
```
- volume names / UUIDs / roles / mount points / sizes
- Tahoe 쪽 System·Data·Preboot·Recovery·Update·VM, 스냅샷, 그룹 UUID (문서: `Tahoe 26.7.5` etc)
- 읽기 전용으로 mount (`diskutil mount readOnly <dev>`).

## 1) 조사 목록 (가능한 만큼; 각각 결과를 파일로)
A. **정체**: `SystemVersion.plist`, build, `boot.efi` hash/크기, boot.efi 경로(Preboot 그룹폴더), `.root_uuid`,
   `PlatformSupport.plist`(모델 포함?), snapshot 이름·UUID·XID·sealed/RootTo, `bless --info`(가능히), `diskutil apfs listSnapshots`.
B. **설치 기록**: `/var/log/install.log`(+ .0 등), `/var/log/install.*`; `/Library/Receipts`·`/System/Library/InstallationHistory`·
   `/var/db/.AppleSetupDone`; `/Users` 목록·홈 수; `InstallHistory.plist`; `/var/db/softwareupdate*`.
C. **크래시·패닉·전원**: `/Library/Logs/DiagnosticReports/*.ips` (panic!), `*.panic`, `/var/db/PanicReporter`,
   `/var/log/system.log`, `/var/log/powermanagement*`, `pmset -g log`(이 시스템에서)
   → `grep -a "mobileactivationd\|CODESIGNING\|Invalid Page"`.
D. **unified log**: `/var/db/diagnostics`(Persist/*.tracev3) · `/var/db/diagnostics/Persist` etc 에서
   `log show --archive`/`log show --path`(가능한 방법으로) — 12/28~12/29 시도 시간대 (KST→UTC 주의: KST-9h).
E. **부팅 관련 흔적**: `/var/db/launchd*`, `/var/db/...`, `fsevents`? (가능한 범위), `/var/log/shutdown.log` 등
F. **VM/QEMU 흔적** (`AppleQEMUGuestAgent` 등), 다른 기기 이름·serial refs.
G. **문자열 검색**: 읽을 수 있는 로그에서 `mobileactivationd`, `CODESIGNING`, `activation`, `UCRT`, `T2` 등.
H. **기타**: `ls -la /Volumes/<Tahoe>` 등 루트 목록, `du`, 눈에 띄는 파일, `/private/tmp` 등.

## 2) 방법 메모
- sudo 필요할 수 있음 (TCC/Full Disk Access).
- 대상은 **마운트 된 Tahoe 볼륨 쪽의 경로** (`/Volumes/…/private/var/log/…` 등) — booted Sequoia 의 `/var/log` 와 혼동 말 것.
- 시간은 **KST** 로 기록하되 로그 원문 UTC 에서 변환 (−9h) 표기.
- 가능하면 각 파일 `shasum -a 256`.

## 3) 산출물
- `~/Desktop/tahoe512_evidence_<시각>/REPORT.md` — 목록·발견·의미·'확인 못함'까지.
- 원본 복사파일(작은 것)·목록·해시.
- **하이라이트**:
  ① Tahoe 실패 시각의 로그·크래시(어느 파일에 뭐가)  ② 설치 완료 여부(install.log 최종 상태)  ③ 스냅샷/Preboot 상태
  ④ `mobileactivationd` CODESIGNING 관련 단서  ⑤ 이전 시도 흔적들.
- 읽기 전용으로만; 이 실행을 마친 뒤에도 Sequoia 성공 상태를 유지할 것.
