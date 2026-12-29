# 26  evaluateUCRTTrustWithCerts의 간접 호출과 인증서 객체의 출처

2026년 12월 22일 · MacBookPro15,1 · x86_64 · Apple T2 · macOS 15.7.4 (24G517)

> [28번 후속 조사](28_ucrt_pem_sources.md)에서 이 Mac의 `mobileactivationd`에 중간 CA와 루트 인증서 원문이 PEM으로 들어 있음을 확인했다. 세 인증서의 직접 호출자는 ARM용 macOS 코드에서 확인됐다. 아래 Intel용 검사에서는 실제 호출이 확인되지 않았다.

**이 Mac에서 간접 호출자를 특정할 증거는 찾지 못했다. 새로 확인된 경로는 브리지 응답의 데이터로 인증서 한 장을 만드는 코드다.** 그 객체가 세 장을 받는 검증 함수에 전달되는지 확인되지 않았다. 간접 호출이 실제로 존재하는지도 미확인이다.

## 코드에서 확인된 두 경로

| 구분 | 설치된 Intel용 코드에서 확인한 흐름 | 미확인 지점 |
| --- | --- | --- |
| 인증서 객체 생성 | UCRT 처리 함수가 브리지 응답을 받아 사전 형식의 데이터 항목을 확인한 뒤 `SecCertificateCreateWithData`에 전달한다. | 이 Mac에서 내려온 실제 바이트와 인증서 이름, 브리지 상대가 그 자료를 획득한 경로 |
| 인증서 검증 | `evaluateUCRTTrustWithCerts`는 이미 전달된 인증서 객체 3개에서 각각 DER를 복사해 이어 붙인다. [25번 검사](25_ucrt_call_path.md)에서 이후 두 단계의 직접 호출을 확인했다. | 이 함수에 세 객체를 제공한 프로그램이나 함수, 실제 호출 시점 |

**CONFIRMED** · Apple의 [SecCertificate.h](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/trust/headers/SecCertificate.h#L67-L87)는 `SecCertificateCreateWithData`가 DER를 받아 인증서를 만들고 `SecCertificateCopyData`가 인증서에서 DER를 반환한다고 명시한다. 두 경로에서 데이터가 각각 반대 방향으로 변환된다. 객체 생성 코드에서 검증 함수로 이어지는 직접 호출이나 동일 객체임을 보여 주는 기록은 확인하지 못했다.

**INFERRED** · 브리지 응답을 처리하는 코드에서 원격 서비스 연결, [XPC](https://developer.apple.com/documentation/xpc) 통신, BridgeOS 관련 참조를 확인했다. 이 Mac은 Apple T2와 iBridge 23.16.13120.0.0,0을 보고했다. T2 측 서비스가 그 응답을 제공할 가능성이 있으나 실제 연결 상대와 응답은 관찰하지 않았다. 이 단서만으로 Apple 서버에서 직접 받았다거나 T2에 세 장 모두 저장돼 있다고 판단할 수 없다.

## 함수 포인터와 이름 참조 확인

`/usr/libexec/mobileactivationd`의 Apple 서명을 검증했다. 파일 SHA-256은 [24번 검사](24_ucrt_caller.md)와 같았다. 실제 Mac의 x86_64 부분을 기준으로 아래 항목을 구분했다.

| 대조 항목 | 결과 |
| --- | --- |
| 함수 정의와 외부에 노출된 이름 | 각각 1건. [Apple 동적 링킹 설명](https://developer.apple.com/library/archive/documentation/DeveloperTools/Conceptual/DynamicLibraries/100-Articles/DynamicLibraryUsageGuidelines.html)에 따르면 이름을 내보내는 것과 이를 찾고 사용하는 단계는 별개다. |
| 이름 문자열을 가리키는 코드 | 9곳 모두 같은 함수 안에 있었다. 함수 본체를 가리키는 포인터로 집계하지 않았다. |
| 이름을 동적으로 조회하는 호출 | 프로그램 안의 이름 조회 8곳을 대조했다. 대상 문자열을 참조하는 함수와 겹치는 곳은 없었다. |
| 함수 시작점을 가리키는 참조 | 직접 호출·직접 점프, 명령 위치 기준 주소 참조와 동적 로더가 보정하는 포인터에서 각각 0건 |
| Objective-C 메타데이터·초기화 목록 | 대상 이름 0건 |
| 대조 검사 | 로더의 주소 보정 항목 3,164건 중 다른 함수 시작점에 연결되는 233건을 식별했다. 이전에 확인된 하위 검증 함수 두 곳의 직접 호출도 재확인했다. |

이름이 노출된 함수라도 제품 실행 경로에서 사용되지 않을 수 있다. 실행 중 조합한 이름, 계산한 함수 포인터, 검사하지 않은 구성요소 또는 다른 실행 환경은 이 검사로 배제할 수 없다.

## 그 밖의 대조 범위

- **Apple 프로그램 6개** · `mobileactivationd`, `findmydeviced`, `trustd`, `securityd`, `fairplaydeviceidentityd`, `bosUpdateProxy`의 Apple 서명을 검증하고 대상 함수 이름을 대조했다. 이름은 `mobileactivationd`에만 있었다. 이 결과는 이름의 존재 여부에 한정한다.
- **시스템 공유 캐시 7개** · 대상 이름의 연속 ASCII 및 UTF-16LE 표현은 0건이었다. 대조용 `SecCertificateCopyData` 이름은 7개 모두에서 확인됐다.
- **공개 소스 21,087개 파일** · [XNU](https://github.com/apple-oss-distributions/xnu/tree/43a90889846e00bfb5cf1d255cdc0a701a1e05a4) 5,502개와 [Security](https://github.com/apple-oss-distributions/Security/tree/69137e520532e175818418ad240a16f56684e8ad) 15,585개 파일에서 두 상위 함수 이름을 찾지 못했다. XNU의 [CoreTrust 선언](https://github.com/apple-oss-distributions/xnu/blob/43a90889846e00bfb5cf1d255cdc0a701a1e05a4/EXTERNAL_HEADERS/CoreTrust/CTEvaluate.h#L162-L185)은 검증 입력 형식을 설명한다.
- **통합 로그** · 30일 범위를 요청해 현재 접근 가능한 `mobileactivationd`의 관련 기록 12건을 재확인했다. 재발급 요청 문구가 7건 있었다. 같은 이벤트에서 검증 함수 이름, 브리지, XPC 또는 두 CA의 이름이 함께 발견된 건수는 0건이다. 시계 조정 경고와 로그 보존 한계가 있어 호출이 일어나지 않았다고 판정할 수 없다.

## 세 객체의 최초 출처

| 객체 | 현재 판정 |
| --- | --- |
| 기기 UCRT | **UNKNOWN** · 브리지 응답에서 한 장을 만드는 경로를 확인했다. 이 객체와 해당 검증의 말단을 연결하지 못했다. |
| 중간 CA | **UNKNOWN** · 브리지 응답에서 중간 CA를 가져온다는 증거와 실제 이름이 FDRDC-UCRT-SUBCA라는 근거가 없다. |
| 루트 CA | **UNKNOWN** · 설치 파일에서 SEP Root CA 공개키가 확인된 사실과 전체 루트 인증서 객체가 어디서 왔는지는 서로 다른 문제다. |

[Apple의 서버 증명 문서](https://support.apple.com/ko-kr/guide/security/sec97eb9e2f2/web)와 [T2 활성화 잠금 문서](https://support.apple.com/ko-kr/guide/security/sec0f8dfd030/web)도 위 세 객체의 공급 경로를 지정하지 않는다. `findmydeviced`에 대해 확인한 역할은 재발급 요청이다.

검사 중 기기 인증이나 재발급을 요청하지 않았다. 실행 중인 프로세스에 연결하지 않았고 브리지 응답, 활성화 레코드, 개인키, 원문 로그를 수집하지 않았다. 시스템 설정 변경은 없었다.

[전체 검사 결과](../data/ucrt_indirect_sources.json) · [프로그램·공유 캐시 이름 대조 코드](../references/check_ucrt_name_sources.py) · [미확인 항목](09_unverified_items.md) · [목차](../README.md) · [비교 화면](../index.html)
