# 28  브리지 응답과 세 인증서의 출처

> [29번 후속 조사](29_bridgeos_ucrt_delivery.md)에서 두 bridgeOS 배포본의 검증 함수와 응답 경로를 확인했다. 이 Mac의 진단 메타데이터는 23P3120을 가리킨다. 실제 반환 인증서의 지문은 미확인이다.

2026년 12월 22일 · MacBookPro15,1 · Apple T2 · macOS 15.7.4 (24G517) · Intel x86_64

**이 Mac의 `/usr/libexec/mobileactivationd`에서 FDRDC-UCRT-SUBCA와 SEP Root CA 인증서 원문을 모두 확인했다.** 두 인증서는 Intel용 코드와 ARM용 코드에 각각 PEM으로 들어 있다. 이 Mac의 브리지 응답으로 만든 객체가 `evaluateUCRTTrustWithCerts`에 전달됐는지는 **UNKNOWN**이다.

## 세 자리의 역할과 출처

| 검증 입력 | 이 맥북의 Intel용 코드 | 같은 파일의 ARM용 macOS 코드에서 확인한 출처 |
| --- | --- | --- |
| 1 · 기기 말단 | **INFERRED** · 브리지 응답 인증서가 해당 체인의 기기 UCRT라면 이 자리에 해당한다. 실제 전달은 미확인이다. | **CONFIRMED** · 저장 요청에 들어온 PEM의 첫 번째 인증서로 객체를 만든다. |
| 2 · 중간 CA | **CONFIRMED** · FDRDC-UCRT-SUBCA 원문이 내장돼 있다. 실제 사용 여부는 미확인이다. | **CONFIRMED** · PEM에 두 장 이상 있으면 두 번째 인증서로 만든다. 한 장만 있을 때는 내장 중간 CA를 가져오는 경로가 있다. |
| 3 · 루트 CA | **CONFIRMED** · SEP Root CA 원문이 내장돼 있다. 세 번째 입력에서 공개키도 얻는다. 실제 사용 여부는 미확인이다. | **CONFIRMED** · 별도로 내장 루트를 선택한다. 세 번째 PEM 항목을 그대로 사용하는 흐름은 이 호출에서 관찰되지 않았다. |

표의 ARM용 결과는 일반 배포용 인증서를 선택하는 코드 경로에 관한 것이다. 입력에 두 번째 인증서가 있으면 그 인증서의 실제 신원은 입력 원문에 달려 있다. 두 번째 항목의 파싱 실패를 항목 부재와 같은 경우로 해석하지 않았다.

[Apple의 유니버설 바이너리 문서](https://developer.apple.com/documentation/apple-silicon/building-a-universal-macos-binary/)에 따르면 하나의 macOS 프로그램에 아키텍처별 코드가 함께 들어갈 수 있다. 현재 Mac은 Intel용 코드를 실행한다. 함께 배포된 `arm64e`는 macOS용이며 이 맥북 T2의 bridgeOS 실행 파일로 간주할 근거가 없다.

## 브리지 응답과 검증 입력의 연결

**Intel용 코드** · [27번 조사](27_bridge_ucrt_identity.md)에서 확인한 브리지 응답 처리 함수 `copyUCRT`는 응답의 데이터로 인증서 객체 한 개를 만든다. 직접 호출자 6곳을 다시 확인했다. 그중 한 곳이 `storeUCRT`도 호출한다. 그 지점에서 저장용 데이터는 호출자가 앞서 전달받은 별도 필드에서 읽는다. `copyUCRT`의 반환 객체를 그대로 저장 함수에 넘겼다는 증거는 찾지 못했다. 서로 다른 객체가 같은 인증서 바이트를 가질 가능성은 남는다.

**ARM용 macOS 코드** · `storeUCRT → verify_ucrt → evaluateUCRTTrustWithCerts`의 두 직접 호출을 확인했다. `verify_ucrt`는 저장할 PEM 데이터를 디코딩해 기기 인증서 객체를 새로 만든다. 중간 CA를 별도로 구할 때와 루트를 구할 때 모두 `copyRootCertificate`를 쓴다. 이름에 Root가 있어도 중간 CA를 반환하는 경우가 있다. 일반 배포용 분기에서 선택한 데이터가 아래 두 PEM과 연결되는 것을 확인했다. 같은 파일의 ARM용 `copyUCRT`는 이 검증 함수를 직접 호출하지 않는다.

| 직접 호출 또는 참조 | Intel x86_64 | macOS arm64e |
| --- | --- | --- |
| `verify_ucrt` 이름의 함수 정의 | 찾지 못함 | 확인 |
| `evaluateUCRTTrustWithCerts` 직접 호출 지점 | 0곳 | 1곳, `verify_ucrt` 안에 있음 |
| `copyUCRT`에서 세 인증서 검증 함수로 직접 호출 | 0곳 | 0곳 |
| 두 공개 CA의 PEM 원문 | 각각 1개 | 각각 1개 |

두 Apple 개발 도구의 직접 호출 집계가 일치했다. 호출 지점 수는 실행 횟수가 아니다. [26번 간접 호출 조사](26_ucrt_indirect_sources.md)에서도 Intel용 검증 함수에 실제로 전달된 객체를 확인하지 못했다.

## 세 번째 자리가 루트라고 판단한 근거

Intel용 검증 함수는 입력 세 개에서 차례대로 DER를 복사한 뒤 세 번째 객체에 [SecCertificateCopyKey](https://developer.apple.com/documentation/security/seccertificatecopykey%28_%3A%29)를 사용한다. 여기서 얻은 공개키는 별도 데이터로 다음 함수에 전달된다. [Apple의 CoreTrust 공개 선언](https://github.com/apple-oss-distributions/xnu/blob/43a90889846e00bfb5cf1d255cdc0a701a1e05a4/EXTERNAL_HEADERS/CoreTrust/CTEvaluate.h#L162-L185)은 DER 목록의 첫 항목이 말단이고 별도 키 인수가 루트 공개키라고 설명한다. 이 결과는 기기·중간·루트 순서와 일치한다. 이 코드가 어떤 입력으로 실행됐는지는 알 수 없다.

## 이 Mac에서 찾은 두 인증서 원문

Apple 서명을 두 아키텍처 모두에서 확인했다. 전체 설치 파일의 SHA-256은 [25번 조사](25_ucrt_call_path.md) 때와 같았다.

`367d0930ec2212629b33cbfeb430f046569e0a28f50e3776dea3881cc972e50d`

| 인증서 | 설치 파일의 데이터 이름 | DER 길이 | DER SHA-256 |
| --- | --- | --- | --- |
| [FDRDC-UCRT-SUBCA](../references/public/FDRDC-UCRT-SUBCA.der) | `UCRTSubCAPEM` | 539바이트 | `cbcb453fc59c36f7edef85c6cb2098bf61bc86d6c71c04c342898e4d8fa53e8d` |
| [SEP Root CA](../references/public/SEP-Root-CA.der) | `UCRTRootCAPEM` | 504바이트 | `d1df8200f3894ee996f377df763b0a168fd96c58c03ec9b05fa56479c0e8c9e7` |

링크한 파일은 기존 공개 아카이브에서 받은 연구용 사본이다. 이번에 설치 파일에서 읽어 디코딩한 결과와 각 바이트가 동일하다.

1. [24번 검사](24_ucrt_caller.md)는 연속된 바이너리 DER와 공개키를 대조했다. [PEM 형식](https://www.rfc-editor.org/rfc/rfc7468.html#section-5.1)은 인증서 바이트를 텍스트로 인코딩한다. 두 아키텍처 모두 해당 DER 전체가 연속으로 나온 횟수는 0이었지만 PEM을 디코딩하면 두 원문을 모두 얻었다.
2. 각 PEM의 Base64 디코딩 결과와 OpenSSL의 X.509 DER 출력, 연구용 사본을 서로 비교했다. 두 아키텍처에서 네 건 모두 일치했다.
3. 독립적으로 각 아키텍처의 PEM 블록 23개에서 해당 인증서를 각각 한 장씩 식별했다. 내장 루트의 자체 서명과 중간 CA의 서명, 기존 iPhone 7 말단의 서명을 확인했다. 이 실험에서는 현재 T2의 말단을 확보하지 못했다.

[23번 오프라인 실험](23_ca_sources.md)에서 기본 신뢰 평가가 빠진 인증서를 자동으로 보충하지 못한 결과와 양립한다. 개별 프로그램에 내장된 인증서와 시스템 전체에서 공통으로 쓰는 신뢰 저장소는 범위가 다르다.

## 확인 범위와 재검증

기존 설치 파일과 공개 표본만 읽었다. 브리지 요청, 실행 중인 프로세스 연결, 활성화 레코드·개인키 조회, 설정 변경은 하지 않았다. 실제 브리지 인증서와 검증 첫 입력의 DER 또는 지문을 함께 관찰하지 않아 두 인증서의 동일성은 판정할 수 없다. 지문이 같더라도 같은 메모리 객체가 전달됐는지는 별도 문제다.

[재검사 코드](../references/check_ucrt_pem_sources.py)는 Apple 서명, 공개 PEM과 DER의 동일성, 직접 호출 수를 대조한다. 분기별 입력 출처와 공개 표본 서명 대조는 [검증 결과](../data/ucrt_pem_sources.json)의 `additional_checks`에 따로 기록했다.

[미확인 항목](09_unverified_items.md) · [목차](../README.md) · [비교 화면](../index.html)
