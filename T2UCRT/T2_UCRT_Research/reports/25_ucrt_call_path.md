# 25  mobileactivationd의 UCRT 직접 호출과 인증서 입력 출처

2026년 12월 22일 · MacBookPro15,1 · Apple T2 · macOS 15.7.4 (24G517) · Intel x86_64

> [28번 후속 조사](28_ucrt_pem_sources.md)에서 이 Mac의 `mobileactivationd`에 중간 CA와 루트 인증서 원문이 PEM으로 들어 있음을 확인했다. 세 인증서의 직접 호출자는 ARM용 macOS 코드에서 확인됐다. 아래 Intel용 검사에서는 실제 호출이 확인되지 않았다.

**설치된 프로그램에서 직접 호출되는 함수는 `CTEvaluateUcrtTestRoot`로 확인됐다.** `CTEvaluateUcrt` 자체로 직접 연결되는 호출은 0곳이었다. 두 함수 중 하나가 이 Mac의 실제 인증서를 처리한 순간은 **UNKNOWN**이다.

## 설치 파일과 실행 기록의 구분

[지난 조사](24_ucrt_caller.md)에서는 두 함수의 구현을 찾았다. 이번에는 Apple 서명을 다시 검증하고 같은 파일의 Intel용 코드에서 직접 호출 대상을 확인했다. `/usr/libexec/mobileactivationd` 전체의 SHA-256은 이전 조사와 동일하다.

`367d0930ec2212629b33cbfeb430f046569e0a28f50e3776dea3881cc972e50d`

| 호출 대상 | Intel용 구현 | 직접 호출 지점 | 확인한 직접 호출자 |
| --- | --- | --- | --- |
| `CTEvaluateUcrt` | 있음 | 0곳 | 미확인 |
| `CTEvaluateUcrtTestRoot` | 있음 | 1곳 | `evaluateUCRTTrust` |
| `evaluateUCRTTrust` | 있음 | 1곳 | `evaluateUCRTTrustWithCerts` |
| `evaluateUCRTTrustWithCerts` | 있음 | 0곳 | 미확인 |

**CONFIRMED** · Apple 개발 도구 `otool`과 `llvm-objdump`의 집계가 일치했다. 설치 파일의 함수 경계 및 직접 분기의 목적지도 대조했다. 호출 지점 수로 실행 횟수를 알 수 없다. 상위 호출을 찾지 못한 경우에는 간접 호출, 외부 코드 또는 사용되지 않는 코드 등의 가능성이 남는다.

[Apple XNU의 CoreTrust 선언](https://github.com/apple-oss-distributions/xnu/blob/43a90889846e00bfb5cf1d255cdc0a701a1e05a4/EXTERNAL_HEADERS/CoreTrust/CTEvaluate.h#L162-L185)은 두 함수 모두 말단부터 시작하는 DER 인증서 바이트를 받는다고 설명한다. `TestRoot` 변형은 일반 배포용 루트도 사용할 수 있다. 이름만으로 기기의 신뢰 기준이나 테스트 모드 여부를 판정할 수 없다.

## 인증서 원문은 어디에서 오는가

**직접 확인 가능한 시작점은 상위 함수에 이미 전달된 인증서 객체 3개다.** 설치된 코드에서 이 함수가 세 객체를 순서대로 처리해 하나의 데이터를 구성하고 검증 함수에 전달하는 흐름을 확인했다.

1. `evaluateUCRTTrustWithCerts`가 각 인증서 객체에 [SecCertificateCopyData](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/trust/headers/SecCertificate.h#L80-L87)를 적용한다. 이 API는 기존 객체의 X.509 DER 표현을 반환한다.
2. 각각의 결과를 `appendData:`로 같은 데이터에 추가한다. 이 처리와 다음 검증 함수로의 직접 호출을 확인했다.
3. `evaluateUCRTTrust`에서 입력 데이터의 바이트와 길이를 얻는 처리가 있으며 `CTEvaluateUcrtTestRoot`로 직접 연결된다.

| 질문 | 판정 | 근거 |
| --- | --- | --- |
| 이 Mac의 말단 UCRT는 최초 어디서 받는가 | UNKNOWN | [Apple 증명 문서](https://support.apple.com/ko-kr/guide/security/sec97eb9e2f2/web)는 서버가 활성화 기록에서 ucrt를 찾는 과정을 설명한다. Intel macOS에서 위 객체를 처음 만드는 프로그램이나 원본 저장 위치는 지정하지 않는다. |
| 실제 중간 인증서가 FDRDC-UCRT-SUBCA인가 | UNKNOWN | [기존 공개 표본](../references/public/FDRDC-UCRT-SUBCA.der)은 해당 중간 CA다. 이번 검사의 Intel용 코드만으로 실제 객체의 이름이나 해시를 확인할 수 없다. |
| 두 인증서가 서버 응답에서 함께 오는가 | UNKNOWN | 상위 함수에 도달하기 전의 입력 경로가 확인되지 않았다. 네트워크 응답, 로컬 사본, 다른 서비스 제공 중 특정 경로로 확정할 근거가 없다. |
| 기존 재발급 요청이 이 코드를 실행했는가 | UNKNOWN | 재발급을 요청한 이벤트와 검증 함수를 연결하는 실행 기록을 찾지 못했다. |

[Apple의 T2 문서](https://support.apple.com/ko-kr/guide/security/sec0f8dfd030/web)는 시동 전 펌웨어의 활성화 인증서 확인과 복구용 OS의 서버 요청을 설명한다. 해당 인증서가 위 UCRT 입력이라고 명시하지 않는다. [Apple Silicon에서의 기기 반환 절차](https://support.apple.com/ko-kr/guide/security/sec1f90fbad1/web)를 Intel T2에 그대로 적용하지 않았다.

## 현재 Mac에서 추가로 확인한 두 가지

**통합 로그** · 일반 사용자가 열람할 수 있는 `mobileactivationd`의 기존 기록을 30일 범위로 요청했다. 관련 기록 12건 중 7건에 재발급 요청 문구가 있었다. 두 CoreTrust 함수명과 두 상위 함수명, 중간 CA명, SEP 루트명은 각각 0건이었다. 시스템과 사용자 진단 보고서의 최상위 폴더에도 해당 프로그램 이름으로 시작하는 조사 대상 보고서는 없었다. 시계 조정 경고가 있었고 30일 전체의 보존은 확인되지 않았다. 함수명이 로그에 없더라도 실행 가능성은 남는다.

**공개 표본 대조** · 같은 Mac의 Security API로 기존 iPhone 7 말단 805바이트, 중간 CA 539바이트, SEP 루트 504바이트를 각각 DER로 변환해 메모리에서 합쳤다. 1,848바이트가 됐고 각각의 원본을 직접 연결했을 때와 SHA-256이 일치했다. 이 수치는 기존 표본에만 적용한다.

`323af00982df6dcddd82bf09662d2021e5d1e5474f987df9d5bd7c41da708366`

## 검사 범위와 자료

실행 중인 인증 서비스에 연결하지 않았으며 호출 인자나 개인키, 활성화 레코드를 수집하지 않았다. 기기 인증이나 재발급을 새로 요청하지 않았다. 시스템 설정, 신뢰 목록 및 설치 파일을 변경하지 않았다. 검사 코드는 연구 폴더에 보관했으며 로그 원문과 기기 식별값은 저장하지 않았다.

[검증 데이터](../data/ucrt_call_path.json) · [설치본 집계 코드](../references/check_ucrt_calls.py) · [표본 DER 대조 코드](../references/check_ucrt_der_inputs.m) · [이전 보고서](24_ucrt_caller.md) · [미확인 항목](09_unverified_items.md) · [목차](../README.md) · [비교 화면](../index.html)
