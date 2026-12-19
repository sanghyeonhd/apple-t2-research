# 디컴파일된 Checkm8.info 6.0 — 핵심 우회 코드 재검토 (2026-12-19)

대상: `full-decomp/inputs/MAIN` (Ghidra 12.2 + `crypto-bypass-analysis` 상태그래프)
정적 분석만 수행 (실행·기기 접촉 없음).

## 확인한 흐름
- `_init` @0x100360e30 .. 0x100370730 (133 states, 14,712 insns)
  - 이 함수에서 직접 호출되는 비-Hikari 대상은 `dlopen`/`dlsym`/objc 도우미, 그리고
    **0x100369442의 `_gaster_checkm8`** 뿐 (`_init` end 까지 다른 기능 호출 없음).
    `_gaster_checkm8` 반환값(bool)을 저장하고 `_init` 이 반환한다.
- `_gaster_checkm8` @0x100370730 (12 states):
  ```
  _init_usb_handle(handle, 0x5ac, 0x4141)      ; 0x4141 = PongoOS PID
  _wait_usb_handle(handle, _checkm8_check_usb_device, &pwned)
  return pwned & 1
  ```
  → 앱은 checkm8 뒤의 성공 판정을 **PWND DFU serial 이 아니라 PongoOS(05ac:4141) 열거**로 본다.
  (gaster main 은 DFU 0x1227 에서 serial PWND 를 본다.)
- `_checkm8_check_usb_device` @0x100376e80 (56 states): `_get_usb_serial_number`,
  `_USBControlTransfer`, `_USBBulkUpload`, `_sleep_ms`, `_strstr`×2.
  `strstr(serial, <str@0x1005f651f>)` 인자 문자열은 Hikari 암호화 상태 (75바이트, 미복호화).
- `doJail` (63 states, 13,793 insns): dlsym 91회/dlopen 85회 — 평탄화+문자열 암호화;
  checkm8 스테이지와 직접 연계되는 상수·콜 없음. `runJailProcess` (24 states)도 동일 계열.
- **T2 checkm8 상수 없음**: `0x100008DB8`, `0x18001C000`, `0x100004854`, `0x10000BD20`,
  `0x180008B08`, `0x180003AF8`, `0x10000B1CC`, `0x18000082A` 의 리터럴/8바이트 패턴이
  MAIN 바이너리에 0회 → 앱은 T2 전용 checkm8 payload를 내장하지 않는다.
  (우리 checkm9 T2 payload 는 OSS 에서 온 것.)
- 긴 base64 페이로드 없음: 200자 이상 base64 패턴 1건은 256자의 비-페이로드.
- `boot.raw` (2,097,168 B, H=4.43) / `bootNew.raw` (11,612,176 B, H=7.88):
  첫 16바이트 블록(838db91b3c00b96a9446024043bf3cc3)이 대량 반복 — 포맷 미상,
  IM4P/ PongoOS 시그니처 없음. 복호화·채택하지 않음.

## 가져온 개선
- 앱의 성공 기준(체크m8 후 **PongoOS 0x4141 대기**)을 오케스트레이터에 반영:
  `wait_after_success_hint(20.0)` 추가 — 스텝 로그가 `Checkmate`/`Exploit succeeded` 인데
  USB 상태가 아직 DFU 면 20초 폴링해 PWND/PONGO 로 늦게 올라오는지 확인.
  (`t2_session_orchestrator.py` main loop)
- 이외에 앱에서 새로 얻을 만한 checkm8 단계/상수는 없음 — 앱은 gaster 를 호출하는 얇은
  래퍼 수준이고(T2 스테이지 코드 없음), 나머지는 문자열 암호화로 가려져 있다.

## 한계
- `_strstr` 인자 문자열(0x1005f651f) 복호화 실패 — 무슨 serial substring 을 보는지 미확인.
- `doJail`/`runJailProcess`의 dlsym 이름은 문자열 암호화로 미복원.
