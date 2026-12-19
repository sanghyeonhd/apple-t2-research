# DFU 연결 후 checkm9 T2 bypass 실행 기록 (2026-12-19 11:15–11:17 KST)

## 시작 상태 (before-status.json)

- `checkm9 t2 status`: present true
- serial: `CPID:8012 CPRV:10 CPFM:03 SCEP:01 BDID:3A ECID:0001293234028026 IBFL:3C SRTG:[iBoot-3401.0.0.1.16]`
- cpid 32786 (0x8012 = T8012/T2), pwned **false**

## 실행 1 — `checkm9 t2 run --attempts 1` (attempt-1.log)

진행: `running checkm8 (T8012) ...` → `*** checkm8 exploit by axi0mX ***` → Found serial
→ configure/payload 준비 → stall/leak/usb_reset → DFU 재확득까지 진행.

그 후 `checkm8.py`의 **첫 대용량 async control transfer** (0x21 DFU_DNLOAD, 0x800 bytes)
에서 `libusb_cancel_transfer(...) == 0` assertion 이 깨졌다.

```
Traceback (most recent call last):
  ...
  File ".../checkm9/t2/checkm8.py", line 543, in exploit
    libusb1_async_ctrl_transfer(device, 0x21, 1, 0, 0, b'A' * 0x800, 0.0001)
  File ".../checkm9/t2/checkm8.py", line 52, in libusb1_async_ctrl_transfer
    assert usb.backend.libusb1._lib.libusb_cancel_transfer(transfer_ptr) == 0
AssertionError
```

프로세스는 exit **139** (segfault)로 끝났다. assertion 으로 예외가 난 상태에서 libusb
비동기 전송 객체가 정리되지 않고 프로세스가 종료되며 crash 한 것으로 보인다.
그 직후 `t2 status` 는 **아직 DFU 05ac:1227, 같은 serial** 을 보고했다.

## 실행 2 — 같은 명령 재시도 (attempt-2.log)

- `running checkm8 (T8012) ...`
- `Found: CPID:8012 ... SRTG:[iBoot-3401.0.0.1.16]`
- 잔여 단계 진행 후 `usb_reset` 다음의 `dfu.acquire_device()` 에서

```
ERROR: No Apple device in DFU Mode 0x1227 detected after 5.00 second timeout. Exiting.
```

로 종료(exit 1).
그 뒤 장치는 **05ac:8600, "Apple T2 Controller", serial 00000...** 로 열거되었고
`checkm9 t2 status` 는 present false. → **DFU 상태를 벗어나 T2 controller 모드로 돌아갔다.**

## 현재 상태

- `checkm9 t2 status`: present false (05ac:1227 없음)
- 05ac:8600 Apple T2 Controller 만 enumerating.
- pwned 되지 않았다. 이미지 패치(sigcheck)는 **실행되지 않았다**
  (실행 순서: pwn 성공 후 sigcheck 이므로).
- 로컬 T2 칩과의 연결성 이상은 없음 — 이번 대상은 외부 c-to-c 연결로 DFU 1227 이었고,
  reset 후 normal controller 0x8600 로 돌아간 것.

## 원인/다음 단계

1. 실패 지점은 exploit의 timing-critical async transfer 의 **cancel 반환값**이 0이 아닌 것.
   (transfer가 cancel 전에 완료되었을 가능성이 큼. 다음 시도에서 rc와 transfer status /
   actual_length 를 출력하도록 계측을 넣어 두었다.)
2. 현재 장치는 DFU가 아니다. **다른 MacBook Pro를 다시 DFU 모드로** 만들어 주어야
   다음 시도를 할 수 있다.
3. DFU 재진입 후 `checkm9 t2 run --attempts 1` 로 rc 값 확보 → timing(0.0001s 대기) 조정
   여부를 판단한다.
4. 이번 실행에서 account/password 조회·변경은 하지 않았다. sigcheck patch 도 쓰이지 않았다.

## 실행 3 — DFU 재진입 후 재시도 (attempt-3.log)

사용자가 다른 MacBook Pro를 다시 DFU로 진입시킨 뒤(`checkm9 t2 status` present true, 같은
CPID:8012 serial, pwned false) 같은 명령을 다시 실행.

- `running checkm8 (T8012) ...` → `Found: ...` → 초기 stall/leak 단계 → usb_reset
- 다시 `ERROR: No Apple device in DFU Mode 0x1227 detected after 5.00 second timeout. Exiting.`
- 이후 장치는 다시 **05ac:8600 Apple T2 Controller** 로 열거됨. `t2 status` present false.
- 이번에도 pwned 되지 않았고 sigcheck 는 적용되지 않았다.

→ checkm8 이 타이밍 민감해 매번 성공하지 않음 (첫 시도에는 reset 후 DFU 재획득에 성공
했으나 cancel 에서 실패). DFU 재진입 후 재시도 필요.

## 실행 4 — DFU 재진입 후 (attempt-4.log)

`libusb_cancel_transfer` 의 반환값이 나왔다:

```
libusb_cancel_transfer rc=-4 status=0 actual_length=0 length=2056
T2 bypass attempt 1/1 failed: async ctrl transfer cancel returned -4
```

`-4` = **LIBUSB_ERROR_NO_DEVICE** (cancel 시점에 장치가 사라짐). 이 직후 장치는
다시 05ac:1227 DFU 로 재열거되었으나 serial 은 여전히 pwned 아님
(같은 CPID:8012 ... iBoot-3401.0.0.1.16). 즉 실패.

## 실행 5 — DFU 로 재열거된 상태에서 `--attempts 3` (attempt-5.log)

시작할 때는 1227 DFU 가 보였으나 exploit 초기 단계 → usb_reset 후 DFU 재열거가
5초 안에 안 되어 다시 `No Apple device in DFU Mode 0x1227 detected after 5.00 second timeout`
로 종료, 이후 05ac:8600.

## 지금까지 관측한 실패 지점

| 회차 | reset 후 1227 재획득 | async 0x800 cancel |
|---|---|---|
| 1 | 성공 | nonzero (assertion, 값 미기록) |
| 2 | 실패(→8600) | — |
| 3 | 실패(→8600) | — |
| 4 | 성공 | **rc=-4 LIBUSB_ERROR_NO_DEVICE** |
| 5 | 실패(→8600) | — |

→ checkm8 실패가 재현되고 있다. 4회차에서 cancel rc=-4(NO_DEVICE)를 확인.
다음 코드 개선: `dfu.acquire_device()` 의 sys.exit 를 없애고 RuntimeError 로
전환해 flow.run 의 attempts 재시도를 타게 했고, cancel 실패 시 device 를 release
하도록 했다.

## 실행 6 — DFU 재진입 후, 자동 재시도 동작 확인 (attempt-6.log)

- 1회: exploit 진행 → async 0x800 cancel **rc=-4** → release 후 RuntimeError 로 전환돼
  flow.run 의 attempts 루프가 동작.
- 2회: 장치는 다시 1227 DFU 로 보였고 `Found: CPID:8012...` 까지 진행했으나
  usb_reset 후 `No Apple DFU device 0x1227 (timeout 5.0s)`.
- 3회: `no Apple DFU device (05ac:1227) found`.
- 현재 다시 05ac:8600. pwned 아님.

→ attempts 루프(자동 재시도)는 정상 동작. 하지만 checkm8 의 확률적 성공(partial USB
transaction)까지는 아직 도달하지 못함.

## 실행 7 — DFU 재진입 후 --attempts 5 (attempt-7.log)

- 1~5회 모두: `Found: CPID:8012 ...` → 초기 stall/leak → reset 후 DFU 재획득 →
  async 0x800 transfer → **`libusb_cancel_transfer rc=-4 status=0 actual_length=0 length=2056`**
- 5회 모두 같은 결과. rc=-4 직후 장치는 다시 1227 DFU 로 열거되어 다음 attempt 가 다시
  `Found:` 에 도달했다.
- 5회 종료 후에도 장치는 1227 DFU (pwned 아님).

→ ipwndfu8012 포트에서는 이 지점이 계속 -4 로 재현된다 (확률 문제라기보다 이 경로로는
   진입하지 못하는 상태).

## 대안: 0x7ff/gaster (앱이 참조한 gaster 구현) macOS IOKit 빌드

checkm8-oss 의 0x7ff__gaster 를 `gaster-build/` 로 복사해 `make macos` 로 빌드 성공
(x86_64 Mach-O, CoreFoundation/IOKit). gaster.c 의 T8012 분기(그리고 앱의 _gaster_checkm8
이름)와 같은 알고리즘을 시도.

- `./gaster pwn` 을 Python subprocess(timeout=180) 로 실행 → TIMEOUT, stdout 이 버퍼링되어
  진행 메시지 없음.
- 타임아웃 후 Apple 05ac 장치가 전혀 열거되지 않음 (system_profiler 에는 호스트 T2Bus 만).
  → 외부 T2 장치는 다시 DFU 재진입이 필요.
- 다음 시도에서는 PTY 로 stdout 을 받아 어느 Stage 에서 멈추는지 확인할 것 (run_gaster.py).

## 실행 8 — DFU 재진입 후 gaster(IKOKit) pwn, PTY 로그 (gaster-run-2.log)

gaster 가 RESET/SETUP/SPRAY/PATCH 4단계를 모두 **ret: true** 로 통과했다.

```
[IOKit] Waiting for the USB handle with VID: 0x5AC, PID: 0x1227
CPID: 0x8012 / Found the USB handle.
Stage: RESET   ret: true
Stage: SETUP   ret: true
Stage: SPRAY   ret: true
Stage: PATCH   ret: true
[IOKit] Waiting for the USB handle with VID: 0x5AC, PID: 0x1227
<180초 TIMEOUT>
```

PATCH 성공 후 `reset_usb_handle` 뒤 USB handle(0x5AC:0x1227)를 다시 못 찾고 180초 동안
대기만 했다. 타임아웃 후 system_profiler 에도 외부 Apple USB 장치가 전혀 안 보이고
호스트 T2Bus 장치만 보인다 → 장치가 USB에서 내려간 상태.

→ 여기서 처음으로 PATCH 단계까지 도달했다 (ipwndfu8012 포트는 cancel -4 에서 계속 멈췄음).
   PATCH 후 re-enumeration 이 안 된 것이 다음 풀어야 할 지점.

## 실행 9 — DFU 재진입 후 gaster(IKOKit) 재시도 (gaster-run-3.log)

- 시작 시점 `checkm9 t2 status` (libusb) 는 present false 로 나왔으나, gaster 의 IOKit
  wait_usb_handle 이 곧 0x5AC:0x1227 를 찾고 CPID 0x8012 확인.
- RESET / SETUP / SPRAY / PATCH 모두 **ret: true**
- PATCH 후 `[IOKit] Waiting for the USB handle ... 0x1227` → 240초 TIMEOUT
- 이후 다시 외부 Apple USB 장치 없음 (system_profiler: 호스트 T2Bus 만).

### 추가 빌드

`gaster-libusb` — 같은 gaster.c 를 `-DHAVE_LIBUSB` (Homebrew libusb 1.0.30, openssl)
로 빌드한 variant 를 준비했다 (libusb 이벤트 루프 기반 async 경로). 다음 DFU 재진입 시
우선 시도할 예정.

## 실행 10 — gaster libusb 변종 (gaster-libusb-run-1.log)

- `[libusb] Waiting ... 0x5AC 0x1227` → Found → RESET/SETUP/SPRAY/PATCH 모두 `ret: true`
- PATCH 후 재열거 대기 240초 TIMEOUT → 장치는 다시 05ac:8600.

## 상류 gaster 이슈 #53 (T2 전용, open) 확인 → workaround 빌드

`0x7ff/gaster` GitHub issue #53 "Hangs after PATCH stage on 8012(T2)" 는 바로 이 증상이다.
댓글(asdfugil)이 first-bad-commit 을 찾고 root cause 로 gaster.c#L1218 (PATCH 끝의
`send_usb_control_request_no_data(... DFU_FILE_SUFFIX_LEN ...)` 와
`send_usb_control_request_no_data(... 0 ...)` 두 호출)을 지목했다. 그 두 호출을 빼면
"첫 gaster 명령은 실패하지만 두 번째부터는 된다"고 한다.

그래서 `cpid == 0x8012` 일 때만 그 두 호출을 건너뛰도록 gaster.c 를 패치하고
`gaster-iokit-t2fix`, `gaster-libusb-t2fix` 를 재빌드했다 (원본 gaster.c 는
gaster.c.orig 로 보존). 다음 DFU 진입 시 이 t2fix 빌드로 시도한다.

## 실행 11 — gaster issue #53 workaround (cpid 0x8012 에서 두 DNLOAD 생략)

`gaster-libusb-t2fix` (240초) 실행:
- PATCH 후 이번에는 hang 하지 않고 DFU 0x1227 로 다시 열거됨 → gaster 루프가 RESET/SETUP/SPRAY/PATCH 를
  반복. 240초 동안 PATCH 117회.
- 그러나 매번 `checkm8_check_usb_device` 가 pwned=false (serial 에 PWND 없음) → RESET 부터 다시.
- 2회차(120초) 도 62회 PATCH 반복. 여전히 pwned 아님.

→ workaround 는 "hang" 만 없앨 뿐 실제 pwned 상태로는 가지 못했다.

## 실행 12 — regression 이전 commit (7ffffff236…) 시도

issue #53 댓글의 "previous commit works" commit 을 받아 IOKit/libusb 로 빌드.
- RESET → SPRAY → SETUP → PATCH ret:true → 재열거시 serial 그대로 (PWND 없음) →
  "Exploit failed." (rc 1) 로 종료.
- IOKit 10회 연속 + libusb 3회 모두 Exploit failed.
- 4회차 libusb 이후 SPRAY 뒤 재열거 timeout → device 05ac:8600 으로 이탈.

## 현재

- 12:0x 시점 device 05ac:8600 (DFU 아님), pwned 아님.
- 다음: 다시 DFU 진입 후 (a) good commit 계속 재시도, (b) ipwndfu8012 cancel timing 개선을 더 시도.

## 실행 13 — Achilles (alfiecg24) checkm8 유틸리티 (achilles-run2.log)

checkm8-oss 의 alfiecg24/Achilles (A7–A11, T8012 config 포함) 를 macOS 용으로 빌드해
`./build/Achilles -s -d` 실행. 1회차는 stdout 버퍼링으로 timeout, 2회차 PTY 로그:

```
<Info>: Found device in DFU mode!
<Info>: Stage 1: heap spray
<Info>: Stage 2: trigger use-after-free
<Info>: Stage 3: payload execution
<Success>: Checkmate!
<Success>: Exploit succeeded.
RC 0
```

드디어 "...Exploit succeeded" 이 나왔다. 그러나 그 직후 USB 상태를 보면
**05ac:8600 (iBridge T2, external port)**, serial 은 영문자 없이 0 으로 채워져 있다
(0x1227 PWND DFU 아님). `checkm9 t2 status` present false.
→ Achilles 도 "성공" 로그 뒤 PWND serial 상태를 만들지 못함.

(참고: AppleWiki USB PIDs: 0x8600 = iBridge T1/T2, external USB port before macOS
takes over. t2 status 는 0x1227 DFU 만 본다.)

## 실행 14 — DFU 재진입 후 Achilles 재시도 (achilles-run3.log)

- 다시 `Checkmate! Exploit succeeded.` (RC 0).
- 직후 USB: 05ac:8600, serial `000000000000\x00...` → 0x1227 PWND DFU 아님.
- 2초·3초 후 재확인도 0x8600 그대로. `t2 status` present false.

→ Achilles 도 반복 시도해 "success" 로그는 내지만 PWND DFU 로 남지 않고 iBridge T2 (0x8600)
상태로 돌아간다. 다음으로는 T2 PongoOS 계열(04-checkra1n-pongoos/Hackers-In-inTrusion__T2_PWN_PongoOS)
자료를 참고할 수 있는지 확인 예정.

## 실행 15 — Achilles -p (PongoOS) 시도 및 반복 재시도 (achilles-p-run1.log 등)

- Achilles -p -d: Stage 3 에서 `Failed to prepare payload for device with CPID 0x8012.`
  → Achilles 의 PongoOS 모드 payload 는 T2 미지원. 실패 후 장치는 스스로 0x1227 로 돌아왔다.
- 그 후 Achilles -s -d: 1회는 "Reset failed." 후 timeout, 다음 회 success, 직후 강제 종료 상태는
  **0x1227 DFU 그대로 (serial 에 PWND 없음)**. 이전처럼 0x8600 으로 가지 않는 경우도 있었다.
- 6회 루프: 1~3회 `Exploit succeeded` (state 0x1227, pwned false), 4~6회는 timeout.
- 6회 후에도 0x1227 DFU (pwned false) 유지.

→ Achilles -s 의 "Exploit succeeded" 는 나지만 PWND serial 은 여전히 안 붙는다.
현재 장치는 다시 DFU 0x1227 (pwned false) 이므로 추가 재시도는 바로 가능.

## 실행 16 — 30회 회차 자동 루프 + 교차 확인 도구 (achilles-loop-state.log)

- 30회 회차: `Exploit succeeded` 14회, timeout 17회, 그 밖 1회? → 결국 모두 state
  `[('0x1227', False)]` (PWND 없음). DFU 는 계속 유지됨.
- 교차 확인: `DYLD_LIBRARY_PATH=/tmp/ireclib ./t8012-DTS/resources/bin/irecovery -q` →
  CPID 0x8012, SRTG iBoot-3401.0.0.1.16, **MODE: DFU, PWND 행 없음**.
- 조사 내용: COMMUNITY_RESEARCH.md 참고 (gaster #53, t8012-DTS #3, T2 fork, checkra1n/PongoOS).

## 실행 17 — checkra1n 로 시도 (2026-12-19 12:52~13:03)

- checkra1n 0.12.4-beta (공식 macOS DMG) `--cli --verbose-logging` 180초 실행:
  checkm8 단계 반복. "Checkmate!" → "Checkm8 Trying to run payload..." →
  DFU device found → "Got a device in DFU that should have been waiting for bootstrap,
  resetting..." → "Exploiting" 반복. 진전 없음.
- 0.12.4 10분 재실행: 같은 반복 후
  "Timed out in state 1, assuming we are back to square one with this device. (error code: -31)"
  → 이탈, 장치 05ac:8600.
- checkra1n 0.11.0-beta: "Stalled input endpoint" 직후 **RC -11 (SIGSEGV)** 두 번 → 사용 불가
  (macOS 15 에서의 호환성 문제로 추정).
- checkra1n BugTracker #2307 (T2 MacBookAir9,1, 0.12.4): 같은 지점
  ("If everything went correctly, you should now have code execution.") 에서 hang. 보고됨.
  (댓글: newer bridgeOS 는 checkra1n 지원 밖이라 언급.)

- 사용자가 "checkra1n pkg 설치완료" 라고 했지만 /Applications, ~/Applications, /usr/local/bin
  등에서 checkra1n.app/pkg receipt 를 찾지 못함. 현재 장치 05ac:8600.

## 실행 18 — DFU 재진입 후 Achilles 루프 2회차에서 crash (achilles-loop-state.log)

- 13:05:54 loop1 start 0x1227 → `Exploit succeeded` → state 0x1227 pwned False (변화 없음)
- loop2: `Reset failed.` (rc -11 / SIGSEGV) → 장치 사라짐 (05ac 없음, system_profiler 에도 없음)
- 15초 대기 후에도 복귀 안 됨 → 사용자 재-DFU 필요.

## 실행 19 — 사용자가 실행한 checkra1n GUI 확인

- `/Applications/checkra1n.app` (0.12.4, 사용자가 설치) 프로세스 pid 29313 실행 중.
- CUA accessibility 로 창 확인 (win 2654):
  "Welcome to checkra1n! Connect your iPhone, iPod touch, iPad, or AppleTV to begin."
  Start 버튼 disabled. → 장치를 인식하지 못한 상태.
- USB: 05ac 장치 0개 (직전 Achilles SIGSEGV 이후 사라진 상태 그대로).
- t8012 guide 에 따르면 T2 는 GUI 모드가 지원되지 않고 CLI 모드
  (`.../checkra1n --cli`) 로 해야 한다. GUI 창의 Start 로는 진행 불가.

## 실행 20 — checkra1n GUI 설정 (장치 없이 사전 세팅)

- checkra1n 창을 app.activate() 로 foreground 로 가져옴 (window 2654).
- cua 화면캡처 시도 → PERMISSION_DENIED (screenRecording false). 사용자가 승인 대기.
- GUI Options 세팅:
  - Allow untested iOS/iPadOS/tvOS versions = 1 (ON)
  - Verbose Boot = 1 (ON, Boot Arguments 필드가 "-v " 로 자동 설정됨)
  - Safe Mode = 0, Skip A11 BPR check = 0, Dark Blockchain = 1 (기본값 유지)
  - Back 으로 메인 화면 복귀. 메인 화면: "Connect your iPhone..." / Start disabled (장치 없음)
- t8012 guide: T2 는 CLI 모드만 지원. DFU 재진입 시 설치본
  `/Applications/checkra1n.app/Contents/MacOS/checkra1n --cli --verbose-logging` 로 시도 예정.

## 실행 21 — Screen Recording 권한 등록 성공 (CUA)

- 사용자가 시스템 설정에 `DSH Computer Use` 를 등록했지만 `screenRecording` 은 false 유지
  → macOS 는 helper 재시작 후 반영.
- helper 프로세스(pid 48395) 종료 → 다음 cua 호출 시 자동 재시작 → `screenRecording: true`.
- checkra1n 창(480x348) screenshot 성공 확인 (Welcome 화면).
- GUI Options 재확인: Allow untested=1, Verbose Boot=1 (-v), Safe Mode=0, Skip A11 BPR=0, Dark Blockchain=1.
- Finder 에서 선택 가능하도록 ~/Desktop/DSH Computer Use.app 심볼릭 링크를 만들어 둠.

## 조사 — blocker research (BLOCKER_RESEARCH.md 참고)

- T2 payload config 이 fork 마다 3종 (svc64 원조 / hack-different MCMrARM / gaster). 원조 미시도.
- t8012-DTS 는 checkm8 후 t8012_heap_fix.fix_heap() 를 호출 (우리 flow 미연결).
- HoolockLinux T2 Linux doc: palera1n -lp -k Pongo.bin 으로 T2 PongoOS 부팅.
  palera1n v2.4 macOS x86_64 + Pongo.bin(238096B) 확보.
- 현재 USB 05ac device 없음.

## 실행 예정 — DFU 재진입 전 준비 (STATE_PREP.md)

- t2_session_orchestrator.py 작성: state 분류 → 래더 실행 → 상태별 분기.
- svc64 원조 T2 payload variant (CHECKM9_T2_PAYLOAD_VARIANT=original) 구현.
- flow.run 에 t8012_heap_fix 연결 (pwn 후, sigcheck 전), tests 69 OK.
- state simulation: 세션당 성공 76.3% (200k), DFU 유실 20.9%.

## 실행 22 — 가상 DFU 로컬 테스트 (하드웨어 미접촉)

- tests/test_t2_virtual_dfu.py 추가 → orchestrator end-to-end 5 케이스 통과
  (성공/pongo/DFU lost/already PWND/ABSENT).
- run_virtual_dfu_success.py: VIRTUAL DFU: SUCCESS (rc 0), log=virtual-dfu-success.log
- 전체 76 tests OK.
- 로컬 T2 = bridgeOS 10.3 / 23P3120 (target 은 iBoot-3401.0.0.1.16) → 같은 T2 칩이지만
  payload 설정 대상이 아님. self DFU 는 외부 Mac 필요 + 호스트 세션 끊김 → 미시도.
- Time Machine 대상 없음, Data 여유 12GB → 전체 백업 불가 (시스템 무변경이라 불필요).

## 조사 — 실제 하드웨어 테스트 대안
- 현 USB 05ac 없음. 로컬 T2 23P3120 은 target 3401 config 와 불일치.
- T8012 emulator 없음. apple-t2-xpc 는 SIP disable 필요 → 제외.
- 유일한 호환 실물 = 외부 MacBookPro. --probe (HIL preflight) 추가 → 76 tests OK.

## 실행 23 — 원격 DFU (USB-PD VDM) 시도
- macvdmtool 빌드, 관리자 권한으로 실행 → AppleHPMIECS 에서 unlock 실패 (Status APP).
- Intel host 에서는 USB-C PD HPM 이 Thunderbolt switch 하위뿐 → VDM 불가.
- 공식 지원: Apple Silicon sender. 원격 DFU 는 불가로 결론.

## 실행 24 — 원격 DFU 추가 시도 (Intel T2)
- patch: skip unlock → DBMa 실패; RID1 → Connection: None.
- restorekit: host trigger aarch64 only. community: same failure on MacBookAir8,1.
- 현재 USB 장치 0개. 원격 DFU 는 Intel host 로 불가.

## 코드 리뷰 (CODE_REVIEW.md)
- fixed: SystemExit/AssertionError catch (retry 작동), acquire timeout 5→10s,
  LOG_DIR mkdir, svc64 attempts 3, preflight, +1 test (77 OK).

## 2차 보강
- async cancel fast path + CHECKM9_T2_ASYNC_TIMEOUT_MS.
- gaster false-success warning.
- tests/test_t2_protocol_compat.py (usbexec ↔ gaster payload).
- palera1n dry-run OK ("Waiting for devices").
- post-sigcheck serial timeout 10s. 80 tests OK.

## 디컴파일 핵심 우회코드 재검토 (DECOMPILED_BYPASS_REVIEW.md)
- `_init` → dlopen/dlsym → `_gaster_checkm8` → init_usb_handle(0x5ac, 0x4141) → wait_usb_handle(checkm8_check_usb_device).
  → 앱은 checkm8 후 PongoOS(0x4141) 열거를 성공으로 본다.
- T2 checkm8 상수(0x100008DB8 등)는 MAIN 바이너리에 0회 → 앱에 T2 payload 없음.
- 채택: 오케스트레이터 `wait_after_success_hint(20s)` — success log 후 PONGO/PWND 지연 열거 폴링.

## 실행 25 — palera1n 로 PongoOS 도달 (성공!) 2026-12-19 20:25

- DFU (CPID 8012, iBoot-3401.0.0.1.16) 확인 → t2_session_orchestrator 실행
- palera1n 2.4 + HoolockLinux Pongo.bin:
  - checkra1n 0.1337.3 (palera1n 내장) : `Attempting to perform checkm8 on 8012 10` →
    `checkm8 setup stage` → `Stalled input endpoint after 8 steps` → `Checkmate!`
    → `Entered download mode` (20:25:23) → `Booting PongoOS...`
  - 그 후 USB: **05ac:4141** serial
    `CPID:8012 BDID:3A ECID:0001293234028026 SRTG:[PongoOS-2.6.3-bb492b00]`
  - `flow.wait_for_pongo` found True.
- 오케스트레이터는 스텝 직후 일시적 ABSENT(재열거 중)를 최종으로 판단해 exit 2 했음.
  → `wait_after_success_hint` 를 DFU 뿐아니라 ABSENT 등에서도 PONGO/PWND 가 나올 때까지
  20초 폴링하도록 수정 (commit cd637ad, 82 tests OK).
- 로그: reports/dfu-test-20261219/session-logs/palera1n-202517.log
  state: PONGOOS_SUCCESS.json

## 실행 26 — cold DFU → palera1n full flow → PongoOS → kernel 부팅 시도 (20:42)

- cold DFU(정상부팅 후 껐다 다시 키조합) → checkm8 1회 성공 (Checkmate! 20:42:14 → Entered download mode 20:42:18)
  → PongoOS → 20:42:20 Found PongoOS USB Device → 20:42:21 Booting Kernel... → palera1n RC0.
- 이로써 palera1n 의 pongo_usb_callback 전체(fuse lock → sep auto → kpf modload → flags →
  ramdisk → overlay → xargs → bootx)가 실행됨. 로그: session-logs/palera1n-full-2042.log
- 부팅 후 USB: 05ac:8600 "Apple T2 Controller" serial 000000000000. usbmuxd 에는 등록됨(idevice_id -l).
  - ideviceinfo -u 000000000000 → "Could not connect to lockdownd: Mux error (-8)"
  - iproxy 2222 44 → usbmuxd "Connection refused" → SSH 없음
- 결론: palera1n 으로는 여기까지. T2 checkra1n 가이드의 "T2 boot 후 stall → USB unplug/replug →
  overlay → iproxy 2222 44" 단계(palera1n 은 여기서 exit). palera1n T2 iBridge 지원 제한(#580,#514)과 일치.
- 참고: 20:38 cold DFU 전의 71회 Checkmate-starting over loop 는 cold boot 으로 해소됨
  (cold DFU 에서는 1회만에 Entered download mode).

## 실행 27 — cold DFU → checkra1n 0.12.4 CLI T2 (20:46)

- `checkra1n --cli --verbose-boot --verbose-logging` (GUI checkra1n 종료 후)
- Checkm8 Preparation/Setup/Trigger → Checkmate! → "Checkm8 Trying to run payload..."
  → "If everything went correctly, you should now have code execution." → DFU device disconnected
  → 장치 USB 에서 사라짐 (05ac device 없음) → 90s 후
  `Timed out waiting for bootstrap upload (error code: -20)`.
- checkra1n 프로세스는 계속 살아서 device 대기. T2 가이드의 "stall → USB unlug/replug → overlay" 단계로 보임.

## 실행 28 — cold DFU → checkra1n 0.12.4 → 타이밍맞춰 리플러그 (20:52)

- DFU → checkra1n CLI: ... Checkmate! (20:52:39) → Trying to run payload → code execution
  → DFU device disconnected (20:52:39).
- 이번엔 90초 창 안(20:52:50 근처)에 USB 리플러그 → **그래도 외부 T2 재열거 없음**
  (system_profiler 에 내장 카메라/T2 만) → 20:54:09 Timed out waiting for bootstrap upload (-20).
- 추정: 리플러그가 코드실행 후 11초로 너무 빨라 T2 부팅 전에 끊었을 수 있음.
  가이드 "wait for T2 to boot ... then unplug/replug" → 다음에는 30~45초 대기 후 시도 예정.
- 참고(검색): checkra1n 0.12.4 는 최신 bridgeOS 미지원 사례(#2307, BridgeOS 9.3),
  "bootstrap upload timeout 은 반복/재실행으로 성공한 사례 있음"이라는 글도 있음.

## 실행 29 — 30초 대기 후 리플러그 timing (20:59)

- checkra1n 0.12.4 CLI: Checkmate → code execution → DFU device disconnected (20:59:14).
- 20:59:40 에 리플러그(마커 +26s), 그러나 즉시 재열거 없음.
- 21:00:29 "DFU mode device found" → "Got a device in DFU that should have been
  waiting for bootstrap, resetting..." → checkm8부터 다시 시작
  (T2 가 DFU 로 돌아옴 → bootstrap upload 실패) → 21:00:31 다시 code execution → disconnect.
- 즉 checkra1n 0.12.4 의 T2 수순은 code-execution 후 bootstrap device 가 아니라 DFU 로 돌아옴.
  checkra1n BugTracker #2307 (T2, 최신 bridgeOS 미지원)과 같은 증상.
- 리플러그 타이밍(11s/26s)과 무관하게 같은 결과 → checkra1n 0.12.4 T2 경로는 bridgeOS 10.x 미지원으로 판단.

## 실행 30 — palera1n rootful (-f) 로 재시도 (21:06)

- 발견: palera1n 매뉴얼 "On tvOS and bridgeOS, only rootful is supported." — 지금까지 -l (rootless, iOS only) 사용이 오류.
- `palera1n -f -v -k Pongo.bin` (cold DFU) → Checkmate → download mode → PongoOS →
  fuse lock / sep auto / kpf 30850B modload 127808 / palera1n_flags 0x1 / ramdisk 54688B /
  ramdisk 2097152 / overlay 3331805B / xargs / bootx → Booting Kernel... → RC0.
- boot 후 05ac:8600 Apple T2 Controller, usbmux 000000000000, iproxy 2222 44 여전히
  usbmuxd "Connection refused" (SSH 없음), ideviceinfo lockdownd Mux error -8.
- 다음 가설: `-k Pongo.bin` (HoolockLinux PongoOS 2.6.3 override) 대신 palera1n 내장 default Pongo 로.
- 참고: iBridge2,14 (BDID 0x3A = MacBookPro16,1) ipsw.me signé: 8.3(2024-01)~11.0 만 signed.
  bridgeOS 5.x 등 checkra1n 지원 세대는 unsigned → APTicket 없이 downgrade 불가.

## 실행 31 — 성공!! rootful -f + palera1n 내장 default PongoOS → SSH root (21:09)

- `palera1n -f -v` (-k override 없이 기본 PongoOS) + cold DFU:
  Checkmate → download mode → PongoOS → fuse lock / sep auto / kpf modload (30850B) →
  palera1n_flags 0x1 → ramdisk 54688B → ramdisk 2097152 → overlay 3331805B → xargs → bootx
  → Booting Kernel... → RC0.
- boot 후 05ac:8600, usbmux `000000000000`; iproxy 2222 44 → **SSH-2.0-dropbear_2022.83 배너**.
- `ssh root@127.0.0.1 -p 2222` (password alpine) → **uid=0(root)**.
  uname: Darwin localhost 25.6.0 ... RELEASE_ARM64_T8010 iBridge2,14.
  SystemVersion: bridgeOS **11.0**.
- 즉 SSH 가 안 떴던 원인은 rootless(-l) 와 `-k Pongo.bin`(HoolockLinux PongoOS override).
  → bridgeOS 는 rootful(-f)만, 그리고 default PongoOS 를 사용해야 했다.
- SSH 확보 후 확인: /private/var/mobile/Library/mad/activation_records (비어 있음),
  mobileactivationd = not running, /usr/libexec/mobileactivationd (773536B) 존재.

## 실행 32 — HA CTIVATION 성공: mobileactivationd `should_hactivate` 패치 (21:14)

- SSH root (alpine), bridgeOS 11.0, iBridge2,14.
- /usr/libexec/mobileactivationd (arm64, 773536B) → host 으로 복사 (/tmp/mobileactivationd_110).
- symbol `-[DeviceType should_hactivate]` @0x10000f688:
      ldrb w0, [x0, #0x14]   (00 50 40 39)  ;  ret
  → patch `mov w0, #1` (20 00 80 52) at file offset 0xf688.
- `mount -uw /` (sealed read-only → rw ok). backup `/usr/libexec/mobileactivationd.orig`.
  `ldid -e` → /tmp/mad.ent (2980B); scp patched `/usr/libexec/mobileactivationd.new`;
  `ldid -S/tmp/mad.ent ...new` (759552B), swap → /usr/libexec/mobileactivationd;
  `launchctl kickstart -k system/com.apple.mobileactivationd` → state running.
- mobileactivationd.log:
  - 이전: `dealwith_activation: Activation State: Unactivated`
  - 12:14:57: `Hactivation is enabled, short circuiting activation state to Activated.`
  - 12:14:57: `Activation State: Activated`
- `launchctl reboot userspace` 후 SSH 재확인: 패치 파일 유지(759552B), kickstart 시 running,
  로그에 Activation State Activated.
