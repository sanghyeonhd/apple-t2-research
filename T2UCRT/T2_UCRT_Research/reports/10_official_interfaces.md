# 10  키체인 외 Apple 공식 인터페이스 점검

2026년 12월 22일 · MacBookPro15,1 · Intel x86_64 · macOS 15.7.4 (24G517) · Apple T2

**이 Mac에서 기존 UCRT 또는 UIK 대응 공개키를 직접 반환하는 일반 사용자용 Apple 공개 인터페이스는 확인하지 못했다.** 실물 T2 인증서와 키의 상태는 모두 **UNKNOWN**이다. [최초 키체인 검사](03_public_certificates.md) 이후에 실시한 별도 조사로, 이번에는 키체인을 다시 검색하지 않았다.

Apple의 [증명 프로세스 설명](https://support.apple.com/ko-kr/guide/security/sec97eb9e2f2/web)에서 UIK 서명을 확인하고 해당 공개키에 대응하는 ucrt를 찾는 주체는 Apple 증명 서버다. 이 설명은 현재 Mac의 로컬 프로그램이 인증서 원문을 읽을 수 있음을 보장하지 않는다. [Apple의 공개 검증 정책](https://github.com/apple-oss-distributions/Security/blob/db15acbe6a7f257a859ad9a3bb86097bfe0679d9/OSX/sec/Security/SecPolicy.c#L4190-L4237)도 제시된 인증서 체인을 평가하는 코드다.

## 직접 실행한 검사

| 인터페이스 | 실측 결과 · CONFIRMED | 확인할 수 있는 범위 |
| --- | --- | --- |
| 시스템 정보 · 하드웨어, 컨트롤러 | Apple T2, 23P3120 및 24P6005 | 모델과 빌드가 표시된다. 두 출력 모두 UCRT·UIK 공개키 필드를 찾지 못했다. |
| IOKit · IOService | 후보 속성명 8개 중 0개 일치, 대조용 model은 일치 | 지정한 이름의 공개 속성이 나타나는지만 확인했다. |
| CryptoKit · SecureEnclave.isAvailable | true | Secure Enclave 접근 지원 여부다. UIK의 존재나 접근 권한을 뜻하지 않는다. |
| DeviceCheck · DCAppAttestService.shared.isSupported | false | 이 실행 환경에서 앱 증명 서비스를 지원하지 않는다. |
| Security · SecCertificateCopyKey | A와 B의 P-256 공개키를 읽음 | 호출자가 인증서 객체를 먼저 제공해야 한다. |
| Security · SecCertificateCopyValues | A는 지정한 OID 5개, B는 3개 반환 | 표본의 확장을 확인하는 기능이다. |

### 시스템 정보와 공개 장치 속성

- system_profiler의 데이터 유형 51개를 확인했다. SPHardwareDataType과 SPiBridgeDataType은 mini와 full 모두에서 필드명을 대조했다. SPSecureElementDataType은 mini의 필드명만 보조 검사했다. Secure Element와 Secure Enclave의 역할을 동일하게 해석하지 않았다.
- 컨트롤러 항목 2개의 필드는 항목명, 부팅 UUID, 빌드, 모델명 4종이다. UUID 값은 저장하지 않았다. 두 항목의 존재만으로 활성 bridgeOS 버전이나 물리 칩 수를 판단할 수 없다.
- macOS ioreg의 기본 IOService 영역에서 정확한 속성명 일치 여부를 확인했다. 후보는 UCRT, ucrt, UniqueDeviceCertificate, UniqueDeviceCert, UIKPub, UIKPublicKey, UserIdentityPublicKey, UserIdentityCertificate였다. 8개 모두 정상 종료하고 출력이 없었다. 대조용 model은 출력이 있었다. 값은 보관하지 않았다.
- 위 이름은 검색을 위해 정한 후보들이다. 별칭, 다른 자료형 내부의 데이터 또는 비공개 인터페이스 유무까지 판정하지 않는다. 일반 명령 설명은 로컬 man ioreg, man system_profiler, security help, profiles help에서 확인했다. bputil은 Apple Silicon용 부팅 정책 도구라는 매뉴얼만 확인하고 실행하지 않았다.

### 공개 API로 교차 검증한 두 파일

실제 실행에 사용한 빌드 환경은 Apple Swift 6.1.2와 macOS SDK 15.5다. API 입력을 기존 파일 두 개로 제한하고 원본 해시를 검증했다. SecCertificateCreateWithData로 메모리에서 처리한 후 SecCertificateCopyData의 결과가 입력 DER과 같은지 확인했다. SecCertificateCopyKey가 반환한 객체의 공개키 클래스와 EC 유형을 확인한 다음, 그 공개키에만 SecKeyCopyExternalRepresentation을 적용했다.

| 표본 | DER | 공개키 | SPKI 재구성 | 요청한 확장 OID 중 반환 |
| --- | ---: | --- | --- | --- |
| A · 기존 iPhone 7 표본 | 805 B | P-256, 04로 시작하는 65 B | 91 B, 기존 SHA-256 일치 | 5 / 5 |
| B · Apple 테스트 표본 | 839 B | P-256, 04로 시작하는 65 B | 91 B, 기존 SHA-256 일치 | 3 / 5 |
| C · 이 Mac의 UCRT | UNKNOWN | UNKNOWN | UNKNOWN | 입력 인증서 미확보 |

두 표본 모두 2.5.29.19, 2.5.29.15, 1.2.840.113635.100.10.1을 반환했다. 1.2.840.113635.100.10.2와 1.2.840.113635.100.8.7은 A에서만 반환됐다. B에서 두 확장이 없다는 판단은 [기존 DER 전수 해석](06_extension_analysis.md)과도 일치한다. 특정 API의 미반환만으로 부재를 판정하지 않았다. 이번 실험은 공개키 표현과 확장 조회를 확인한 것이며 신뢰 정책을 실행하지 않았다.

## 설치된 공개 SDK 조사

| macOS SDK | 조사한 프레임워크 | 공개 헤더 | Swift 인터페이스 | 직접 명칭 일치 파일 | 읽기 오류 |
| --- | ---: | ---: | ---: | ---: | ---: |
| 15.5 · Command Line Tools | 264 | 5,933 | 226 | 0 | 0 |
| 26.2 · Xcode | 289 | 6,132 | 292 | 0 | 0 |

**CONFIRMED**  각 SDK의 System/Library/Frameworks 바로 아래 프레임워크에서 Headers의 .h 파일, Modules의 macOS용 .swiftinterface 파일을 읽었다. 한 SDK 안에서 같은 실제 경로를 중복 계산하지 않았고 아키텍처별 파일은 각각 집계했다. SDK 26.2는 선언 대조에만 사용했다.

- UCRT, UIK, UIKPub, UIKPublicKey, UniqueDeviceCert, User Identity Key·Certificate, FDRDC, SEP Root CA 및 일부 표기 변형을 검사했다. UIKit과 UIKey 계열은 UIK와 구별했다.
- 검색어를 DeviceAttestation, AttestationCertificate 등으로 넓혀 확인한 선언에는 Matter 기기 증명과 플랫폼 SSO용 키 증명이 있었다. AuthenticationServices의 키 유형은 사용자·공유 기기의 서명 및 암호화 키 등 SSO 목적의 열거형이다. 여기서 활성화 UIK 반환을 명시한 유형은 식별하지 못했다.
- 이름 검색은 문서 검토를 보완한다. 간접 기능이나 다른 이름의 모든 구현이 없다고 입증하지 않는다. 설치 SDK의 공개 선언, 현재 OS에서 직접 실행한 두 지원 여부 값, Apple 서버 동작에 관한 문서 설명은 각각 별개다.

## 공식 문서로 확인한 적용 제한

| 경로 | Apple이 설명한 범위 · DOCUMENTED | 이번 판단 |
| --- | --- | --- |
| 관리형 기기 증명, DeviceInformation | Mac은 Apple Silicon이 필요하다. 개발자 지원표에서 Intel은 미지원이며 두 증명 요청 항목을 무시한다. | 이 T2에서 지원되지 않는 것은 증명 옵션이다. 일반 DeviceInformation 명령 전체의 미지원을 뜻하지 않는다. |
| DevicePropertiesAttestation | 지원 기기에서 Apple Enterprise Attestation Root CA에 연결되는 속성 증명 체인을 반환한다. | 기기 UCRT 원본을 반환하는 계약이 없다. |
| ACME 증명 | 관리 환경에서 인증서 발급 요청과 기기 속성 증명에 사용한다. | 기존 UCRT를 로컬에서 읽는 용도가 아니며 발급 요청을 하지 않았다. |
| MDM CertificateList | 관리 서버가 설치된 인증서 목록을 요청한다. 별도 관리 방식에 따른 반환 제한이 있다. | UCRT 반환 보장이 없으며 기기 관리 서버에 요청하지 않았다. |
| App Attest | Mac에서 isSupported가 false라는 문서와 실측이 일치한다. | 앱 키의 증명 절차를 실행하지 않았다. |
| Apple Configurator | 연결 기기의 하드웨어 및 운영체제 정보 등을 표시한다. | 현재 기기 자체의 UCRT·UIK 공개키를 읽는 기능은 문서에서 확인하지 못했다. 다른 장비를 연결하지 않았다. |

## 범위와 재검증 자료

이전 요청의 제약을 유지했다. 새 키 생성, 개인키 조회, 계정 인증, 기기 등록, 인증서 설치, 증명·활성화 요청, 인증 토큰 및 활성화 레코드 수집, 보호 저장소 접근, 보안 설정 변경을 하지 않았다. 기기 고유값을 외부 조회에 사용하지 않았다.

- [로컬 측정 결과와 SDK별 검색 집계](../data/official_interfaces.json)
- [지원 여부 및 두 인증서의 오프라인 검증 코드](../references/check_official_interfaces.swift) · 원본 두 개만 입력으로 사용한다. 재실행할 경우 연구 폴더에서 xcrun swift references/check_official_interfaces.swift 명령을 사용한다.
- [기존 공개키 대조](05_public_key_analysis.md) · [통합 비교 화면](../index.html) · [전체 목차](../README.md)

## Apple 공식 근거

- [Apple · 증명 프로세스 보안](https://support.apple.com/ko-kr/guide/security/sec97eb9e2f2/web) — UIK 서명, 공개키와 ucrt의 대응 및 scrt 조회 관계
- [Apple · Apple T2 보안 칩이 탑재된 Mac](https://support.apple.com/ko-kr/103265) — 대상 모델과 시스템 정보 확인 기준
- [Apple Security · SecPolicy.c 4190–4237행](https://github.com/apple-oss-distributions/Security/blob/db15acbe6a7f257a859ad9a3bb86097bfe0679d9/OSX/sec/Security/SecPolicy.c#L4190-L4237) — SEP 루트 지문, 경로 길이, 중간 및 말단 OID, EC 최소 키 크기
- [Apple · 시스템 정보 사용 설명서](https://support.apple.com/guide/system-information/welcome/mac) — Mac 하드웨어 및 시스템 보고서의 용도
- [Apple · IOKit · I/O Registry](https://developer.apple.com/library/archive/documentation/DeviceDrivers/Conceptual/IOKitFundamentals/TheRegistry/TheRegistry.html) — 공개 장치 속성의 계층 구조. 키 이름은 조사 가설이며 Apple 지정 UCRT 속성이 아님
- [Apple · CryptoKit · SecureEnclave.isAvailable](https://developer.apple.com/documentation/cryptokit/secureenclave/isavailable) — Secure Enclave 접근 지원 여부를 나타내는 불리언
- [Apple · DeviceCheck · DCAppAttestService.isSupported](https://developer.apple.com/documentation/devicecheck/dcappattestservice/issupported) — Mac에서의 App Attest 지원 여부
- [Apple · Security · SecCertificateCopyKey](https://developer.apple.com/documentation/security/seccertificatecopykey%28_%3A%29) — 호출자가 제공한 인증서에서 공개키를 반환
- [Apple · Security · Certificate OIDs](https://developer.apple.com/documentation/security/certificate-oids) — SecCertificateCopyValues의 속성 사전
- [Apple · Security · SecKeyCopyExternalRepresentation](https://developer.apple.com/documentation/security/seckeycopyexternalrepresentation%28_%3A_%3A%29) — 공개 EC 점의 X9.63 표현
- [Apple · Apple 기기용 관리형 기기 증명](https://support.apple.com/ko-kr/guide/security/sec8a37b4cb2/web) — Mac의 지원 조건은 Apple Silicon
- [Apple · Device Information · 하드웨어 지원표](https://developer.apple.com/documentation/devicemanagement/device-information-command) — Intel은 DeviceInformation 증명 미지원. 지원하지 않는 기기는 두 증명 항목을 무시함
- [Apple · DeviceInformationResponse · QueryResponses](https://developer.apple.com/documentation/devicemanagement/deviceinformationresponse/queryresponses-data.dictionary) — 지원 기기가 반환하는 기기 속성 증명 체인의 종류
- [Apple · Certificate List](https://developer.apple.com/documentation/devicemanagement/certificate-list-command) — 관리 서버가 요청하는 설치 인증서 목록과 반환 범위
- [Apple · 관리형 기기 증명 배포](https://support.apple.com/ko-kr/guide/deployment/dep54e5ac1fd/web) — 기기 정보 증명과 ACME 증명의 용도
- [Apple · AuthenticationServices · Platform SSO 키 유형](https://developer.apple.com/documentation/authenticationservices/asauthorizationproviderextensionkeytype) — 플랫폼 통합 인증용 키의 범위
- [Apple · Matter · MTRDeviceAttestationInfo](https://developer.apple.com/documentation/matter/mtrdeviceattestationinfo) — Matter 기기 증명 관련 자료형
- [Apple · Apple Configurator · 기기 정보 보기](https://support.apple.com/en-gb/guide/apple-configurator-mac/cad24f188539/mac) — 연결 기기 정보 표시 범위
