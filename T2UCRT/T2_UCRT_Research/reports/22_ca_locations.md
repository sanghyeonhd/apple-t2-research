# 22  SEP Root CA와 FDRDC-UCRT-SUBCA가 확인된 위치

2026년 12월 22일 · MacBookPro15,1 · Apple T2 · macOS 15.7.4 (24G517)

> [28번 후속 조사](28_ucrt_pem_sources.md)에서 이 Mac의 `mobileactivationd`에 중간 CA와 루트 인증서 원문이 PEM으로 들어 있음을 확인했다. 세 인증서의 직접 호출자는 ARM용 macOS 코드에서 확인됐다. 아래 Intel용 검사에서는 실제 호출이 확인되지 않았다.

**이 Mac에 설치된 Security.framework에서 SEP Root CA의 SHA-256 지문 32바이트를 직접 확인했다.** 두 CA의 전체 인증서는 기존에 보관한 공개 자료에서 확인했다. 이 조사 당시 확인하지 못한 두 원문의 설치 위치는 28번에서 확인했다. 이 T2가 같은 체인을 사용하는지는 **UNKNOWN**이다.

## 이번에 확인한 값

| 대상 | 기존 연구 자료 | macOS 배포 구성요소에서 직접 확인한 결과 |
| --- | --- | --- |
| [SEP Root CA](../references/public/SEP-Root-CA.der) | DER 504바이트 · 자체 서명 검증 성공 | Security.framework에서 SHA-256 값 1건 확인. 검색한 범위에서 전체 DER 일치 0건 |
| [FDRDC-UCRT-SUBCA](../references/public/FDRDC-UCRT-SUBCA.der) | DER 539바이트 · SEP 루트 공개키로 서명 검증 성공 | 검색한 범위에서 전체 DER와 SHA-256 일치 각각 0건 |

**SEP Root CA의 DER SHA-256**

`d1df8200f3894ee996f377df763b0a168fd96c58c03ec9b05fa56479c0e8c9e7`

**FDRDC-UCRT-SUBCA의 DER SHA-256**

`cbcb453fc59c36f7edef85c6cb2098bf61bc86d6c71c04c342898e4d8fa53e8d`

두 값은 인증서 전체에서 계산했다. 이 Mac의 UIK 공개키나 기기별 인증서 지문을 뜻하지 않는다. 두 연구 파일은 제3자 공개 아카이브에 있는 [루트](https://github.com/hack-different/apple-knowledge/blob/d4ae0dd9cc167c485ba8c7a6a255763dd00f6e7c/_data/certificates/apple/SEP%20Root%20CA.der)와 [중간 CA](https://github.com/hack-different/apple-knowledge/blob/d4ae0dd9cc167c485ba8c7a6a255763dd00f6e7c/_data/certificates/apple/FDRDC-UCRT-SUBCA.der)의 고정 버전과 바이트 단위로 일치했다. 바탕화면에 따로 있던 같은 공개 자료의 DER·PEM 4개도 DER로 변환해 일치를 재확인했다. 중복 사본을 독립된 출처로 세지 않았다.

## 시스템에서 발견된 지문의 위치

**CONFIRMED** · 실제 파일은 `/System/Cryptexes/OS/System/Library/dyld/dyld_shared_cache_x86_64h`이다. Intel용 dyld 공유 캐시는 여러 시스템 라이브러리를 한데 담은 배포 파일이다. 이 파일과 숫자 접미사가 붙은 6개 파일을 읽고 기준값과 대조했다. [Apple의 dyld 형식](https://github.com/apple-oss-distributions/dyld/blob/main/include/mach-o/dyld_cache_format.h#L122-L130)과 이 Mac의 같은 이름의 `.map` 파일로 일치한 32바이트 전체가 아래 구성요소의 `__TEXT` 영역에 속함을 확인했다.

`/System/Library/Frameworks/Security.framework/Versions/A/Security`

이 경로는 공유 캐시에 수록된 라이브러리의 이름이다. 이 경로에 개별 인증서 파일이 있다는 의미는 아니다. 설치된 Security 버전은 61439.140.12.702.1이다. 버전 앞부분이 같은 Apple 공개 소스 61439.140.12와 대조했으며 설치본과 공개본 전체가 동일하다고 가정하지 않았다.

**DOCUMENTED** · [SecPolicy.c](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/OSX/sec/Security/SecPolicy.c#L4165-L4214)에는 SEP 루트의 SHA-256 상수가 있고, UCRT 정책은 인증서 3장과 중간 CA의 `1.2.840.113635.100.6.44` 확장값 `ucrt` 등을 요구한다. 이 중간 CA 조건은 특정 한 장의 지문을 지정하지 않는다. 표본 중간 CA에서 해당 확장과 값을 확인했다. [SecPolicyServer.c](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/trust/trustd/SecPolicyServer.c#L725-L737)는 체인 마지막 인증서의 SHA-256을 계산해 정책과 비교한다. 이 비교용 지문만으로 전체 루트 인증서를 읽거나 인증서 서명을 검증할 수는 없다.

## 기본 신뢰 목록 및 배포 파일 대조

| 읽은 항목 | 결과 |
| --- | --- |
| 로그인·시스템·시스템 루트 키체인의 공개 인증서 | 각각 33·24·154건, 중복 제외 209장. 두 대상과 일치 0건 |
| [SecTrustCopyAnchorCertificates](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/trust/headers/SecTrust.h#L826-L836) | macOS가 반환한 기본 루트 170장. 두 대상과 일치 0건 |
| [Certificates.bundle](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/trust/trustd/OTATrustUtilities.m#L90-L108) | 버전 2025031200의 Anchors 인증서 269장 및 최상위 리소스 15개에서 두 대상 일치 0건 |
| PKITrustStore 업데이트 자료 2세트 | 버전 2024051501·2026091601에서 공개 신뢰 테이블과 목록 등을 대조. 후자에 있는 개별 인증서 330장 포함. 두 대상 일치 0건 |
| 추가 확인한 파일 7개 | X509Anchors, SystemTrustSettings.plist, EVRoots.plist, iPhoneSoftwareUpdate.pem, cert.pem, trustd, securityd에서 두 대상 일치 0건 |

각 목록의 범위가 달라 장수를 합산하지 않았다. 대조용 Amazon Root CA 3는 시스템 루트 키체인, 기본 루트 API, 개별 인증서가 있는 두 배포 목록에서 모두 확인됐다. [Apple security_certificates](https://github.com/apple-oss-distributions/security_certificates/tree/686038f6795fcc88f51b86f98f8286dadf678fc1)의 파일 693개와 [Security](https://github.com/apple-oss-distributions/Security/tree/69137e520532e175818418ad240a16f56684e8ad)의 파일 15,585개에서도 두 원문과 같은 연속 DER 바이트는 찾지 못했다. C 소스에 숫자로 나열된 루트 지문은 별도로 해석해 비교했다.

## macOS가 생략된 인증서를 찾아주는지 검사

기존 iPhone 7 UCRT 표본의 유효기간에 속하는 **2018년 11월 29일 UTC**를 평가 객체에 지정했다. 시스템 시계는 변경하지 않았다. 중간 인증서 및 폐지 정보의 네트워크 조회를 끄고 각 조건에서 기본 X.509와 UCRT 정책을 적용했다. [반환된 체인](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/trust/headers/SecTrust.h#L650-L668)의 각 인증서가 어느 표본인지 DER 지문으로 확인했다. 두 차례 모두 아래와 같았다.

| 입력 인증서 | 해당 검사의 신뢰 기준 | 반환된 체인 | 두 정책 결과 |
| --- | --- | --- | --- |
| 말단 | 시스템 기본값 | 말단 | 실패 |
| 말단 | SEP 루트 지정 | 말단 | 실패 |
| 말단·중간 CA | 시스템 기본값 | 말단·중간 CA | 실패 |
| 말단·중간 CA | SEP 루트 지정 | 말단·중간 CA·루트 | 통과 |
| 말단·중간 CA·루트 | 시스템 기본값 | 말단·중간 CA·루트 | 실패 |

**CONFIRMED** · 이 실험에서 macOS는 누락된 두 CA를 자동으로 보충하지 않았다. 루트를 체인에 포함하는 것과 평가 객체가 그 루트를 신뢰하도록 지정하는 것은 별개였다. 이 결과는 표본의 현재 유효성이나 Apple 서비스의 승인을 판정하지 않는다.

## 확인할 수 없는 범위

[CoreTrust 공개 헤더](https://github.com/apple-oss-distributions/xnu/blob/43a90889846e00bfb5cf1d255cdc0a701a1e05a4/EXTERNAL_HEADERS/CoreTrust/CTEvaluate.h#L162-L171)는 호출자가 말단부터 시작하는 DER 자료를 전달한다고 명시한다. [Apple의 증명 설명](https://support.apple.com/ko-kr/guide/security/sec97eb9e2f2/web)은 서버의 활성화 기록에서 기기별 ucrt를 찾는다고 설명한다. 양쪽 모두 Intel T2에서 이 두 CA를 저장하거나 공급하는 위치를 지정하지 않는다.

일치 0건은 검사한 자료와 표현 방식에만 적용한다. 압축·분할·다른 형식으로 보관된 자료, 동적으로 전달되는 체인, 별도 펌웨어나 보호 저장소의 내용은 판정할 수 없다. 관리자 권한, 비공개 API, 활성화 요청, 보호 저장소 및 개인키 접근은 사용하지 않았다. 인증서를 설치하거나 시스템 신뢰 설정을 변경하지 않았다.

[전체 결과와 오류 코드](../data/ca_locations.json) · [저장 위치 대조 코드](../references/check_ca_locations.py) · [체인 검사 코드](../references/check_ca_completion.m) · [기존 서명 검증](../references/verify.mjs) · [연구 목차](../README.md) · [비교 화면](../index.html)
