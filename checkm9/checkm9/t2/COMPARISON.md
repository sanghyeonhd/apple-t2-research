# checkm8 디컴파일 코드 ↔ checkm9 T2 이식 — 보강 비교

비교 기준은 `full-decomp/c/MAIN.c` 를 상태그래프로 복원한
`crypto-bypass-analysis/evidence/state-graphs.json` (4 함수)과
`crypto-bypass-analysis/README.md` 의 G-절차다.
앱 쪽은 checkm8-real 의 0x7ff/gaster 계열과 같은 이름·상수의 헬퍼를 쓴다.

## 1. 앱의 checkm8 흐름 (디컴파일에서 복원)

`_gaster_checkm8 @ 0x100370730` (상태 12개, 144 instructions):

```
init_usb_handle(handle, 0x05ac, 0x4141)      ; 0x1003708d3 블록
wait_usb_handle(handle, checkm8_check_usb_device, &pwned)
return pwned & 1
```

- `_init_usb_handle @ 0x1003709b0`: vid/pid 저장 + device=NULL.
- `_wait_usb_handle @ 0x100370c80`: IOKit 열거 (IOServiceMatching/IOServiceGetMatchingServices,
  IOCreatePlugInInterfaceForService, IOIteratorNext, CFUUID*, `_cf_dictionary_set_int16`)과
  `_open_usb_device`, `_query_usb_interface`, `_get_usb_serial_number`, `_sleep_ms`,
  `_USBControlTransfer`, `_USBBulkUpload`, `_send_usb_control_request` 를 사용하는 폴링 루프
  (상태 231개, 5,462 instructions). `usb_timeout` 만큼 sleep 하며 USB 설명자를 반복 조회.
- `_checkm8_check_usb_device @ 0x100376e80` (상태 56개): serial descriptor를 읽어
  (`_get_usb_serial_number` → `_USBControlTransfer` → `_USBBulkUpload` → `_sleep_ms` →
  `_strstr`) CPID/SRTG 를 판별하는 콜백.
- 앱에서 `0x4141` 상수는 이 두 함수(0x1003708d3/0x100370967/0x100373c62/0x10037682f)에만
  나온다. 즉 checkm8 이후 **PongoOS(05ac:4141)** 를 기다리는 단계가 앱 흐름에 있다.

## 2. checkm9 이식본과의 대조

| 항목 | 앱 디컴파일 | checkm9/t2 (1차) | 이번 보강 |
|---|---|---|---|
| exploit | `_gaster_checkm8` + gaster 헬퍼 | `checkm8.exploit()` (ipwndfu8012 포트) | 유지 |
| USB 핸들 상수 | 0x05ac / 0x4141 (PongoOS) | DFU 05ac:1227만 | `flow.wait_for_pongo()` / `dfu.wait_for_device()` 추가, `checkm9 t2 pongo` |
| wait 루프 | `_wait_usb_handle` 폴링 + sleep, 콜백 `checkm8_check_usb_device` | 없음 (1회 acquire) | `dfu.wait_for_device` 폴링; `pwn` 후 pwned serial 재확인 |
| serial 판별 | `_checkm8_check_usb_device` (CPID/SRTG) | `'CPID:8012' in serial` | `flow.parse_serial()` 로 CPID/SRTG/ECID 필드화 (status 결과에 노출) |
| DFU IOKit 계층 | IOKit (`IOService*`, `IOUSBDeviceInterface`) | pyusb/libusb1 | 동일 기능의 libusb 경로. IOKit 포팅은 안 함 |
| image4 서명 패치 | (앱쪽 직접 근거 없음 — 공개 nop_image4 경로) | `sigcheck.patch_image4()` | read-back 검증 유지, `ensure_sigcheck()` 재시도 추가 |
| 흐름 강제성 | `_gaster_checkm8` 반환 bool 이면 끝 | `run` = pwn → sigcheck 1회 | `run`/`force`: **매번 sigcheck 를 쓰고 read-back 검증**, 실패 시 전체 재시도 |

### 상수 교차 확인

gaster T8012 항목 (`gaster.c`) 과 ipwndfu8012 T8012 상수는 서로 맞는다:
`nop_gadget 0x100008DB8`, `gUSBSerialNumber 0x180003AF8`,
`usb_core_do_transfer 0x10000BD20`, `handle_interface_request 0x10000BFFC` 등.
checkm9 의 `checkm8.payload(0x8012)` 2336바이트값과 `exploit_config` 의
overwrite_offset 0x540 / hole 6 / leak 1 은 이 포트에 그대로 있다
(tests/test_t2_bypass.py).

## 3. 이번에 보강한 "무조건 적용" 동작

- `flow.run(attempts=3, force=False)` — 강제 경로.
  1) `pwn()` (pwned 가 아니면 checkm8.exploit()),
  2) `ensure_sigcheck()` 가 **매번** 0x17A0019E4 에 8바이트 패치를 쓰고,
  3) 다시 읽어 `1f2003d5190080d2` 와 같은지 검증. 불일치/예외면 `attempts` 회까지
     전체 흐름을 다시 시도하고, 그래도 실패면 T2Error 를 던진다. 조용한 skip 없음.
- `ensure_sigcheck()` 는 이전 승인 상태를 신뢰하지 않고 매 호출마다 새로 쓴다.
- `checkm9 t2 run` = 같은 강제 경로. `checkm9 t2 force` = 같은 동작의 alias.
- `--attempts N` 으로 재시도 횟수 조정, `--force` 로 이미 PWND 상태에서도 exploit 호출 강제.
- `pwn()` 뒤 pwned serial 재확인, `run` 이 끝나면 `post_serial` 로 USB 재열거 상태를 기록.
- 실패 시에도 결과를 성공처럼 반환하지 않는다 (T2Error → CLI exit 2).

## 4. 여전히 앱과 다른/안 옮긴 것

- IOKit 쪽 세부: `_query_usb_interface`/`IOCreatePlugInInterfaceForService` 대신 pyusb.
  기능은 libusb로 동등하나 기기별 IOKit 코드 경로는 미이식.
- 앱의 PongoOS 이후 흐름(PongoOS payload 업로드, iBoot 단계)은 디컴파일에서 확정하지
  못했다. `wait_for_pongo` 는 "나타날 때까지 기다리는" 관찰만 한다.
- t8012-DTS 의 `img4.py`/`odts.py` 잔여 단계(IPSW, tsschecker, img4tool 서명,
  iBoot64Patcher, ramdisk 전송)는 아직 별도.
- 실제 T2 장치에서 시도는 했다(2026-12-19, 여러 구현). 아직 PWND 성공은 없다 — `reports/dfu-test-20261219/REPORT.md`.
