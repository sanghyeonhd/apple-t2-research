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
cd /Users/deniallee/Desktop/reverse/checkm9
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

## 검증

- `tests/test_t2_bypass.py` 10개: payload 0x8012 빌드(2336바이트), 패치 주소/바이트,
  serial 파싱, pwn 상태 전이/중복 skip, sigcheck 쓰기·읽기검증·pwned 검사.
- `tests/test_t2_bypass.py` 20개(전체 69개) 통과.
- 로컬 T2 실험: `reports/local-t2-connectivity/REPORT.md` — MacBookPro15,1 의 Apple T2 보안 칩 확인(펌웨어 23P3120), 내부 T2 Controller 05ac:8233 on T2Bus, DFU 0x1227/PongoOS 0x4141 없음(정상 부팅).
- 강제 경로 `flow.run(attempts=3)` / `flow.ensure_sigcheck()`: 재시도·검증·실패 시 예외.
- 실제 T2 장치에 대한 실행 검증은 아직 하지 않았다.
- compare: `checkm8.payload(0x8012)` 로 원본과 같은 상수로 T8012 2336바이트 payload생성.

## 아직 안 한 부분 (같은 원본에서 이어붙일 것)

- `t8012-DTS/resources/img4.py` (약 47KB) 와 `odts.py` 의 나머지 단계:
  IPSW unzip, BuildManifest, tsschecker(shsh), img4tool 로 서명/컨테이너 생성,
  iBSS/iBEC iBoot64Patcher 패치, devicetree, kernel, ramdisk 전송(`sendImages`).
- 그 단계가 쓰는 바이너리/자료: `resources/bin/`(img4tool, tsschecker, iBoot64Patcher,
  kairos, ibootim …), `018-75901-013.dmg`, `kernel2.im4p`, `shsh.shsh`, `IM4M`,
  `StagedFiles/`, `iBridge2,5.json`, `device_map.txt`. 아직 checkm9에 복사하지 않았다.
- `t8012_heap_fix.fix_heap()` 은 이식만 했고 flow에 연결하지 않았다.
- `ipwndfu8012/ipwndfu` (CLI) 대신 `checkm8.exploit()` 만 사용한다.
