# 37  Intel용 mobileactivationd의 간접 참조와 UCRT 읽기·저장 위치

2026년 12월 22일 · MacBookPro15,1 · Apple T2 · macOS 15.7.4 (24G517)

**조사한 Intel 코드와 시스템 프로그램에서 `UCRT_FILENAME`을 간접적으로 읽는 함수나 `copy_ucrt_path`의 외부 호출자를 식별하지 못했다.** 두 이름을 내보내는 프로그램은 `/usr/libexec/mobileactivationd`였다. 실제 조회와 저장 요청은 이 프로그램의 `copyUCRT`와 `storeUCRT`에서 브리지로 이어진다. 이 T2에서 사용한 절대경로는 확인되지 않았다.

> [38번 후속 조사](38_intel_ucrt_restricted_review.md)에서 아래의 접근 오류 9건을 관리자 권한으로 모두 확인했다. 추가 일치는 없었다. 아래 수치는 최초 조사 시점 기준이다.

## 이름과 간접 호출을 구분한 결과

| 대조 항목 | 이 Mac에서 확인한 내용 |
| --- | --- |
| Intel 실행 파일 | [36번 검사](36_intel_ucrt_filename.md)와 Intel 부분 및 전체 파일의 SHA-256이 각각 일치했다. Apple 서명과 Mach-O 실행 파일 형식을 확인했다. |
| 이름이 들어 있는 위치 | `UCRT_FILENAME` 1건과 `copy_ucrt_path` 5건은 모두 심벌 표의 문자열 영역에 있다. 후자 5건은 함수 자체, 초기화 블록, 초기화 보조 함수, 반환값 보관 변수, 일회성 초기화 변수다. |
| 실행 중 이름 조회 | `dlsym`을 직접 호출하는 코드 8곳에서 조회할 이름을 각각 확인했다. AppleVirtualPlatform 관련 이름 6개, AuthKit 관련 이름 2개로 조사 대상과 일치한 것은 없었다. |
| 주소를 담은 포인터 | 로더가 이미지 주소를 보정하는 3,164건 중 233건은 함수 시작점을 가리켰다. 두 대상의 주소를 가리키는 항목은 각각 0건이었다. |
| 초기화 블록 | 블록 본체를 가리키는 포인터는 1건이었다. 블록을 사용하는 코드는 `copy_ucrt_path.cold.1`에 있다. 경로 반환값과 초기화 변수의 참조는 이 함수 계열 내부에서만 보였다. |
| 다른 라이브러리 | 직접 의존하는 라이브러리 18개의 가져오기 항목 12,486건에 두 대상 이름이 없었다. 주 프로그램의 Objective-C 메타데이터와 초기화 목록에서도 이름이 발견되지 않았다. |

`copy_ucrt_path`가 호출되면 보조 함수가 초기화 블록을 준비한다. **블록을 가리키는 포인터는 누가 최초로 `copy_ucrt_path`를 호출하는지 알려 주지 않는다.** [Apple의 동적 라이브러리 개요](https://developer.apple.com/library/archive/documentation/DeveloperTools/Conceptual/DynamicLibraries/100-Articles/OverviewOfDynamicLibraries.html)와 [이름으로 심벌을 찾는 과정](https://developer.apple.com/library/archive/documentation/DeveloperTools/Conceptual/DynamicLibraries/100-Articles/DynamicLibraryDesignGuidelines.html)을 기준으로 외부에 공개된 이름과 그 주소를 실제로 사용하는 코드를 구분했다.

## 다른 프로그램에서 참조하는가

- 시스템 실행 파일·라이브러리 후보 중 Intel 부분을 읽을 수 있었던 3,405개를 조사했다. Intel 공유 캐시 본체와 분할 파일 7개도 모두 확인했다. 캐시 합계는 4,979,720,192바이트다.
- `UCRT_FILENAME`, `copy_ucrt_path`, `ucrt.pem`, `MobileActivation/ucrt`를 ASCII와 UTF-16LE로 찾았다. 네 이름 가운데 하나라도 나온 파일은 `mobileactivationd` 한 개였다. 대조용 `SecCertificateCreateWithData`는 일반 파일 49개와 캐시 7개 모두에서 검출됐다.
- 파일 8개와 디렉터리 1개는 읽기 권한 제한이 있었다. `/System/Library/SystemExtensions`는 조사 가능한 실디렉터리로 확인되지 않았다. 검색 범위는 [폴더별 집계](../data/intel_ucrt_consumer_inventory.json)에 기재했다. 사용자 설치 앱, 임의로 생성하는 이름, 압축된 이름, 관찰하지 못한 런타임 연결까지 배제하지 않는다.

## 실제로 조회·저장을 요청하는 코드

| 대상 함수 | 직접 호출 지점 | 확인한 호출자 |
| --- | ---: | --- |
| `copyUCRT` | 6 | UCRT 백그라운드 처리 블록 2곳, DCRT 백그라운드 처리 블록 1곳, DCRT 발급, 클라이언트 인증서 발급, 증명 정보 구성 코드 각 1곳 |
| `storeUCRT` | 2 | UCRT 백그라운드 처리 블록 1곳과 활성화 정보 처리 메서드 1곳 |
| `copy_ucrt_path` | 0 | 위 조회·저장 코드와의 연결도 확인되지 않았다. |

정확한 함수명은 [직접 호출자와 내부 변수 참조 목록](../data/intel_ucrt_indirect.json)에 기록했다. 이 숫자는 코드상의 호출 위치 수다.

## 현재 Mac에서 확인한 파일과 기록

1. **macOS 경로** · 일반 시동 분기의 계산 결과는 `/System/Library/Caches/MobileActivation/ucrt`다. 상위 폴더에는 항목이 하나 있었고 이름에 `ucrt`가 없었다. 계산된 경로, 같은 폴더의 `ucrt.pem`, `ucrt/ucrt.pem` 모두 경로 조회에서 `ENOENT`가 반환됐다. [관리자 검사 시점의 경로 참조 16건](35_system_container_scope.md)에도 `ucrt.pem`은 없었다.
2. **기존 로그** · 30일 범위를 요청해 UCRT 관련 기록 12건을 확인했다. 두 심벌, `ucrt.pem`, 캐시 상대경로가 포함된 기록은 0건이었다. `copyUCRT` 문구 1건은 긴 이름 `copyUCRTVersionInfoWithCompletionBlock:`의 일부였다. 이 메서드는 `copyUCRTVersionInformation`을 통해 브리지로 이어지는 코드가 있다. 로그 한 건으로 인증서를 읽거나 저장했다고 판정하지 않았다. 시계 조정 경고가 있어 전체 기간 보존을 확정할 수 없다.
3. **T2 쪽 경로** · [두 bridgeOS 배포본의 저장·조회 흐름](29_bridgeos_ucrt_delivery.md)과 [상대경로 확인 결과](30_bridgeos_ucrt_path.md)를 대조했다. 해당 빌드의 `storeUCRT`와 `copyUCRT`가 사용하는 위치는 bridgeOS 시스템 컨테이너의 데이터 폴더 아래 `Library/activation_records/ucrt.pem`이다. macOS의 캐시 경로와 연결하지 않았다.

**판정** · 설치된 코드와 기존 기록에서 확인한 수치는 CONFIRMED다. 이 기기에서도 T2가 같은 방식으로 파일을 처리할 가능성은 INFERRED다. 간접 호출자의 존재, 기기에서 실제 사용한 절대경로와 말단 인증서 지문은 UNKNOWN이다. 이번 검사에서는 프로세스에 연결하거나 브리지에 새 요청을 보내지 않았다. 활성화 레코드와 인증서 파일 내용도 읽지 않았다.

[로그와 검사 한계](../data/intel_ucrt_indirect_observations.json) · [간접 참조 검사](../references/check_intel_ucrt_indirect.py) · [다른 프로그램 대조](../references/check_intel_ucrt_consumers.py) · [미확인 항목](09_unverified_items.md) · [목차](../README.md) · [비교 화면](../index.html)
