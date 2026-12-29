# libusb 1.0.9 O0 점프 테이블 복원 및 재검증

CLT O0와 Xcode O0의 `libusb_error_name`에서 발생한 **점프 테이블 복원 실패 2개를 보정하고, 공식 소스와 일치하는 분기·반환 구조를 확인했다.** 자동 분석만으로 해결된 것은 아니다. 바이너리 바이트에서 검증한 목적지를 Ghidra에 명시했으며, 원래의 복원 실패 경고 대신 `Switch is manually overridden` 표시가 각각 하나씩 남는다. 이 표시를 숨기거나 삭제하지 않았다.

분석에는 이전 실험에서 공식 libusb 1.0.9 소스로 생성한 O0 파일 두 개의 복사본만 사용했다. 별도 Ghidra 프로젝트 `switch-recovery/project/SwitchRecovery.gpr`에서 작업했고, 원본 프로젝트와 기초 결과는 보존했다. 두 입력 파일 및 원본·복사 소스 77개의 해시가 동일함을 재확인했다. 코드 실행이나 USB 장치 작업은 하지 않았다.

| 빌드 | 기초 분석 블록 / 간선 | 보정 후 블록 / 간선 | 소스 수준 정규화 후 | 원래 복원 실패 | 남은 표시 |
|---|---:|---:|---:|---|---|
| CLT O0 | 3 / 2 | 18 / 32 | 17 / 30 | 해결 | 수동 보정됨 |
| Xcode O0 | 3 / 2 | 18 / 32 | 17 / 30 | 해결 | 수동 보정됨 |

두 입력에서 함수 시작 주소는 `0x2140`, 간접 분기는 `0x2174`, 함수의 마지막 명령은 `0x224b`다. 바로 뒤 `0x224c`부터 400바이트가 점프 테이블이다. 각 항목은 테이블 시작점을 기준으로 한 부호 있는 32비트 상대 오프셋이다. 기계어는 다음 관계로 목적지를 선택한다.

```text
index  = uint32(error_code + 99)
index > 99 이면 기본 처리 블록으로 이동
그 외에는 table_base + int32(table[index])로 이동
```

100개 슬롯은 입력 `-99`부터 `0`까지를 나타낸다. `-99`, `-12`부터 `-1`, `0`은 소스의 14개 명명된 오류·성공 값에 대응한다. 나머지 86개 슬롯은 `**UNKNOWN**`을 반환하는 기본 처리 블록으로 간다. 서로 다른 목적지는 총 15개다. 범위 밖의 모든 32비트 정수 입력 역시 범위 검사에 의해 같은 기본 처리로 간다. 이 구분은 32비트 부호 없는 덧셈과 비교를 기준으로 검증했으며, 호스트 언어의 부호 있는 오버플로를 가정하지 않았다.

기초 Ghidra 함수 영역에는 `0x2140–0x2175`와 `0x223b–0x224b`만 포함됐다. 간접 분기를 따라가지 못하면서 14개 명명된 반환 경로가 함수 영역에서 빠져 있었다. 복원 실패 출력은 이 간접 점프를 함수 호출처럼 표현했다. 단순히 블록 수 3을 실제 함수 구조라고 사용할 수 없었던 이유다. [기초 디컴파일](/Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study/switch-recovery/results/CLT_O0/baseline/libusb_error_name.c).

Ghidra의 기본 점프 테이블 제한은 1,024개였고, 실제 테이블은 100개였다. 설치된 Ghidra의 소스에서 `Too many branches` 문구는 점프 모델 복원 실패 시 발생함을 확인했다. 따라서 이 문구만으로 실제 테이블이 제한보다 크다고 판단할 수 없다. 제한값과 분석 메타데이터를 단계별로 바꾸어 확인한 결과는 두 빌드에서 같았다.

| 단계 | 적용 사항 | 결과 |
|---|---|---|
| 기초 재현 | 새 프로젝트에서 기본 자동 분석 | 원래 경고 2개 재현, 3블록·2간선 |
| 제한값 대조 | 점프 테이블 제한만 4,096으로 증가 | 같은 실패 |
| 경계·참조 보정 | 100개 정수 배열 지정, 15개 목적지 디스어셈블, 함수 영역 및 분기 참조 보정 | 같은 실패 |
| 목적지 명시 | 바이트로 검증한 15개 고유 목적지를 switch override로 제공 | switch 복원, 18블록·32간선 |
| 원형 제공 대조 | 공식 선언의 `int` 인수와 문자열 포인터 반환형 제공 | CFG 변화 없음, 수동 보정 표시 유지 |

이 실험은 경계·참조 보정만으로는 부족하고 명시적인 목적지 정보가 필요했음을 보여준다. Ghidra 내부 알고리즘의 세부 실패 조건까지 수정하거나 완전 자동 복원을 구현한 결과는 아니다. 함수 영역은 실제 코드 268바이트로 정리하고 뒤의 테이블 400바이트와 구분했다. 프로그램 바이트는 수정하지 않았다. [단계별 결과 JSON](/Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study/switch-recovery/results/CLT_O0/recovery.json), [Ghidra 분석 로그](/Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study/switch-recovery/logs/recovery.log).

복원 결과는 경고 문구만 확인한 것이 아니라 다음 근거로 검증했다.

| 검증 항목 | 확인 결과 |
|---|---|
| 실제 테이블 바이트 → 목적지 | 각 빌드 100개 전부 확인 |
| Ghidra가 복원한 인덱스 → 목적지 | 각 빌드 0–99의 100개 매핑이 실제 테이블과 일치 |
| 목적지의 문자열 주소 → 실제 문자열 | 명명된 반환 14개와 기본 반환을 공식 소스와 대조 |
| 출력된 디컴파일 C | 14개 case의 값·문자열과 기본 경로 일치, 가짜 간접 호출 없음 |
| 범위 밖 입력 | 검증된 범위 검사에서 기본 반환 블록으로 이동 |
| 소스 IR과 정규화한 CFG | 노드·간선 집합 모두 일치, 17블록·30간선 |

마지막 CFG 비교에서는 기계어에 추가된 범위 검사 블록 하나와 그 두 간선을 소스 switch의 기본 처리 의미에 통합했다. 임의의 차이를 삭제한 것이 아니다. 검사 블록의 두 목적지가 switch 분기 블록과 기본 처리 블록임을 먼저 확인했다. 이후 각 반환 블록에 실제 반환 문자열을 대응시켜 소스 IR 그래프와 비교했으며, 블록·간선 개수만 맞춘 비교가 아니다. [200개 슬롯 검증표](/Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study/switch-recovery/table-source-check.csv), [정규화 규칙과 그래프 검증 결과](/Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study/switch-recovery/validation.json).

자료형은 소스 원형을 제공하기 전에 다시 확인했다. 두 빌드 모두 보정 전후 추정은 `char * _libusb_error_name(int param_1)`로 같았다. 공식 선언은 `const char *libusb_error_name(int error_code)`이므로, 32비트 `int` 인수와 문자열 포인터 반환은 대응하지만 **반환 포인터가 가리키는 문자의 `const`는 자동 복구되지 않았다.** 소스의 지역 변수 `enum libusb_error` 이름도 자동 복구 결과에 나타나지 않는다. 분기 복원 성공을 원래의 모든 자료형 정보 복구로 해석하면 안 된다.

공식 원형을 따로 제공한 대조군도 같은 CFG를 보였으며, 인수 이름이 `error_code`로 표시됐다. 이 대조군에서 제공한 Ghidra 자료형은 `const`를 표현하지 않는다. 따라서 이를 `const`를 복구했다는 증거로 집계하지 않았다. [원형 제공 전](/Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study/switch-recovery/results/CLT_O0/verified_switch_override/libusb_error_name.c), [원형 제공 후](/Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study/switch-recovery/results/CLT_O0/source_prototype_control/libusb_error_name.c).

두 O0 빌드의 대표 함수 8개씩, 총 16개 함수·빌드 조합도 재디컴파일했다. 함수 원형 추정은 16개 모두 이전과 같았다. `libusb_error_name` 이외의 14개 조합에서는 기본 블록 수도 그대로이고 경고가 없었다. 이는 이번 보정이 다른 대표 함수의 결과를 바꾸지 않았다는 확인이다. 앞서 관찰한 `int`의 `bool` 추정, 포인터의 `long` 추정 등까지 올바른 소스 자료형으로 바뀌었다는 뜻은 아니다. [자료형 재검증표](/Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study/switch-recovery/type-revalidation.csv).

전체 비교표에서는 자동 분석 경고가 없었던 기존 110개와, 이번에 수동 보정 후 소스로 검증한 2개를 구분했다. 원래 112개가 모두 자동 복원됐다고 표시하지 않았다. 기초 분석 파일과 경고는 보존했으며 [보정 후 비교표](/Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study/results/function-observations-recovered.csv)에 보정 여부와 이전 블록 수를 함께 기록했다. [원시 증거 및 재현 절차](/Users/deniallee/Desktop/apple-t2-research/libusb-compiler-study/switch-recovery/README.md).
