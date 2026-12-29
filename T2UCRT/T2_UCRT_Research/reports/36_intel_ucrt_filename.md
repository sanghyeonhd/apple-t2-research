# 36  Intel용 mobileactivationd의 ucrt.pem 참조와 실제 파일 경로

2026년 12월 22일 · MacBookPro15,1 · Apple T2 · macOS 15.7.4 (24G517) · x86_64

**이 Mac의 Intel 코드에서 `ucrt.pem`을 직접 참조하는 함수는 확인되지 않았다.** 파일명은 `UCRT_FILENAME` 상수의 값이다. 경로를 만드는 `copy_ucrt_path`가 사용하는 이름은 확장자가 없는 `ucrt`다. 실제 조회·저장 함수에서는 브리지 호출이 확인됐다.

## 파일명과 관련된 코드

| 대상 | 직접 확인한 결과 |
| --- | --- |
| `UCRT_FILENAME` | 문자열 `ucrt.pem`은 1개였다. 그 문자열을 가리키는 상수 문자열 객체와 전역 상수의 연결을 확인했다. 전역 상수, 객체, 문자열을 직접 읽는 코드 참조는 0건이었다. |
| `copy_ucrt_path` | 최초 호출 시 초기화 블록 `___copy_ucrt_path_block_invoke`에서 경로를 만들도록 정의돼 있다. Intel 코드 안에서 이 함수의 직접 호출 또는 분기는 0건이었다. |
| `copyUCRT` | 직접 호출 지점 6곳. 함수 안에서 `bridge_call_and_response`를 호출하고, 응답을 처리한 뒤 `SecCertificateCreateWithData`로 인증서 객체를 만드는 경로가 있다. |
| `storeUCRT` | 직접 호출 지점 2곳. 함수 안에서 `bridge_call_and_response`를 호출한다. 이 Mac에서 실제로 저장을 요청하거나 성공했는지는 확인하지 않았다. |

`copyUCRT`와 `storeUCRT`에서 `copy_ucrt_path`를 직접 호출하거나 `UCRT_FILENAME`을 직접 가져오는 코드를 찾지 못했다. 일반적인 파일 읽기·쓰기 호출도 두 함수 안에서는 확인되지 않았다. 호출 지점 수는 실행 횟수를 나타내지 않는다.

## 경로 함수의 두 분기

| 분기 | 조합 방식 | 판정 |
| --- | --- | --- |
| 일반 시동 | 시스템 도메인의 캐시 폴더 목록에서 마지막 경로를 택한 뒤 `MobileActivation/ucrt`를 붙인다. | 현재 Mac에서 같은 Foundation 호출을 실행해 `/System/Library/Caches/MobileActivation/ucrt`로 계산되는 것을 확인했다. |
| 복구 환경 | 임시 폴더에 `com.apple.mobileactivationd`와 `ucrt`를 차례로 붙인다. | 배포 코드에서 경로 규칙을 확인했다. 복구 환경의 임시 폴더 절대경로는 미확인이다. |

macOS SDK에서 `NSCachesDirectory`가 13, `NSSystemDomainMask`가 8임을 확인했다. 실제 코드의 인자와 같은 값으로 [Foundation 경로 검색](https://developer.apple.com/documentation/foundation/nssearchpathfordirectoriesindomains%28_%3A_%3A_%3A%29)을 수행하고 [경로 구성 요소를 추가](https://developer.apple.com/documentation/foundation/nsstring/appendingpathcomponent%28_%3A%29)했다. 복구 분기의 [임시 디렉터리](https://developer.apple.com/documentation/foundation/nstemporarydirectory%28%29)는 해당 프로세스 실행 환경에 의존한다. 복구 모드로 전환하지 않았다.

## 이 Mac에서 경로 확인

`/System/Library/Caches/MobileActivation`은 실제 디렉터리였다. 최상위 항목 1개 중 이름에 `ucrt`가 들어간 항목은 없었다. 아래 세 경로를 `lstat`으로 확인했고 모두 `ENOENT`가 반환됐다.

| 실제로 조회한 경로 | 확인한 이유 |
| --- | --- |
| `/System/Library/Caches/MobileActivation/ucrt` | 일반 시동 분기에서 계산한 경로 |
| `/System/Library/Caches/MobileActivation/ucrt.pem` | 같은 폴더에 PEM 이름이 있는지 별도로 대조 |
| `/System/Library/Caches/MobileActivation/ucrt/ucrt.pem` | 계산한 경로가 상위 폴더일 가능성에 대비한 대조. 중간 경로부터 없었다. |

뒤의 두 후보를 만드는 명령은 해당 함수에서 확인되지 않았다. 검사 시점에 세 경로가 없었다는 결과를 과거 파일 이력이나 T2 내부의 파일 유무로 확대하지 않았다.

## 검증 범위와 남은 불확실성

- **CONFIRMED** · [35번 조사](35_system_container_scope.md)와 파일 SHA-256이 같은 Apple 서명 프로그램을 검사했다. 전체 프로그램에서 Intel 부분 825,664바이트를 분리해 분석했다. 경로 관련 함수 세 개와 조회·저장 함수 두 개의 명령 경계 및 원본 바이트를 두 분석 도구로 대조했다.
- **CONFIRMED** · 전체 Intel 코드에서 직접 참조와 분기를 세고, 로더가 연결하는 데이터 포인터도 확인했다. 명령 경계와 독립적으로 상대 참조 후보를 다시 계산했다. 하나의 수치상 후보는 비교 명령의 일부 바이트가 우연히 일치한 경우였다. 두 도구는 분석 대상 다섯 함수의 범위에서 일치했다. 다른 일부 구간에서 명령 경계를 다르게 해석한 점을 고려해 전체 코드의 모든 실행 경로를 입증했다고 보지 않았다.
- **UNKNOWN** · `UCRT_FILENAME`과 `copy_ucrt_path`는 모두 외부에서 이름으로 참조할 수 있도록 심벌을 내보낸다. 동적 조회나 간접 사용 여부, 실행 중 실제 파일을 읽거나 쓴 위치는 확인하지 못했다. 이번 검사는 설치 파일과 경로 메타데이터에 한정했다. 새 인증, 브리지 요청, 인증서 저장·삭제는 수행하지 않았다.
- **UNKNOWN** · [bridgeOS에서 확인한 상대경로](30_bridgeos_ucrt_path.md)는 `Library/activation_records/ucrt.pem`이다. 이를 호스트 캐시 경로에 결합할 근거는 없다. 이 T2의 절대경로와 기기 인증서 SHA-256은 미확인이다.

[검증 데이터](../data/intel_ucrt_filename.json) · [검사 코드](../references/check_intel_ucrt_filename.py) · [기존 브리지 조사](29_bridgeos_ucrt_delivery.md) · [미확인 항목](09_unverified_items.md) · [목차](../README.md) · [비교 화면](../index.html)
