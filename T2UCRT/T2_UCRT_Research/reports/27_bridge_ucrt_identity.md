# 27  브리지 서비스의 이름과 응답 인증서의 식별

> [29번 후속 조사](29_bridgeos_ucrt_delivery.md)에서 두 bridgeOS 배포본의 검증 함수와 응답 경로를 확인했다. 이 Mac의 진단 메타데이터는 23P3120을 가리킨다. 실제 반환 인증서의 지문은 미확인이다.

2026년 12월 22일 · MacBookPro15,1 · Intel T2 · macOS 15.7.4 (24G517)

> [28번 후속 조사](28_ucrt_pem_sources.md)에서 이 Mac의 `mobileactivationd`에 중간 CA와 루트 인증서 원문이 PEM으로 들어 있음을 확인했다. 세 인증서의 직접 호출자는 ARM용 macOS 코드에서 확인됐다. 아래 Intel용 검사에서는 실제 호출이 확인되지 않았다.

**이 Mac의 코드와 기록에서 확인한 브리지 서비스 이름은 `com.apple.mobileactivationd.bridge`다.** 설치된 프로그램에서 UCRT 관련 함수가 브리지 응답 데이터로 인증서 한 장을 만드는 코드를 확인했다. 실제 응답 인증서의 신원과 세 인증서를 받는 검증 함수로의 전달 여부는 미확인이다.

| 조사 항목 | 판정 | 판단 근거 |
| --- | --- | --- |
| 브리지 서비스 식별자 | CONFIRMED | 클라이언트의 서비스 선택과 요청을 받는 코드가 같은 이름을 참조한다. 이 Mac의 원격 서비스 검색 기록에도 같은 이름이 있었다. |
| T2의 bridgeOS에서 응답한 실행 파일 | UNKNOWN | macOS 쪽 서비스 이름으로 상대편 프로세스의 실행 파일이나 특정 이벤트의 응답 주체를 확정할 수 없다. |
| 생성되는 인증서의 의도된 용도 | INFERRED | UCRT를 가져오는 것으로 명명된 함수에서 응답 데이터를 X.509 인증서로 만드는 코드가 확인됐다. |
| 이번 기기의 응답이 실제 UCRT인지 | UNKNOWN | 응답 원문과 인증서 확장, 발급자, 지문을 직접 관찰하지 않았다. |
| `evaluateUCRTTrustWithCerts`로 전달되는지 | UNKNOWN | 직접 호출이나 동일한 객체를 넘겼다는 증거, 실행 기록을 찾지 못했다. |

## 서비스 이름을 확인한 방법

이 Mac의 `/usr/libexec/mobileactivationd`와 `/usr/libexec/remoted`의 Apple 서명을 확인했다. `mobileactivationd`의 SHA-256은 [24번 조사](24_ucrt_caller.md)와 같았다.

- macOS 쪽 서비스 등록 이름은 `com.apple.mobileactivationd`다. 이 프로그램의 로컬 서비스 등록 파일에 있는 `MachServices` 목록에는 브리지 이름이 없었다.
- `com.apple.mobileactivationd.bridge`는 권한 항목과 대기열 이름에도 있었다. 그 두 사실만으로 서비스 이름이라고 판단하지 않았다. 클라이언트가 서비스 선택에 사용하는 문자열과 서버용 수신 코드가 참조하는 문자열을 별도로 대조해 일치함을 확인했다.
- 원격 연결 처리에는 BridgeOS와 [Apple XPC](https://developer.apple.com/documentation/xpc) 관련 코드가 있었다. 이 기기에서 실제로 가동된 bridgeOS 쪽 프로세스 자체는 조사하지 않았다.

## 응답 인증서의 판정

설치된 Intel용 프로그램에 포함된 UCRT 관련 함수에서 브리지 응답이 사전 형식인지 확인하고 데이터 항목을 가져와 [SecCertificateCreateWithData](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/trust/headers/SecCertificate.h#L67-L87)에 전달하는 흐름을 확인했다. 이 API는 DER로부터 X.509 인증서를 만든다. X.509 객체 생성만으로 UCRT 정책을 통과했거나 특정 발급자의 인증서라고 볼 수 없다.

[Apple UCRT 정책](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/OSX/sec/Security/SecPolicy.c#L4193-L4208)은 말단에서 `1.2.840.113635.100.10.1` 표지를 확인하고 중간 CA에는 별도 조건을 적용한다. 브리지 응답을 처리하는 함수를 직접 호출하는 6곳 중 1곳에서 이 말단 표지의 참조를 확인했다. 해당 함수 안에서는 **표지 참조에서 인증서 생성 호출로 이어지는 흐름**이 확인됐다. 같은 호출자에서 인증서를 만든 뒤 그 표지를 참조하는 경로는 확인되지 않았다. 이 표지가 브리지 응답에서 실제로 읽혔다는 근거로 사용하지 않았다.

## 세 장을 받는 검증 함수와의 관계

| 브리지 응답 처리 | 세 인증서 검증 |
| --- | --- |
| 응답에 포함된 데이터로 인증서 한 장을 만드는 경로 | 이미 만들어진 인증서 객체 세 장에서 DER를 꺼내 이어 붙이는 경로 |
| 응답 인증서의 발급자가 FDRDC-UCRT-SUBCA인지, SHA-256 지문이 무엇인지는 미확인 | [25번 직접 호출 조사](25_ucrt_call_path.md)와 [26번 간접 호출 조사](26_ucrt_indirect_sources.md)에서 상위 호출자 미확인 |

이번에도 두 경로를 잇는 직접 호출은 확인되지 않았다. 실행 도중 다른 코드가 같은 객체를 전달할 가능성까지 배제할 수는 없다. [CoreTrust 선언](https://github.com/apple-oss-distributions/xnu/blob/43a90889846e00bfb5cf1d255cdc0a701a1e05a4/EXTERNAL_HEADERS/CoreTrust/CTEvaluate.h#L162-L185)은 말단부터 시작하는 인증서 입력 형식을 설명한다. [Apple의 서버 증명 문서](https://support.apple.com/ko-kr/guide/security/sec97eb9e2f2/web)와 [T2 시동 보안 문서](https://support.apple.com/ko-kr/guide/security/sec0f8dfd030/web)에도 위 두 코드 경로를 연결하는 설명은 없다.

## 이 Mac에 남은 로그와 조사 한계

| 프로그램 | 요청한 범위 | 확인한 결과 |
| --- | --- | --- |
| `remoted` | 최근 1일 | 서비스 이름 전체가 일치하는 이벤트 38건. 같은 이벤트에 UCRT, CA 이름 또는 검증 함수명이 등장한 건수 0건 |
| `mobileactivationd` | 최근 30일 | UCRT 문구 12건, BridgeOS 문구 5건. 브리지 서비스 이름 전체와 검증 함수명은 각각 0건 |

`remoted(8)`은 원격 기기와 서비스를 찾는 데몬으로 설명된다. 38건은 서비스 이름이 기록된 횟수이며 인증서 수신 횟수나 성공 건수를 나타내지 않는다. 검색 기간이 서로 다르고 시스템 시계 조정 경고도 있었다. 보존된 기록으로 이벤트 간 인과관계를 판정하지 않았다.

기존 로그에서 필요한 항목만 집계했다. 로그 원문이나 개인 식별값을 보관하지 않았고 브리지에 요청을 보내거나 실행 중인 프로세스에 연결하지 않았다. 활성화 레코드·개인키를 읽지 않았고 신뢰 설정이나 시스템 파일을 변경하지 않았다.

[검증 결과와 로그 집계](../data/bridge_ucrt_identity.json) · [서명·이름·직접 호출 수 재검사 코드](../references/check_bridge_metadata.py) · [미확인 항목](09_unverified_items.md) · [목차](../README.md) · [비교 화면](../index.html)
