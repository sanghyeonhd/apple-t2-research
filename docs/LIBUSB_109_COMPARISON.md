# 공식 libusb 1.0.9 · irecovery2 · Checkm8 6.0 비교

**irecovery2에는 공식 libusb 1.0.9 소스와 대응하는 라이브러리 코드가 포함돼 있다는 근거가 강하다. 이번에 함수 18개의 대응 관계를 확인했다. 반면 설치된 Checkm8 6.0에서는 동일 libusb 구현의 포함을 확정할 근거를 찾지 못했다.**

18개가 모두 바이트까지 동일하다는 뜻은 아니다. 짧은 getter 4개는 명령어 바이트가 같았고, `libusb_ref_device` 1개는 호출 주소를 제외한 전체 명령어와 실제 호출 대상이 일치했다. 나머지 13개는 공식 소스의 분기·계산·반환 데이터·정리 동작과 대응했다. 단순한 조건식이나 getter는 단독으로 출처를 판정하기에 약하므로, 오류 코드 대응표·버전 구조체·주변 라이브러리 문자열을 함께 사용했다.

원본 irecovery2, 설치 앱의 Mach-O 파일 14개 및 기존 분석 사본은 변경하지 않았다. 참조 파일을 컴파일하고 정적 분석 도구만 실행했으며, 대상 실행 파일이나 참조 라이브러리를 실행·로드하지 않았다.

## 공식 소스의 기준

공식 배포 압축파일 `libusb-1.0.9.tar.bz2`를 내려받았고, SHA-256이 배포 페이지에 표시된 `e920eedc2d06b09606611c99ec7304413c6784cba6e33928e78243d323195f9b`와 같음을 확인했다. [공식 배포 파일](https://sourceforge.net/projects/libusb/files/libusb-1.0/libusb-1.0.9/libusb-1.0.9.tar.bz2/download)

GitHub의 `1.0.9`와 `v1.0.9`는 서로 다른 참조였다. 실제 배포본의 `core.c`는 **`1.0.9` 태그**, 커밋 **`ab9cd5a7be637f7b793987971a706b1d11c27ded`**의 파일과 Git blob 해시까지 일치했다. 따라서 이름이 비슷한 `v1.0.9`를 같은 소스로 취급하지 않았다. [고정된 공식 소스](https://github.com/libusb/libusb/blob/ab9cd5a7be637f7b793987971a706b1d11c27ded/libusb/core.c)

원본 배포 소스는 [로컬 소스 폴더](/Users/deniallee/Desktop/apple-t2-research/libusb-comparison/source/libusb-1.0.9)에, 다운로드 해시와 태그 구분 근거는 [출처 기록](/Users/deniallee/Desktop/apple-t2-research/libusb-comparison/source-provenance.json)에 보관했다. GitHub 대조는 `core.c`의 동일성을 확인한 것이며 배포 압축파일 전체와 Git 트리 전체의 바이트 동일성을 주장하지 않는다.

## 비교 방법과 범위

| 항목 | 범위 |
|---|---:|
| 선별한 공식 소스 함수 | 27종 |
| 참조 컴파일 설정 | `-O0`, `-O1`, `-O2`, `-Os` |
| 연속 명령어 등 조건을 충족한 참조 지문 | 77개, 빌드 간 중복 포함 |
| irecovery2의 구조 비교 대상 | 함수 시작점 139곳 |
| 상세 대조한 irecovery2 함수 | 18개 |
| 상세 디컴파일 | 54개 함수/파일 조합: 대상 18 + 참조 18 × 2 |
| 현재 설치된 Checkm8 분석 대상 | Mach-O 파일 14개 |
| Checkm8 함수 시작점 검사 | 30,840곳, 파일 간 중복 포함 |
| 검증된 irecovery2 코드로 추가 검사 | 연속 바이트 지문 17개 |

공식 `core.c`, `descriptor.c`, `os/threads_posix.c`를 Apple Clang 17.0.0으로 x86_64 참조 파일로 컴파일했다. 공식 소스 파일은 수정하지 않았고 별도 분석용 `config.h`를 사용했다. 참조 파일에는 해결되지 않은 OS 백엔드 의존성이 남아 있으며 실제 사용을 위한 설치용 빌드가 아니다. [빌드 명령과 설정](/Users/deniallee/Desktop/apple-t2-research/libusb-comparison/build-record.json)

이 빌드는 과거 컴파일러의 완전한 재현이 아니다. 특히 참조 빌드는 스택 보호를 끈 상태이므로, 대상의 스택 보호 코드 차이를 라이브러리 로직 변경으로 판정하지 않았다. 정확한 당시 컴파일러·옵션·소스 수정 내역은 미확인이다.

함수별로 명령어 바이트, 재배치되는 주소를 마스킹한 바이트, 기본 블록 구조, 연산 분포, 반환 데이터, 일부 호출 관계를 대조했다. 구조 순위는 검토 순서를 정하기 위한 값이며 일치 확률이 아니다. 실제로 구조 순위가 낮았던 오류 이름 함수도 코드→문자열 대응표를 확인하자 명확한 근거를 확보할 수 있었다.

## irecovery2에서 확인한 함수별 대응

번호는 기존 분석에서 사용한 D15 함수 시작점 인덱스다. 아래 함수명은 원래 제거돼 있던 심볼을 읽은 것이 아니라, 이번 소스 대조로 부여한 분석상의 대응 이름이다.

| D15 후보 | 공식 소스 함수 | 확인한 근거 |
|---:|---|---|
| 25 | `libusb_ref_device` | 35바이트 중 두 호출의 상대 주소만 제외하면 전체 명령어 일치. 두 호출 모두 동일한 pthread 잠금·해제 함수로 연결 |
| 31 | `libusb_free_device_list` | NULL 검사, 플래그에 따른 목록 순회와 항목 처리, 마지막 목록 해제 순서 대응 |
| 33 | `libusb_get_bus_number` | 10바이트 명령어 일치. 1바이트 필드 읽기 |
| 34 | `libusb_get_device_address` | 10바이트 명령어 일치. 인접한 1바이트 필드 읽기 |
| 35 | `libusb_get_device_speed` | 9바이트 명령어 일치. 4바이트 필드 읽기 |
| 36 | `libusb_get_max_packet_size` | 중첩된 설명자 검색, 오류 반환값, 패킷 크기 필드 반환, 진단 문자열 대응 |
| 37 | `libusb_get_max_iso_packet_size` | 같은 검색 흐름과 `0x7ff` 마스크·추가 트랜잭션 수 계산 대응 |
| 43 | `libusb_get_device` | 10바이트 명령어 일치. 포인터 필드 반환 |
| 54 | `libusb_set_debug` | NULL이면 기본 context 사용, `debug_fixed`가 없을 때만 값 갱신하는 조건 대응 |
| 57 | `libusb_has_capability` | 이 소스에서 지원하는 단순 capability 조건식과 대응. 단독 출처 증거로는 약함 |
| 59 | `libusb_error_name` | 오류 코드 14개 각각의 반환 문자열과 기본 응답까지 모두 일치 |
| 60 | `libusb_get_version` | 버전 구조체 반환 형태 및 `1, 0, 9, 0` 필드 값 대응 |
| 61 | `usbi_parse_descriptor` | `b`/`w` 처리, word 정렬, 1·2바이트 진행, 소비한 입력 길이 반환 대응 |
| 66 | `usbi_get_config_index_by_value` | 설정 개수 순회, 비교할 필드, 오류 전달, 찾지 못했을 때 인덱스 `-1` 처리 대응 |
| 67 | `libusb_get_config_descriptor_by_value` | 위 검색 로직을 내부에 펼친 형태, 미발견 오류 반환과 후속 조회 호출 대응 |
| 68 | `libusb_free_config_descriptor` | NULL 검사, 중첩된 메모리 정리와 마지막 본체 해제 대응 |
| 70 | `clear_interface` | 하위 배열·추가 데이터 해제, 최종 포인터를 NULL로 바꾸는 동작 대응 |
| 138 | `usbi_mutex_init_recursive` | 임시 속성 객체 선택, 오류 반환, pthread 호출 순서와 조건부 정리 대응. 대상에는 스택 보호 경로 추가 |

이 대응 관계는 일부 반복되는 작은 구현만 따로 본 결과가 아니다. 참조 파일의 `__cstring`에서 길이 16바이트 이상으로 선별한 문자열 **41개 전부가 irecovery2에서도 발견**됐다. 문자열은 보조 근거이며 각 문자열이 실제 실행된다는 의미는 아니다. [함수 대응과 검증 결과](/Users/deniallee/Desktop/apple-t2-research/libusb-comparison/verified-correspondences.json) · [지문·구조·문자열 비교](/Users/deniallee/Desktop/apple-t2-research/libusb-comparison/comparison.json)

### 후보 25: 주소 마스킹 이후 실제 호출 대상까지 확인

`libusb_ref_device` 참조와 후보 25는 각각 14개 명령어, 35바이트다. 차이가 나는 부분은 두 `CALL rel32`의 4바이트 상대 주소뿐이었다. Mach-O 임포트 표를 별도로 읽어 두 주소를 해석했더니 양쪽 모두 `pthread_mutex_lock` → `pthread_mutex_unlock`으로 연결됐다. 참조 카운터 증가와 반환 부분의 나머지 바이트는 그대로 일치한다.

따라서 단순히 “호출 주소를 지우니 닮았다”는 수준보다 강한 구현 일치 근거다. 다만 이 함수가 여러 libusb 릴리스에서 유지됐을 수 있으므로, 이 결과 하나로 정확한 릴리스를 특정하지 않는다. [바이트·호출 대상 독립 검증](/Users/deniallee/Desktop/apple-t2-research/libusb-comparison/ref-device-proof.json)

### 후보 59·60: 문자열 집합에서 실제 대응 관계로 확장

후보 59는 문자열 집합뿐 아니라 **입력 오류 코드와 반환 문자열의 대응 14쌍**이 공식 소스와 모두 일치했다. 그 외 입력에 대한 `**UNKNOWN**` 응답도 일치한다. 이를 통해 서로 다른 오류 처리 함수가 우연히 비슷한 문자열을 포함했을 가능성을 더 줄였다.

후보 60의 반환 객체는 공식 `libusb_version` 배치와 맞고, 공식 `version.h`의 네 숫자 필드와 같은 `1.0.9.0`을 담는다. 버전 값은 수정 가능하고 여러 소스 상태가 같은 값을 공유할 수 있으므로, **수정되지 않은 공식 릴리스 전체와 동일하다는 결론은 아니다.** [공식 버전 정의](https://github.com/libusb/libusb/blob/ab9cd5a7be637f7b793987971a706b1d11c27ded/libusb/version.h)

### 후보 138: 이전 경고 후보의 역할을 구체화

공식 `usbi_mutex_init_recursive`는 속성 인자가 NULL이면 임시 속성 객체를 초기화하고, recursive 속성을 설정한 뒤 mutex를 초기화한다. 임시 객체를 사용한 경우에만 정리하며 각 단계의 오류를 전달한다. 후보 138에서도 같은 조건과 네 pthread 호출을 확인했다. [공식 소스](https://github.com/libusb/libusb/blob/ab9cd5a7be637f7b793987971a706b1d11c27ded/libusb/os/threads_posix.c#L33)

irecovery2에 추가된 스택 canary 검사와 `stack_chk_fail` 경로는 일반적인 컴파일러 보호 코드와 부합한다. 앞서 발생했던 분기표 복원 경고 때문에 식별하지 못했던 함수를 이제 일반적인 mutex 초기화 보조 함수와 대응시킬 수 있게 됐다.

### 컴파일 방식 때문에 생긴 차이

후보 36·37에는 소스의 `find_endpoint` 검색 로직이 호출 대신 중첩 루프로 펼쳐져 있다. 후보 67도 소스에서 별도 함수인 설정 인덱스 검색을 내부에 포함한다. 후보 37의 조건식은 특정 두 enum 값의 비교가 비트 검사로 단순화된 형태다. 이런 인라인·조건식 단순화·스택 보호 차이 때문에 엄격한 바이트나 분기 그래프 일치만으로는 공통 구현을 놓칠 수 있었다.

## Checkm8 6.0의 포함 여부

설치 폴더를 다시 조사한 결과 Mach-O 파일은 기존과 같은 14개였다. 알려진 압축파일 확장자의 추가 리소스는 발견되지 않았고, 14개 모두 기존 사본의 해시와 일치했다. 동적 의존성 목록에도 직접적인 libusb 항목이 없었다. 두 libirecovery 사본에서는 IOKit·CoreFoundation·libSystem 의존성을 확인했다. 이는 동적 의존성에 대한 사실이며, 그것만으로 정적 포함 가능성을 배제하지는 않았다. [설치 파일과 의존성 목록](/Users/deniallee/Desktop/apple-t2-research/libusb-comparison/installed-inventory.json)

| 검사 | Checkm8 6.0에서 관찰한 결과 |
|---|---|
| `libusb_*` 식별자와 특징적인 오류 이름 | 발견되지 않음 |
| 참조 파일의 긴 문자열 41개 | 14개 파일 모두 일치 0개 |
| 공식 소스를 4가지 설정으로 컴파일한 함수 지문 | 10바이트 getter 패턴만 일치 |
| 실제 irecovery2의 검토된 함수 지문 17개 | 같은 10바이트 getter 13개만 일치 |
| 고유성이 있는 더 긴 libusb 함수 구현 | 이번 검사에서 확인되지 않음 |

일치한 13개는 `EC_GROUP_get_seed_len`, `ENGINE_get_pkey_meths`, `RSA_meth_get_sign`, `SSL_CTX_get0_param` 등으로 이름이 남아 있는 암호화 라이브러리 계열 getter였다. 구조체의 특정 위치에서 값을 읽어 반환하는 짧은 명령어가 libusb의 getter와 같았다. 이를 libusb 재사용으로 집계하지 않았다.

최적화 설정 3가지가 같은 getter 지문을 만들어 첫 검사에는 **39개 비교 쌍**으로 기록됐지만, 실제 대상 함수는 **13개**다. 이 중복을 제거한 뒤에도 libusb에 고유한 구현 일치는 남지 않았다. [13개 짧은 패턴의 기존 심볼](/Users/deniallee/Desktop/apple-t2-research/libusb-comparison/short-pattern-collisions.json) · [irecovery2 실제 코드로 재검사](/Users/deniallee/Desktop/apple-t2-research/libusb-comparison/historical-comparison.json)

`usbi_parse_descriptor`는 디코딩된 명령어 사이에 간격이 있어, 단일 연속 바이트 지문을 요구하는 추가 검사에서는 제외했다. 이 함수의 소스·분기·자료 처리 검토는 위 18개 대응 관계에 포함돼 있다. 따라서 추가 검사의 지문 수는 18개가 아닌 17개다.

현재 결론은 **“설치된 Checkm8 6.0에서 동일 libusb 구현을 확인하지 못했다”**이다. 이름 제거, 다른 컴파일러, 인라인, 일부 코드만 포함, 변형된 구현 등의 경우를 모두 배제한 것은 아니므로 “libusb 코드가 전혀 없다”는 증명으로 확대하지 않는다.

## 분석 상태와 재현 자료

상세 디컴파일 54개 조합이 모두 완료됐다. 새로 확인한 전역 데이터의 접근 폭도 보정해 자료형 중첩 경고를 해소했다. 최종 결과에는 후보 138의 정상적인 비복귀 호출 안내 한 곳만 남았다. [최종 분석 로그](/Users/deniallee/Desktop/apple-t2-research/libusb-comparison/logs/detail-widths-final.log)

핵심 수치와 검사 범위는 [최종 집계](/Users/deniallee/Desktop/apple-t2-research/libusb-comparison/summary.json)에 정리했다.

추정 C의 모든 인자형·내부 호출 규약을 원본 소스와 동일하게 복원했다고 주장하지 않는다. 특히 해결되지 않은 내부 호출에서는 디컴파일러가 인자를 생략할 수 있다. 이번 판정은 추정 C만 사용하지 않고 실제 명령어, 임포트 표, 공개 소스, 반환 자료를 함께 확인했다. 형식적인 전체 프로그램 동등성 검증이나 특정 커밋의 독점적인 출처 증명은 아니다.

재현 자료는 다음과 같다.

- [참조 컴파일 스크립트](/Users/deniallee/Desktop/apple-t2-research/libusb-comparison/build_reference.py)
- [공식 참조 지문 비교 스크립트](/Users/deniallee/Desktop/apple-t2-research/libusb-comparison/compare_reference.py)
- [irecovery2 실제 지문 검사 스크립트](/Users/deniallee/Desktop/apple-t2-research/libusb-comparison/scan_historical_code.py)
- [소스 대응표·오류 매핑·원본 해시 검증](/Users/deniallee/Desktop/apple-t2-research/libusb-comparison/verify_source_correspondence.py)
- [Ghidra 분석 프로젝트](/Users/deniallee/Desktop/apple-t2-research/libusb-comparison/projects/LibusbProvenance.gpr)
- [함수별 상세 기록](/Users/deniallee/Desktop/apple-t2-research/libusb-comparison/detail)
- [선별된 일반 라이브러리 함수의 추정 C](/Users/deniallee/Desktop/apple-t2-research/libusb-comparison/decompiled)

장치 제어 절차나 인증 우회 흐름의 복원은 이번 비교에 포함하지 않았다.
