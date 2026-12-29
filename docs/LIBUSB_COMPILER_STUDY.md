# libusb 1.0.9 공식 소스의 독립 컴파일 비교

후속 재검증에서 아래 기초 분석의 O0 점프 테이블 복원 실패 2개를 보정했다. 두 결과는 수동 분기 대상 지정을 거쳐 소스와 일치하는 제어 흐름으로 검증됐으며, Ghidra의 수동 보정 표시는 유지했다. 이 문서의 기초 측정값은 그대로 보존한다. 현재 결과는 [점프 테이블 재검증 보고서](/Users/deniallee/Desktop/apple-t2-research/LIBUSB_SWITCH_RECOVERY.md)와 [보정 후 전체 비교표](/Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study/results/function-observations-recovered.csv)를 참조하면 된다.

동일한 공식 소스라도 최적화 설정에 따라 함수 호출이 인라인되고, 분기와 루프의 배치가 달라지며, 디컴파일러가 추정하는 매개변수 개수와 자료형도 달라졌다. 이번 실험에서는 Apple Clang 17의 두 빌드로 7가지 설정을 각각 컴파일했다. 특히 `-Os`에서 두 컴파일러의 인라인 결정이 달랐고, `-O2`와 `-O3`에서는 같은 함수가 각각 매개변수 3개와 4개로 디컴파일됐다.

측정 대상은 공식 libusb 1.0.9의 `core.c`, `descriptor.c`, `os/threads_posix.c`와 이들로 새로 생성한 실험용 파일이다. 반환형, 구조체 포인터, 조건 분기, 루프, 내부 함수 호출의 차이를 보기 위해 대표 함수 8개를 자세히 조사했다. Checkm8, irecovery2 또는 기존 분석 바이너리는 이번 비교에 포함하지 않았다.

복사한 소스 77개와 원본 소스 77개의 해시가 작업 전후 동일했다. 컴파일한 세 소스 파일, 주요 헤더, 버전 파일, 라이선스를 포함한 8개 파일은 공식 저장소의 고정 커밋 `ab9cd5a7be637f7b793987971a706b1d11c27ded`에서 다시 받아 SHA-256이 일치함을 확인했다. [공식 core.c](https://github.com/libusb/libusb/blob/ab9cd5a7be637f7b793987971a706b1d11c27ded/libusb/core.c), [공식 descriptor.c](https://github.com/libusb/libusb/blob/ab9cd5a7be637f7b793987971a706b1d11c27ded/libusb/descriptor.c), [파일별 검증 기록](/Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study/results/source-verification.json).

실험 조건은 다음과 같다.

| 항목 | 실제 적용 조건 |
|---|---|
| CLT 컴파일러 | Apple Clang 17.0.0, `clang-1700.0.13.5` |
| Xcode 컴파일러 | Apple Clang 17.0.0, `clang-1700.6.4.2` |
| 공통 SDK | Command Line Tools의 macOS 15.5 SDK |
| 공통 대상 | `x86_64-apple-macos10.13` |
| 설정 7개 | `-O0`, `-O1`, `-O2`, `-O3`, `-Os`, `-Oz`, `-O2 -fno-inline` |
| 공통 옵션 | `-fno-lto -fno-omit-frame-pointer -fno-stack-protector -fvisibility=hidden -g0` |
| 소스 설정 | 동일한 Darwin/POSIX 설정, 로깅 활성화 |
| 디컴파일러 | Ghidra 12.2, 기본 자동 분석과 기본 macOS 자료형 아카이브 |
| 기초 분석의 자료형 정보 | DWARF 및 libusb 헤더 미제공. 함수 심볼 이름은 유지 |
| 실행 여부 | 생성 라이브러리 로드·실행, USB 통신, 장치 조작 없음 |

두 컴파일러는 **같은 계열·버전의 서로 다른 Apple 빌드**다. GCC와 Clang의 비교 또는 LLVM 17과 22의 비교는 아니다. 설치된 Homebrew LLVM 경로는 `libz3.4.16.dylib`가 없어 실행되지 않았으므로 측정에서 제외했다. 시스템 의존성은 변경하지 않았다.

실험용 라이브러리는 전체 libusb 제품 빌드가 아니다. 선택한 세 소스 단위를 연결하고 미해결 OS 백엔드 참조를 `-undefined dynamic_lookup`으로 남겨 정적 분석에 사용했다. 과거 배포판과 동일한 SDK·컴파일러 환경을 재현한 결과로 해석할 수 없다. 실제 명령, 종료 코드, 입력 해시는 [빌드 명세](/Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study/build-manifest.json)에 기록했다.

인라인 여부는 컴파일러가 출력한 `-Rpass=inline`, `-Rpass-missed=inline` 및 YAML 최적화 기록으로 확인했다. 단순히 함수 이름이 사라졌다는 이유로 인라인됐다고 판단하지 않았다. 각 최적화 수준의 일반적인 의미와 기록 옵션은 [Clang 명령 안내](https://clang.llvm.org/docs/CommandGuide/clang.html)와 [Clang 사용자 문서](https://clang.llvm.org/docs/UsersManual.html)에 설명되어 있다.

| 설정 | CLT 코드 바이트 | Xcode 코드 바이트 | CLT 인라인 사건 | Xcode 인라인 사건 |
|---|---:|---:|---:|---:|
| `-O0` | 12,925 | 12,925 | 0 | 0 |
| `-O1` | 11,101 | 11,101 | 40 | 40 |
| `-O2` | 10,464 | 10,464 | 40 | 40 |
| `-O3` | 11,184 | 11,184 | 40 | 40 |
| `-Os` | 8,506 | 8,889 | 29 | 34 |
| `-Oz` | 7,696 | 7,696 | 16 | 16 |
| `-O2 -fno-inline` | 9,103 | 9,103 | 0 | 0 |

여기서 코드 바이트는 세 오브젝트 파일의 `__text` 섹션 크기 합계다. 전체 실행 파일 크기나 메모리 사용량이 아니다. 인라인 사건은 호출 지점별 성공 기록 수이며, 서로 다른 함수의 수가 아니다. `-O3`는 `-O2`보다 코드가 컸고, `-O2 -fno-inline`은 `-O2`보다 작았다. 코드 크기만으로 실행 속도의 우열을 판단할 수 없다. 런타임 벤치마크는 하지 않았다.

`-Os`를 제외한 6개 설정에서는 두 컴파일러가 만든 세 오브젝트의 코드 섹션이 각각 바이트 단위로 같았다. `-Os`에서는 `descriptor.c`만 달랐으며, Xcode 빌드의 총 코드가 383바이트, 약 4.50% 더 컸다. 이때 Xcode 빌드에서만 추가된 인라인 결정은 다음 5개 호출 지점이다. 이 관찰은 같은 이름의 최적화 옵션이 컴파일러 빌드마다 같은 결정을 보장하지 않음을 보여준다. 다만 코드 크기 차이의 모든 바이트를 이 5개 결정에 개별 귀속시키는 실험은 하지 않았다.

| 호출자 | 인라인된 함수 | Xcode에만 추가된 호출 지점 수 |
|---|---|---:|
| `parse_endpoint` | `usbi_parse_descriptor` | 2 |
| `parse_configuration` | `usbi_parse_descriptor` | 1 |
| `libusb_get_active_config_descriptor` | `usbi_parse_descriptor` | 1 |
| `libusb_get_config_descriptor` | `usbi_parse_descriptor` | 1 |

대표 함수 8개의 LLVM IR 블록 수·간선 수·명령 수·연산 분포·직접 호출 목록은 같은 옵션에서 두 컴파일러가 같았다. 따라서 대표 함수만 조사했다면 다른 호출자에서 발생한 위 차이를 놓칠 수 있었다. 인라인 사건 수와 코드 크기는 세 소스 단위 전체를 집계했다. [전체 IR 및 인라인 측정값](/Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study/results/ir-comparison.json).

`libusb_get_max_packet_size`에서는 최적화 후 오히려 함수 내부의 제어 흐름이 커졌다. 다음 수치는 **컴파일러가 출력한 LLVM IR** 기준이다.

| 설정 | 기본 블록 | 간선 | IR 명령 | `find_endpoint` 처리 |
|---|---:|---:|---:|---|
| `-O0` | 6 | 7 | 41 | 직접 호출 유지 |
| `-O1` | 18 | 29 | 82 | 인라인 |
| `-O2` | 14 | 21 | 60 | 인라인 |
| `-O3` | 14 | 21 | 60 | 인라인 |
| `-Os` | 5 | 6 | 21 | 직접 호출 유지 |
| `-Oz` | 5 | 6 | 21 | 직접 호출 유지 |
| `-O2 -fno-inline` | 5 | 6 | 21 | 직접 호출 유지 |

검색 함수의 루프와 분기가 호출자 안으로 들어오면서 `-O2`의 블록 수가 증가했다. 인라인만 끈 대조군에서는 호출 경계가 유지되어 5개 블록이 됐다. `-O2 -fno-inline`에도 다른 `-O2` 최적화는 적용되므로 `-O0`와 같아지는 것은 아니다.

메모리 해제 함수도 같은 경향을 보였다. `libusb_free_config_descriptor`는 `-O0`에서 블록 4개와 `clear_configuration` 호출을 가진다. `-O2`에서는 이 호출이 펼쳐져 블록 10개가 되고, 내부의 `clear_interface`와 여러 `free` 호출이 드러난다. `-Os`와 `-O2 -fno-inline`에서는 `clear_configuration` 호출을 유지하며 블록 3개가 된다.

`usbi_parse_descriptor`에서는 최적화 수준에 따라 루프 구조 자체가 달라졌다. 두 컴파일러에서 같은 측정값이 나왔다.

| 설정 | IR 블록 | IR 간선 | IR 명령 | `alloca` | `phi` | Ghidra가 표시한 매개변수 수 |
|---|---:|---:|---:|---:|---:|---:|
| `-O0` | 11 | 14 | 86 | 8 | 0 | 4 |
| `-O1` | 9 | 12 | 40 | 0 | 5 | 3 |
| `-O2` | 9 | 12 | 33 | 0 | 5 | 3 |
| `-O3` | 10 | 16 | 52 | 0 | 11 | 4 |
| `-Os` | 9 | 12 | 33 | 0 | 5 | 3 |
| `-Oz` | 9 | 12 | 33 | 0 | 5 | 3 |
| `-O2 -fno-inline` | 9 | 12 | 33 | 0 | 5 | 3 |

`alloca`는 LLVM IR의 스택 할당 연산이고, `phi`는 서로 다른 경로에서 온 값을 합치는 표현이다. 이 수치를 실제 스택 프레임 크기나 실행 명령 횟수로 읽으면 안 된다. `-O0`에서 보이던 임시 변수 저장·로드가 최적화 후 사라지는 한편, `-O3`에서는 `host_endian` 조건에 따라 루프 진입 경로와 루프 본체가 분리되는 구조가 확인됐다.

공식 소스의 선언은 항상 다음과 같다.

```c
int usbi_parse_descriptor(unsigned char *source,
                          const char *descriptor,
                          void *dest,
                          int host_endian);
```

`-O2`의 IR에도 네 번째 인수와 조건 분기가 남아 있다. 두 경로의 16비트 저장 연산은 정렬 정보가 다르지만, 이 x86-64 빌드의 기계어에서는 같은 저장 명령으로 합쳐졌다. 어셈블리에는 `testl %ecx, %ecx`가 남지만, 그 결과 플래그를 읽는 분기 없이 이후 산술 명령이 플래그를 덮어쓴다. Ghidra는 이 검사 결과를 사용하지 않는 것으로 정리하면서 네 번째 매개변수를 표시하지 않았다. `-O3`에는 초기 검사 직후 `jne`가 남아 네 번째 인수가 나타난다. 단순히 레지스터를 읽는 명령이 있다는 것만으로 유효한 인수 사용을 판단할 수 없는 사례다. [O2 어셈블리](/Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study/results/CLT_O2/usbi_parse_descriptor.asm.txt), [O3 어셈블리](/Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study/results/CLT_O3/usbi_parse_descriptor.asm.txt).

이는 소스의 함수 계약이 3인수로 변경됐다는 뜻이 아니다. 특히 선언만 보고 호출할 때 지켜야 하는 함수 원형을 디컴파일러 출력으로 대체할 근거가 되지 않는다. 이 함수는 libusb 내부 함수이며, 공용 API 함수에서도 자료형 추정이 달라지는 사례가 아래처럼 관찰됐다.

| 함수 | 공식 소스 자료형 | Ghidra O2 기초 추정 |
|---|---|---|
| `libusb_error_name` | `const char *(int)` | `char *(undefined4)` |
| `libusb_get_version` | `const struct libusb_version *(void)` | `undefined *(void)` |
| `libusb_get_bus_number` | `uint8_t (libusb_device *)` | `undefined1 (long)` |
| `libusb_get_device_speed` | `int (libusb_device *)` | `undefined4 (long)` |
| `libusb_has_capability` | `int (uint32_t)` | `bool (int)` |
| `libusb_get_max_packet_size` | `int (libusb_device *, unsigned char)` | `ulong (long, char)` |
| `libusb_free_config_descriptor` | `void (struct libusb_config_descriptor *)` | `void (void *)` |
| `usbi_parse_descriptor` | `int (unsigned char *, const char *, void *, int)` | `int (undefined2 *, char *, undefined2 *)` |

표의 Ghidra 선언은 매개변수 이름을 생략한 표시이며 CLT와 Xcode O2에서 동일했다. `undefined1`, `undefined2`, `undefined4`는 각각 크기만 파악된 1·2·4바이트 자료형이다. `long`으로 표시된 인수도 소스에서는 구조체 포인터인 경우가 있다. 원래의 typedef 이름, `const`, 구조체 이름, 정수의 부호와 반환 폭은 기계어에서 모두 확정되지 않는다.

`libusb_has_capability`의 소스 반환형은 `int`지만 0과 1을 반환하는 구현 때문에 모든 설정에서 `bool`로 추정됐다. `libusb_get_max_packet_size`의 반환형은 `-O0`에서 `uint`, `-O2`에서 `ulong`으로 표시됐다. `usbi_parse_descriptor`는 `-O0`에서 `long`, 최적화 빌드에서 `int`로 표시됐다. 이 차이는 소스 자료형이 바뀐 결과가 아니다. [Clang AST로 확인한 실제 선언](/Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study/results/source-types.json), [112개 조합의 자료형·제어 흐름 표](/Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study/results/function-observations.csv).

자료형 정보의 영향을 분리하기 위해 CLT O2에만 공식 소스의 함수 원형과 `libusb_version`의 24바이트 구조체 레이아웃을 별도로 제공했다. 그 결과 구조체 포인터 이름, 정수 반환형, 네 번째 매개변수가 지정한 원형대로 표시됐다. 이는 **외부 지식을 입력한 대조군**이며, 디컴파일러가 기계어만으로 원래 자료형을 복구했다는 결과가 아니다. `libusb_device`와 설정 구조체는 불완전 구조체로 남겼고, 이 대조군은 원래의 `const`와 typedef 철자까지 완전히 재현하지 않는다. [기초 추정과 자료형 제공 결과](/Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study/results/CLT_O2-types.json).

112개 함수·빌드 조합 모두 디컴파일 처리는 완료됐지만, CLT O0와 Xcode O0의 `libusb_error_name`에는 점프 테이블 복원 실패와 간접 점프를 호출로 취급한다는 경고가 남았다. 이 두 결과의 Ghidra 블록 수 3은 불완전한 복원 결과이므로 구조 비교에서 제외했다. 같은 함수의 소스 기반 IR 블록 수는 17이고, O2의 Ghidra 결과는 경고 없이 16개 블록을 보였다. 최적화가 낮다고 디컴파일이 항상 더 정확한 것은 아니다. IR 기본 블록과 Ghidra가 단순화한 기본 블록 역시 서로 다른 단계의 수치다.

최종 검증에서는 빌드 14개 성공, 기초 디컴파일 112개 완료, 경고가 있는 기초 결과 2개, 자료형을 제공한 대조 결과 8개 완료 및 경고 0개를 확인했다. 생성 바이너리 14개의 해시도 분석 전후 동일했다. 초기 분석 스크립트의 API 및 자료형 레이아웃 오류는 수정 후 재실행했고, 최종 로그와 최종 결과 파일을 기준으로 집계했다. [검증 요약](/Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study/results/summary.json), [최종 Ghidra 로그](/Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study/logs/types-final.log).

이번 실험으로 확인한 범위는 고정된 SDK·설정·아키텍처에서 세 소스 단위와 대표 함수 8개에 나타난 변화다. 서로 다른 컴파일러 계열, 다른 CPU, LTO, 전체 라이브러리 구성, 실행 성능 또는 모든 입력에서의 동작 동등성까지 검증한 결과는 아니다. 재현 명령과 원시 산출물 위치는 [실험 README](/Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study/README.md)에 정리했다.
