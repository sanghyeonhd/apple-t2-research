# checkm8 서명 검증·암호 보호 우회 흐름 복원 분석

대상: `Checkm8.info [iCloud Bypass MacOS T2].app` 6.0 (x86_64 macOS 호스트)의 Mach-O 14개
기준 분석. 기존 `full-decomp/` 산출물과 `checkm8-real/`, `checkm8-oss/`의 공개 코드를 대조했다.
**정적 분석만 수행했고 대상 앱·기기·서버는 실행하지 않았다.**

## 0. 한 줄 결론

Ghidra가 만든 "전체 디컴파일"의 상당 부분은 **Hikari LLVM 난독화(제어흐름 평탄화) 때문에 함수
앞부분만 있는 가짜 C**였다. 그 상태 머신을 원래 값으로 풀어 `_gaster_checkm8 → _init_usb_handle →
_wait_usb_handle → _checkm8_check_usb_device` 경로를 복원했다. 이 경로는 Apple USB VID
`0x05ac` 와 **PongoOS의 PID `0x4141`**을 기다리는 checkm8 부트 흐름이며, 서명 검증이 아니라
SecureROM 익스플로이트 직후 PongoOS로 넘겨받는 단계에 해당한다. 공개 OSS에서 서명 검증
(IMG4 `sigcheck`)을 우회하는 처리는 이 다음 단계(`nop_image4.py` 계열의 부트 이미지 패치)에 있다.

## 1. 왜 기존 "전체 디컴파일"이 부족했나

`full-decomp/summary.json` 기준 Ghidra 식별 함수는 32,570개이고 모두 "디컴파일 성공"으로
집계됐다. 그러나 예를 들어 `_gaster_checkm8`의 Ghidra C 는 다음이 전부다.

```c
void _gaster_checkm8(void) {
  /* WARNING: Could not recover jumptable ... Too many branches */
  /* WARNING: Treating indirect jump as call */
  (*(code *)PTR_LAB_1005f6ac0)();
  return;
}
```

실제 함수는 `0x100370730` 부터 다음 함수 `0x1003709b0` 앞까지 **144개 instruction**이 있다.
Ghidra 본문은 28바이트에서 끊겼다. 원인은 **Hikari LLVM obfuscator의 Control Flow Flattening**이다.

```
10037073c  mov dword ptr [rbp-4], 0xe16d4625      ; 상태 변수 초기값
100370743  mov rax, [rip+0x286376]                ; 0x1005f6ac0 → 0x10037074c
10037074a  jmp rax                                ; Ghidra가 "indirect call"로 포기한 지점
10037074c  mov eax, [rbp-4]                       ; dispatcher 시작
100370752  sub eax, 0x97c4c44a ; je 0x10037094c   ; 비교 사슬 = switch(state)
...
10037083c  mov dword ptr [rbp-4], 0x48e15049      ; case 블록: 다음 상태 저장
10037084c  ...
```

- MAIN: `Could not recover jumptable ... Too many branches` 경고를 가진 함수 **705개**
- 전체 14개 파일 합계: 같은 표식 **2,767개** (요약 `warningCategories` 기준)
- MAIN의 `_HikariFunctionWrapper*` 함수 수: **7,202개**, F01: **3,706개**
- 문자열 암호화: `__mod_init_func`(0x10057c8c8)에 `_HikariGlobalStringDecryption` 두 개가
  등재 (`0x100319700`, `0x10035f250`), 세 번째는 OpenSSL 초기화.

따라서 "32,570개 전부 디컴파일됨"은 "Ghidra가 각 함수에서 식별한 본문을 C로 반환"이라는
뜻일 뿐, **평탄화된 함수의 후반부는 C에 없었다**. 이번 작업은 그 누락된 상태 머신을 복원했다.

## 2. 복원한 checkm8 진입 경로

`_init`의 평탄화된 시작 블록(0x100360e30..0x100370730, 0xf900 바이트)에서
`0x100369442: callq _gaster_checkm8`, 바로 뒤에 반환값(bool)을 저장하는 코드가 있다.

### `_gaster_checkm8` — 복원한 의미

```c
/* 진입 0x100370730, 상태 시작값 0xe16d4625, 상태 12개, 144 instructions */
bool _gaster_checkm8(usb_handle_t *handle)
{
    init_usb_handle(handle, 0x05ac, 0x4141);          /* 0x1003708d3 블록 */
    bool pwned;                                        /* [rbp-0x18] */
    wait_usb_handle(handle, checkm8_check_usb_device, &pwned);
    return pwned & 1;
}
```

- 근거 블록 `0x1003708d3`: `movq (%rax),%rdi; movl $0x5ac,%esi; movl $0x4141,%edx;
  callq _init_usb_handle` → `leaq _checkm8_check_usb_device(%rip),%rsi; callq _wait_usb_handle`.
- 반환 직전 `0x100370900`: `movb -0x18(%rbp),%al; andb $1,%al; ... ret`.
- 상태 순서(초기값부터): `0xe16d4625 → 0x48e15049 → 0xef9873d3 → 0xa044db24 → 0x40fef1 →
  0x673d21b → 0x86e697a → 0x4fdc69b → 0xbbd259aa → ret`.
- 평탄화기가 만든 죽은/대안 경로(0x97c4c44a, 0xf289d946 등)의 경우에도
  `_HikariFunctionWrapper.468 → .467 → _wait_usb_handle` 로 같은 대상에 도달한다(아래 4절).
- 인자 `0x05ac` = Apple Vendor ID, `0x4141` = **PongoOS USB product ID** (공개 palera1n/
  checkra1n 정의). 즉 이 함수는 폰의 DFU 를 넘어 **PongoOS로 enumerate된 device**를 기다린다.

### 이어지는 헬퍼 (같은 평탄화 방식)

| 함수 | entry | Ghidra 본문 | 실제 평탄화 범위 | instruction | 상태 수 |
|---|---|---:|---:|---:|---:|
| `_gaster_checkm8` | 0x100370730 | 28 B | ~0x1003709b0 | 144 | 12 |
| `_init_usb_handle` | 0x1003709b0 | 42 B | 0x100370c80 | 165 | 12 |
| `_wait_usb_handle` | 0x100370c80 | 63 B | 0x100376e80 | 5,462 | 231 |
| `_checkm8_check_usb_device` | 0x100376e80 | 38 B | 0x100378a40 | 1,536 | 56 |
| `_open_usb_device` | 0x100379560 | 40 B | — | — | — |
| `_close_usb_device` | 0x10037a8e0 | 28 B | — | — | — |
| `_sleep_ms` | 0x10037b030 | 27 B | — | — | — |
| `_query_usb_interface` | 0x10037b250 | 54 B | — | — | — |
| `_get_usb_serial_number` | 0x10037bed0 | 48 B | — | — | — |
| `_USBControlTransfer` | 0x10037d9c0 | 106 B | — | — | — |
| `_USBBulkUpload` | 0x10037e3a0 | 70 B | — | — | — |
| `_send_usb_control_request` | 0x10037e6c0 | 110 B | — | — | — |

`_wait_usb_handle`의 호출 대상에는 `_open_usb_device`, `_close_usb_device`, `_sleep_ms`,
`_USBControlTransfer`, `IOIteratorNext`, `IOCreatePlugInInterfaceForService`, `CFUUID*`,
`_cf_dictionary_set_int16`, dlsym/dlopen 등이 있음을 상태그래프에서 확인했다.
`_checkm8_check_usb_device`는 `_get_usb_serial_number`, `_USBControlTransfer`,
`_USBBulkUpload`, `_sleep_ms`, `_strstr` 를 호출한다 — serial descriptor를 읽어 chip/복구
상태를 판별하는 checkm8 단계다. 함수 이름·역할·인자 상수(0x5ac, 0x4141)는 공개된
`checkm8-oss/01-checkm8-implementations/0x7ff__gaster/gaster.c`의 대응 함수와 일치한다
(예: `#define APPLE_VID 0x5AC`, `DFU_MODE_PID 0x1227` 대신 PongoOS PID 0x4141을 씀).

### 상태 그래프 산출물

`evidence/state-graphs.json` 에 4개 함수의 `state → 기본블록 → 호출 목록 → 다음 상태/ret`
를 모두 기록했다. 예:

```json
{ "name": "_gaster_checkm8", "stateCount": 12, "startState": "0xe16d4625",
  "states": [ {"state":"0x4fdc69b","block":"0x1003708d3",
               "calls":["_init_usb_handle","_wait_usb_handle"],
               "next":["0xbbd259aa"],"returns":false}, ... ] }
```

`scripts/recover_state_graphs.py` 로 재현한다(capstone으로 원본 바이트를 판독만 함).

## 3. 서명 검증 우회와의 관계

**이번에 확인한 것:** 이 앱의 checkm8 코드는 checkm8 SecureROM UAF로 디바이스를 푼 뒤
PongoOS(0x05ac:0x4141)를 읽어들이는 USB 단계를 갖는다. 이 단계가 이른바 "부트 체인의 서명
검증을 통째로 우회하는" 출발점이다.

**공개 자료의 대응 흐름 (checkm8-real/t8012-DTS, 0x7ff/gaster 등):**

1. SecureROM UAF(CVE-2019-8900): DFU endpoint 의 USB 요청 처리에서 해제된 객체를 재사용·
   재할당해 dfu callback 포인터를 덮어쓰고, SecureROM 의 insecure memory 로 셸코드를 옮긴다.
2. 그 셸코드가 BootROM의 patch 지점(예: T8012 `patch_addr 0x100004854`)을 패치해
   `PWND:[checkm8]` serial 을 남기고, 이후 DFU가 unsigned image를 받도록 만든다.
3. T2의 `t8012-DTS/resources/ipwndfu8012/nop_image4.py` 는 이어진 iBSS/iBoot 단계에서
   image_load 호출 자리를 `nop; mov x25,#0` 로 바꿔 "들어오는 모든 image를 raw로" 취급하게
   한다(주소는 그 공개 스크립트의 것). `iBoot64Patcher` 등은 iBSS/iBoot image4 서명 검사
   관련 코드를 패치한다. 이들이 말하는 "signature check bypass"의 실체다.
4. 그 다음 커널 수준의 AMFI·trust cache 패치는 사용하지 않는 실행 흐름에서 다뤄진다.

**확정하지 못한 것:** 앱 MAIN 안에서 위 2~4 단계에 해당하는 `image4`/`sigcheck` 문자열,
함수 이름, T2 주소 상수(`0x100004854`, `0x18001C000` 등)를 찾지 못했다. 이 앱의 문자열은
Hikari 문자열 암호화로 지워져 있고, `Could not recover jumptable` 경고를 가진 2,767개
함수가 평탄화돼 있어, "앱이 어디서 서명 검사 패치를 하는가"는 아직 근거가 부족하다. 본 문서의 2절(복원된 USB 흐름)은 앱
바이트에서 직접 확인한 것이고, 3절 1~4는 공개 OSS 대조에 근거한 설명이다.

## 4. Hikari FunctionWrapper·문자열 암호화 (디컴파일 분석 보조)

- **FunctionWrapper**: `_HikariFunctionWrapper.NNN` 은 8 byte 코드로 다음 wrapper 를 부르고,
  마지막에 실제 import 를 부른다. 예: `_HikariFunctionWrapper.468`(0x10037feb0) →
  `_HikariFunctionWrapper.467`(0x10037fea0) → `_wait_usb_handle`. 이런 체인이 수천 개라
  이름만 보고 호출 대상을 알 수 없다. 상태그래프의 calls 에는 wrapper 이름이 기록돼 있다.
- **문자열 암호화**: 두 `_HikariGlobalStringDecryption` (0x100319700/0x10035f250)을
  unicorn 으로 구체 실행해 각각 15/22 바이트를 복호화했다. 얻은 문자열:
  `v16@?0q8`, `>]l#D#v8@?0` (0x1005d8aa8 부근), `Macbook_Macbook`, `V&zMv8@?0`.
  후자의 두 번째 문자열은 끝만 정상 ObjC block type encoding 처럼 보이고 앞은 깨져 있다 —
  초기 상태값/런타임 상태가 불충분해 완전 복호화에는 추가 조건이 필요한 것으로 보인다.
  dlsym 인자로 쓰이는 수백 개의 문자열(고엔트로피)은 아직 복호화하지 못했다.
- `scripts/emulate_hikari_strings.py`: 위 복호화 재현용 보조 스크립트.

## 5. 이번 산출물과 "수정" 내역

- `recovered/gaster_checkm8.recovered.c` — Ghidra 가 놓친 `_gaster_checkm8`을 상태그래프에서
  복원한 의사코드(컴파일되지 않는 문서용 C).
- `evidence/state-graphs.json` — 4개 함수 상태그래프 원본.
- `evidence/hikari-facts.json` — 주소·개수·상태 수 등 요약 수치.
- `scripts/recover_state_graphs.py` — 상태 그래프 추출.
- `scripts/state_trace.py`, `scripts/emulate_hikari_strings.py` — 분석용 도구.
- 기존 `full-decomp/c/*.c` 는 수정하지 않았다. 이 분석은 읽기 전용이며 원본의 복사본
  `full-decomp/inputs/MAIN` 의 바이트만 읽는다. 대상 앱과 원본은 변경하지 않았다.

### 다음에 이어서 할 일(권고)

1. 남은 705개 MAIN 평탄화 함수에도 같은 상태그래프 복원을 적용해, 서명 패치가 있을 만한
   `_init` 의 후속 블록(0x100369442 이후)·`doJail`/`runJailProcess` 를 길잡이로 삼는다.
2. dlsym 인자의 암호문(예: 0x1005f5c0d) 을 복호화하는 스텁을 찾아 import 이름을 복원한다.
   그러면 "어떤 dlsym 심볼을 쓰는가"로 서명 검증 관련 호출(irecv_*, AMFI, img4 등)을 좁힐 수 있다.
3. 상태그래프를 Z3로 상수 상태 전이를 풀고, `doJail`/`_init` 등 큰 함수는 하위 호출 순서를
   요약해 전체 부트 시퀀스 문서로 확장한다.

## 6. 한계

- decompiler pseudocode 와 상태 복원 결과는 의미 동등성의 증명이 아니다.
- 인자 상수 0x5ac/0x4141과 wrapper 사슬은 확인했지만, `_wait_usb_handle` 내부의 모든 상태
  231개를 줄 단위로 검증하지는 않았다.
- 본 문서의 "서명 검증 우회" 배경(3절 1~3)은 공개 OSS 대조이며 앱에서 직접 본 코드가 아니다.
- 실행·기기 접촉·네트워크 요청 없음.
