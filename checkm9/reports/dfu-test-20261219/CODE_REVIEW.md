# 코드 리뷰 — 성공 파이프라인 보강 (2026-12-19)

## 점검 범위
- checkm9/t2/{checkm8.py, flow.py, sigcheck.py, usbexec.py, t8012_heap_fix.py, dfu.py}
- checkm9/t2_session_orchestrator.py
- checkm9/tests/test_t2_*.py

## 이번에 고친 것
| # | 문제 | 조치 |
|---|---|---|
| 1 | `flow.run` 의 재시도 루프가 `T2Error/RuntimeError/OSError` 만 catch.
  `checkm8.exploit()` 은 실패시 `sys.exit(1)`, `exploit_config()` 도 sys.exit → **SystemExit 이라 재시도가 안 됨**.
  assert 실패도 밖으로 샘. | run()/ensure_sigcheck() except 에 `AssertionError, SystemExit` 추가.
  `test_run_retries_after_systemexit_from_exploit` 추가. |
| 2 | `_acquire_dfu(timeout=5.0)` — usb_reset 직후 DFU 재열거가 5초 안에 안 되면
  `No Apple DFU device 0x1227 (timeout 5.0s)` 로 실패 (로그에 다수). | 기본 timeout 10.0s 로 증가. |
| 3 | 오케스트레이터 `step_achilles` 가 LOG_DIR 없이 로그 write (첫 실행 시 FileNotFoundError). | main() 시작에 `LOG_DIR.mkdir(parents=True, exist_ok=True)` 추가. |
| 4 | svc64 스텝이 `--attempts 1` → 한 번 실패하면 바로 다음 방법으로. | `--attempts 3` / timeout 180s. |
| 5 | 실행 전 산출물가 확인 없음 | `preflight()` 추가 — palera1n/Pongo.bin/achilles retry/gaster 3종/checkra1n/checkm8.py 존재 확인. 현재 "ok". |

테스트: **77 OK** (기존 76 + SystemExit retry 1개).
변경 파일: checkm9/t2/flow.py, checkm9/t2/checkm8.py, t2_session_orchestrator.py, tests/test_t2_bypass.py

## 남은 보강 후보 (미적용)
- `libusb1_async_ctrl_transfer` 의 cancel rc=-4 (5/5) — 아직 원인 미해결. Python overhead
  (argtypes 셋업/time.time loop) 를 줄이는 최적화는 미시도.
- gaster-family "Exploit succeeded" but no PWND — upstream open issue; 우리 코드로 못 고침.
- gaster/Achilles 로 PWND 에 도달한 뒤 usbexec 프로토콜 호환성 미검증
  (flow 는 ipwndfu usbexec 를 가정).
- svc64 원조 variant / palera1n 은 아직 실기 미시험.
- sigcheck 후 `_serial_or_none(timeout=5.0)` 은 약간 짧을 수 있음.

## 2차 보강 (남은 후보 모두)
1. **async cancel fast path** (`checkm9/t2/checkm8.py`)
   - `libusb_cancel_transfer.argtypes` 를 submit→cancel 사이에서 매번 지정하던 것을 최초 1회로 이동.
   - timeout < 1 ms 일 때 busy-wait(시간 체크) 를 통째로 건너뜀 (원래 while 조건이 항상 false).
   - `CHECKM9_T2_ASYNC_TIMEOUT_MS` env 로 timeout 을 바꿔 future sweep 가능 (기본 0.0001).
   - `rc != 0` 은 여전히 failure → flow.run 재시도.
2. **gaster '성공 로그인데 PWND 없음' 감지**
   - orchestrator: step 뒤 state 가 DFU 인데 로그에 Checkmate / Exploit succeeded 가 있으면
     `WARNING: ... reported success but USB serial has NO PWND -> treat as failed`.
3. **usbexec ↔ gaster payload 호환성 검증**
   - 새 `tests/test_t2_protocol_compat.py`: EXEC/DONE/MEMC magic == gaster.c 값,
     memcpy 구조체 offsets (0x10/0x18/0x20) 및 exec 인자 layout (func@0x8, x0..x7@0x10) 이
     payload_handle_checkm8_request.S 와 일치함을 고정. 80 tests OK.
4. **palera1n / svc64 원조 실기 미시험** — 대신
   - palera1n CLI dry-run (장치 없이 `-l -p -k Pongo.bin`): 정상 기동, "Waiting for devices" 확인.
   - svc64 variant 는 unit test 로 payload 차이 고정.
5. sigcheck 후 serial 재읽기 timeout 5.0s → **10.0s**.
