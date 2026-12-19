# checkm9.t2 — checkm8-real T2(T8012) 우회 코드 이식

`checkm8-real/t8012-DTS/resources/ipwndfu8012` 의 T2(CPID 0x8012) checkm8 경로와
`nop_image4.py`(image4 서명 검사 패치)를 checkm9 안으로 가져왔다. 1차 범위는
**DFU → checkm8 pwn → image4 서명 검사 우회 패치** 까지다.

## 출처

| checkm9 파일 | checkm8-real 원본 |
|---|---|
| `checkm8.py` | `t8012-DTS/resources/ipwndfu8012/checkm8.py` |
| `usbexec.py` | `t8012-DTS/resources/ipwndfu8012/usbexec.py` |
| `dfu.py` | `t8012-DTS/resources/ipwndfu8012/dfu.py` |
| `device_platform.py` | `t8012-DTS/resources/ipwndfu8012/device_platform.py` (원문 그대로) |
| `t8012_heap_fix.py` | `t8012-DTS/resources/ipwndfu8012/t8012_heap_fix.py` (import만 상대경로) |
| `sigcheck.py` | `t8012-DTS/resources/ipwndfu8012/nop_image4.py` (함수화) |
| `flow.py` | `t8012-DTS/resources/pwn.py`·`odts.py` 의 T2 순서를 오케스트레이션 |
| `assets/bin/*.bin` | `ipwndfu8012/bin/*.bin` (바이트 동일) |

원본은 Python 2 문법이다. `2to3` 로 문법만 바꾸고, 아래를 수동으로 고쳤다.

## 포팅 변경(원본과 다른 부분)

- Python 3 바이트: USB 송수신·구조체·magic 상수를 `str` → `bytes` 로 바꿨다.
  (`EXEC_MAGIC = b'execexec'[::-1]` 등)
- Python 3 정수 나눗셈: `asm_arm64_branch` 의 `/ 4` → `// 4`.
- `libusbfinder`(구 macOS libusb bottle 다운로더) 의존 제거. pyusb 1.2 의 libusb1
  백엔드를 쓰고 `/usr/local/lib/libusb-1.0.dylib` 등 일반 경로를 알아서 찾는다.
- pyusb 1.2 는 `ctrl_transfer` 가 array 를 반환하므로 `.tostring()` → `.tobytes()`.
- 셸코드 경로: `bin/<name>.bin` → 패키지 `assets/bin/<name>.bin`.
- `nop_image4.py` 의 `base = 0x17a000000 - 0x100000000` 계산을 상수로 정리:
  **패치 주소 0x17A0019E4**, **패치 바이트 `1f2003d5190080d2`** (`nop; mov x25,#0`).
- `sigcheck.patch_image4()` 는 쓰기 전 8바이트를 읽어 결과에 남기고 쓰기 후
  다시 읽어 검증한다. pwned DFU(`PWND:[`)가 아니면 실행하지 않는다.
- `flow.py`: pwned DFU 가 아니면 `checkm8.exploit()` 실행 → 후에 pwned 재확인 →
  `sigcheck.patch_image4()` 순서. 원본 `odts.py` 의 T2 순서와 같다.
- CLI: `checkm9 t2 status|pwn|sigcheck|run`.

## 사용

```sh
cd checkm9
.venv/bin/python -m checkm9 t2 status     # 읽기 전용 상태 확인 (실행 없음)
.venv/bin/python -m checkm9 t2 pwn        # checkm8 T8012 exploit
.venv/bin/python -m checkm9 t2 sigcheck   # image4 서명 검사 패치
.venv/bin/python -m checkm9 t2 run        # [강제] pwn + sigcheck, read-back 검증·재시도
.venv/bin/python -m checkm9 t2 force      # run 과 동일한 강제 적용
.venv/bin/python -m checkm9 t2 pongo      # PongoOS(05ac:4141) 대기 (읽기 전용)
.venv/bin/python -m checkm9 t2 local      # 현재 Mac 로컬 T2/iBridge 연결성 점검 (읽기 전용)
```

`t2 run` / `t2 force` 는 강제 적용 경로다. 매 실행마다 image4 패치를 새로 쓰고 read-back 으로
검증하며, 실패하면 전체를 최대 3회(`--attempts`) 재시도한다. 조용히 건너뛰는 경로는 없다.
디컴파일된 앱의 `_wait_usb_handle(0x5ac, 0x4141)` 단계에 대응하는 `wait_for_pongo` 와
상수·함수 대조는 [COMPARISON.md](COMPARISON.md)에 정리했다.

`t2` 명령은 `pyusb` 가 필요하다: `pip install pyusb` (pyproject 의 `[bypass]` extras).
기본 `scan`/`logs`/`report`/`sources` 진단은 이 모듈을 import 하지 않는다.

## 검증 (2026-12-19 갱신 — 현재 상태 반영)

- 테스트 **81개** 통과: `test_t2_bypass.py` 24 / `test_t2_virtual_dfu.py` 5 /
  `test_t2_protocol_compat.py` 3 / 기존 진단·서명 49.
- payload 0x8012 빌드(2336 bytes), 패치 주소/바이트, serial 파싱, pwn 상태전이, sigcheck read-back.
- `t2_session_orchestrator.py` end-to-end 가상 DFU 하네스 (`tests/test_t2_virtual_dfu.py`, 5 케이스).
- usbexec ↔ gaster `handle_checkm8_request` 프로토콜 정적 비교 (`tests/test_t2_protocol_compat.py`).
- 로컬 T2: `reports/local-t2-connectivity/REPORT.md` — firmware 23P3120(=bridgeOS 10.3), DFU 없음
  (정상 macOS 부팅, target iBoot-3401.0.0.1.16 과 다른 firmware라 config 불일치).
- **실제 T2 장치 시도 기록: `reports/dfu-test-20261219/REPORT.md` — 아직 PWND 성공 없음.**

## 실제 T2 시도 결과 요약

- gaster main / t2fix / good commit: PATCH 단계까지 `ret: true` / success log,
  그러나 재열거된 `05ac:1227` serial 에 `PWND` 없음. (gaster issue #53: T2 PATCH 후 hang;
  t2fix 로 hang 은 회피하지만 loop 만 반복)
- ipwndfu8012 포트: async 0x800 단계에서 `libusb_cancel_transfer rc=-4 (NO_DEVICE)`.
- checkra1n 0.12.4: `Checkmate!` 후 bootstrap 대기 loop → error -31. 0.11.0: SIGSEGV.
- Achilles: `Exploit succeeded.` 15회 → 전부 DFU 1227, PWND 없음.
- 아직 실기 미시도: palera1n 2.4 T2 PongoOS, svc64 원조 T2 payload variant.

## 오케스트레이터

`checkm9/t2_session_orchestrator.py` (checkm9 루트) — 상태 분류 + 우선순위 ladder.
`python3 t2_session_orchestrator.py --probe` (read-only), 뒤에 그냥 실행.
- 상태: PWND → heap-fix + sigcheck / PONGO → 성공 / DFU → 다음 방법 /
  IBRIDGE(05ac:8600)·ABSENT → 수동 재진입.
- ladder: palera1n → achilles → svc64_original → gaster_good → t2fix → checkra1n → gaster_main.

## 확인된 변경

- `t8012_heap_fix.fix_heap()` 을 `flow.run` 에 연결 (pwn 후, sigcheck 전).
- T2 payload variant: `CHECKM9_T2_PAYLOAD_VARIANT=original` (svc64 원조: disable_wxn + `+0x2000000`).
- 후처리 timeout / SystemExit/AssertionError catch 등: `reports/dfu-test-20261219/CODE_REVIEW.md`.

## 아직 남은 것

- `t8012-DTS/resources/img4.py` 와 `odts.py` 나머지 단계 (IPSW unzip, tsschecker, img4tool,
  iBoot64Patcher, devicetree, kernel, ramdisk 전송) 미이식.
- `ipwndfu8012/ipwndfu` CLI 대신 `checkm8.exploit()` 만 사용한다.
- 근본 blocker: checkm8 payload 실행 후 PWND serial 미확인 (`reports/dfu-test-20261219/BLOCKER_RESEARCH.md`).
