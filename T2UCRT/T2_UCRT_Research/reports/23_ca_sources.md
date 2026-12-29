# 23  macOS가 UCRT 검증에 사용하는 상위 인증서의 출처

2026년 12월 22일 · MacBookPro15,1 · Intel T2 · macOS 15.7.4 (24G517)

> [28번 후속 조사](28_ucrt_pem_sources.md)에서 이 Mac의 `mobileactivationd`에 중간 CA와 루트 인증서 원문이 PEM으로 들어 있음을 확인했다. 세 인증서의 직접 호출자는 ARM용 macOS 코드에서 확인됐다. 아래 Intel용 검사에서는 실제 호출이 확인되지 않았다.

**이 맥북에서 기존 iPhone 7 UCRT를 검증할 때 FDRDC-UCRT-SUBCA는 검사를 요청한 프로그램의 입력에서, SEP Root CA는 같은 프로그램이 해당 검사에 지정한 신뢰 기준에서 왔다.** 두 CA를 생략하면 macOS가 빠진 인증서를 자동으로 보충하지 않았다. 이 Mac의 T2가 실제로 사용하는 체인과 원문 공급 경로는 **UNKNOWN**이다.

## 직접 확인한 원문 이동 경로

| 단계 | 검사에 사용한 데이터 | macOS에서 확인한 결과 |
| --- | --- | --- |
| 검사 프로그램이 파일을 읽음 | [기존 iPhone 7 표본 설명](04_x509_analysis.md), [중간 CA 539바이트](../references/public/FDRDC-UCRT-SUBCA.der), [루트 504바이트](../references/public/SEP-Root-CA.der) | 각 DER의 SHA-256을 기준값과 대조한 후 인증서 객체를 만들었다. 두 CA는 공개 아카이브의 연구용 사본이다. |
| 인증서 목록을 전달 | `SecTrustCreateWithCertificates`에 말단과 중간 CA 입력 | 검사 객체의 입력 목록을 다시 읽어 두 인증서의 지문을 확인했다. |
| 해당 검사의 신뢰 기준을 지정 | `SecTrustSetAnchorCertificates`로 SEP 루트 지정 | 사용자 지정 신뢰 기준 목록을 다시 읽어 루트 지문을 확인했다. 다른 평가와 시스템 설정에는 적용하지 않았다. |
| UCRT 정책으로 평가 | `SecTrustEvaluateWithError` 실행 후 `SecTrustCopyCertificateChain` 조회 | 말단·중간 CA·루트 순서로 반환됐다. 각 지문은 입력과 일치했다. 평가 전후 입력과 별도 지정 루트 목록도 동일했다. |

이 흐름은 이번 실험의 출처를 보여 준다. Apple의 실제 활성화 프로그램이 연구 폴더를 읽는다는 의미는 없다.

## 입력을 하나씩 바꿔 본 결과

**CONFIRMED** · 기존 iPhone 7 말단을 고정했다. 아래 8개 조건마다 키체인 검색 허용·차단, 표본 유효기간 내인 2018년 11월 29일·조사일을 조합해 UCRT 정책으로 32건을 검사했다. 조건별 결과는 두 시점과 두 검색 설정에서 같았다. 네트워크를 통한 발급자 인증서와 폐지 정보 조회는 모두 껐다.

| 프로그램이 입력한 인증서 | 이번 검사에 별도로 지정한 신뢰 루트 | 반환된 체인 | UCRT 결과 |
| --- | --- | --- | --- |
| 말단 | 없음 | 말단 | 실패 |
| 말단 | SEP 루트 | 말단 | 실패 |
| 말단·SEP 루트 | 없음 | 말단 | 실패 |
| 말단·SEP 루트 | SEP 루트 | 말단 | 실패 |
| 말단·중간 CA | 없음 | 말단·중간 CA | 실패 |
| 말단·중간 CA | SEP 루트 | 말단·중간 CA·SEP 루트 | 통과 |
| 말단·중간 CA·SEP 루트 | 없음 | 말단·중간 CA·SEP 루트 | 실패 |
| 말단·중간 CA·SEP 루트 | SEP 루트 | 말단·중간 CA·SEP 루트 | 통과 |

루트 원문을 입력 목록에 포함한 것만으로는 신뢰가 성립하지 않았다. 반대로 루트를 신뢰하도록 지정해도 중간 CA를 생략하면 체인이 연결되지 않았다. 조사일의 정책 통과는 기존 말단의 유효기간 연장이나 서버 승인을 의미하지 않는다. [기본 X.509와 UCRT의 유효기간 처리 차이](12_ucrt_policy.md)도 함께 참조할 수 있다.

**대조 검사** · [Apple 공식 배포 목록](https://www.apple.com/certificateauthority/)의 [WWDR G3 중간 인증서](../references/public/AppleWWDRCAG3.cer)만 기본 X.509 정책에 제공했다. 키체인 검색 설정과 무관하게 macOS가 `Apple Root CA`를 자동으로 추가해 2건 모두 통과했다. 이 검사는 시스템이 보유한 루트의 자동 보충을 관찰할 수 있는지 확인하는 용도다. 어느 시스템 목록이 그 루트를 제공했는지는 이 결과만으로 구별할 수 없다.

## Apple 공개 소스에서 확인한 후보 경로

**DOCUMENTED** · [SecTrust.c](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/OSX/sec/Security/SecTrust.c#L1808-L1819)는 호출자의 인증서 목록과 신뢰 루트, 검색 설정을 분리해 trustd 평가로 넘긴다. [SecTrustServer.c](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/trust/trustd/SecTrustServer.c#L218-L286)는 상위 인증서 후보 목록과 신뢰 기준 목록을 만든다. [경로 확장 코드](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/trust/trustd/SecTrustServer.c#L1047-L1074)에서는 신뢰 기준 후보와 그 밖의 상위 인증서 후보를 구분해 찾는다.

- **호출자 입력** · [메모리상의 인증서 검색](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/trust/trustd/SecCertificateSource.c#L809-L821)은 인증서의 발급자 이름과 일치하는 상위 인증서 후보를 찾는다. 이번 성공 조건에서는 두 CA 모두 검사 프로그램이 제공했다.
- **키체인 및 신뢰 저장소** · 검색 조건에 따라 키체인, Apple 내장 루트, 시스템 및 사용자 신뢰 목록 등을 후보로 사용한다. [이전 기본 루트 API 검사](22_ca_locations.md)의 170장과 이번 Apple 공통 루트 5장은 서로 다른 조회 결과이므로 건수를 합하지 않았다.
- **인증서에 명시된 발급자 주소** · [SecCAIssuerRequest.m](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/trust/trustd/SecCAIssuerRequest.m#L215-L267)은 CA Issuers 주소가 없으면 해당 경로를 종료한다. 주소가 있으면 허용된 조건에서 주소별 캐시와 다운로드를 사용할 수 있다. 이번 말단과 중간 CA의 DER에는 AIA 확장 `1.3.6.1.5.5.7.1.1`과 CA Issuers 식별자 `1.3.6.1.5.5.7.48.2`가 모두 없었다. 이 표본에서 읽을 수 있는 발급자 다운로드 URL은 없다. 별도 프로그램의 통신 경로까지 배제할 수는 없다.
- **정책 지문** · [UCRT 정책](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/OSX/sec/Security/SecPolicy.c#L4165-L4214)이 지정한 SEP 루트의 SHA-256은 [마지막 인증서의 지문을 비교하는 데 사용](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/trust/trustd/SecPolicyServer.c#L725-L737)한다. 이 정책에 중간 인증서의 고정 다운로드 URL이나 두 CA 원문을 가져올 파일 경로는 명시돼 있지 않다.

## 이 Mac의 Apple 공통 루트 5장

**CONFIRMED** · [SecTrustGetAppleAnchors](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/OSX/sec/Security/SecTrust.c#L3346-L3348)가 반환한 각 DER 길이와 SHA-256을 [SecAppleAnchor.c](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/OSX/utilities/SecAppleAnchor.c#L590-L606)의 C 배열 5개에서 계산한 값과 대조했다. 모두 일치했다.

| 이름 | DER 바이트 | SHA-256 앞 12자리 |
| --- | --- | --- |
| Apple Root CA | 1215 | `b0b1730ecbc7…` |
| Apple Root CA - G2 | 1430 | `c2b9b042dd57…` |
| Apple Root CA - G3 | 583 | `63343abfb89a…` |
| Apple Platform Backport RSA Root CA - G1 | 1402 | `fb3f6cf69467…` |
| Apple Platform Backport ECC Root CA - G1 | 556 | `eda23b3f224f…` |

두 CA는 이 목록에 없었다. [Apple의 테스트 프로그램](13_ucrt_input_provenance.md)은 번들에 포함된 별도의 테스트 체인을 사용한다.

## 판정 범위와 재현

검사한 정책은 macOS SecTrust의 UCRT 정책 `1.2.840.113635.100.1.72`다. [CoreTrust의 CTEvaluateUcrt 선언](https://github.com/apple-oss-distributions/xnu/blob/43a90889846e00bfb5cf1d255cdc0a701a1e05a4/EXTERNAL_HEADERS/CoreTrust/CTEvaluate.h#L162-L171)은 말단부터 시작하는 DER 입력을 설명한다. 이 선언과 [Apple의 서버측 증명 설명](https://support.apple.com/ko-kr/guide/security/sec97eb9e2f2/web)으로는 이 Mac의 T2 시동 과정이 어느 경로로 두 CA 원문을 얻는지 확인할 수 없다. 설치된 Security 버전은 61439.140.12.702.1이며 비교한 공개 소스는 61439.140.12다.

실험에 Apple 공개 소스에 선언된 비공개 인터페이스(SPI) 네 개를 사용했다. [검색 허용 설정과 조회](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/trust/headers/SecTrustPriv.h#L353-L364), [입력 목록 확인](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/trust/headers/SecTrustPriv.h#L420-L429), [Apple 공통 루트 조회](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/trust/headers/SecTrustPriv.h#L540-L545)에만 사용했다. 설정은 새로 만든 개별 검사 객체 안에서만 적용했다. [이전 SecTrustSetKeychains](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/trust/headers/SecTrust.h#L738-L753)는 효과가 없어 이 조건 비교에 사용하지 않았다.

인증서 설치, 권한 상승, 시스템 신뢰 설정 변경, 개인키나 활성화 레코드 접근, 기기 인증 요청은 없었다. 기존 표본을 외부에 전송하지 않았다. 다음 명령은 이 프로젝트 폴더에서 임시 검사 프로그램을 빌드해 재검증한다. 비공개 인터페이스는 OS 버전에 따라 달라질 수 있다.

```sh
python3 -B references/verify_ca_sources.py
```

[전체 결과와 각 오류 코드](../data/ca_sources.json) · [검사 코드](../references/check_ca_sources.m) · [재검증 코드](../references/verify_ca_sources.py) · [이전 조사](22_ca_locations.md) · [연구 목차](../README.md) · [비교 화면](../index.html)
