# T2 성공 파이프라인 전수 코드 감사 (2026-12-19)

## 범위
`checkm9/t2/*` (checkm8.py, dfu.py, usbexec.py, device_platform.py, flow.py, sigcheck.py,
t8012_heap_fix.py, local.py, cli.py), `t2_session_orchestrator.py`, `tests/test_t2_*`,
`gaster-build` 패치(t2fix), `achilles-build/retry_until_pwned.py`, `macvdmtool-src` 패치.

## 검증한 것
1. **upstream 대조**: t8012-DTS ipwndfu8012 의 checkm8.py/dfu.py/usbexec.py/device_platform.py 를
   lib2to3 로 py3 변환 후 우리 포트와 diff.
   - T2 상수 블록(`constants_usb_t8012`, `constants_checkm8_t8012`, func_gadget, write_ttbr0,
     tlbi, handle_interface_request, callbacks …)은 upstream 과 **동일**.
   - 차이는 Python3(bytes, `//`), 자산 경로, libusb backend 탐색, `_acquire_dfu`,
     cancel rc 반환, async timeout env, payload variant 분기 뿐.
2. **assets**: `checkm9/t2/assets/bin/*.bin` 6개 모두 upstream 과 byte-identical (cmp).
3. **device_platform** t8012 entry(cpid 0x8012, cprv 0x10, scep 0x01, arch arm64,
   srtg iBoot-3401.0.0.1.16) upstream 과 동일.
4. **sigcheck**: 0x17A0019E4 / `1f2003d5190080d2` = nop_image4.py 와 일치.
5. **heap fix** 상수: t8012_heap_fix.py upstream 그대로.
6. **protocol**: `tests/test_t2_protocol_compat.py` — EXEC/DONE/MEMC magic 과
   memcpy(0x10/0x18/0x20)/exec(func 0x8, x0..x7 0x10) 레이아웃이 gaster payload 와 일치.
7. **state machine**: virtual DFU 5 케이스, 200k state simulation (ladder 76.3% prior estimate).
8. 전체 테스트 **81개 OK**.

## 이번 감사에서 추가로 고친 것
| 발견 | 조치 |
|---|---|
| flow.run 의 재시도가 매번 같은 async cancel timeout(0.0001ms)만 사용 | `flow.run` 이 `CHECKM9_T2_ASYNC_TIMEOUT_MS` 를 **'0.0001','0.01','0.1','0.5','1.0'** 로 sweep (사용자가 env 로 고정하면 그 값 존중). gaster SETUP 은 ms 단위 timeout 을 쓴다는 점에서 착안. 실패 후 env 복원. |
| ladder 가 1회 끝나면 DFU 가 살아있어도 종료 | `t2_session_orchestrator.py --cycles N` (0=DFU 유지하는 동안 반복) 추가 |
| protocol compat test 가 checkm8-oss 경로만 봐서 repo 에서 2개 skip | reference/0x7ff-gaster fallback 경로 추가 → 0 skip |
| async sweep 테스트 없음 | `test_run_sweeps_async_timeout` 추가 (81개) |

## 한계 (정직하게)
- **확률 100% 는 보장할 수 없다.** checkm8 은 타이밍 의존적이고, 우리는 아직 PWND 성공을
  한 번도 못 봤다 (성공률 데이터 0). 아래 sweep/cycles 는 “성공 확률이 0 이 아니면 시도를
  늘려 1에 수렴시키는” 장치일 뿐, p>0 자체를 실증하지 못했다.
- 실제 T2 하드웨어에서의 검증은 DFU 재진입 후에만 가능.
- 남은 blocker: gaster-family post-PATCH PWND 미확인, ipwndfu8012 cancel rc=-4.
