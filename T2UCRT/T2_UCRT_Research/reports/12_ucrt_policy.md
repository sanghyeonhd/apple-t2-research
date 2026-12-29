# 12  Apple 내부 UCRT 검증 정책과 현재 Mac의 실측

2026년 12월 22일 · MacBookPro15,1 · Intel T2 · macOS 15.7.4 (24G517)

**이 Mac의 macOS는 UCRT 전용 검증 정책을 인식했다.** 이 Mac에 발급된 UCRT 원문과 UIK 대응 공개키는 계속 **UNKNOWN**이다.

## 내부 함수가 처리하는 데이터

- **DOCUMENTED**  Apple 공개 XNU 소스의 CoreTrust 헤더는 CTEvaluateUcrt에 말단부터 시작하는 DER 인증서 배열이 필요하다고 명시한다. 반환하는 키는 입력 데이터 속 검증된 말단 인증서의 키다. 이 인터페이스에서 현재 장비의 UIK를 검색한다는 근거는 없다.
- **DOCUMENTED**  Security의 비공개 헤더 SecPolicyPriv.h는 SecPolicyCreateAppleUniqueDeviceCertificate의 반환형을 검증 정책으로 설명한다. 공개 소스 두 버전에서 SEP 루트, 인증서 3장, 중간 및 말단 확장, EC 키 조건과 정책 식별자를 대조했다.
- **CONFIRMED**  현재 Mac의 공개 Security API로 정책 객체를 생성하고 반환된 식별자가 Apple 회귀 테스트의 1.2.840.113635.100.1.72와 일치하는지 확인했다. 이 번호는 정책 식별자이며 기기 인증서의 확장 OID가 아니다.

실행 중인 커널은 xnu-11417.140.69.708.3, Security의 번들 버전은 61439.140.12.702.1이다. 공개 소스 xnu-11417.140.69와 Security-61439.140.12는 버전 앞부분이 일치한다. 설치 바이너리와 공개본 전체가 동일하다고 간주하지 않았다.

## 오프라인 교차 검사

기존 두 표본과 각 발급 체인을 메모리에 올렸다. 아래 결과는 조사일 기준이며 두 차례의 전용 정책 검사가 일치했다. 인터넷에서 중간 인증서를 가져오거나 폐지 조회를 하지 않도록 검사 객체를 설정했다. 루트를 지정한 조건에서도 시스템 신뢰 저장소에 설치하거나 예외를 등록하지 않았다.

| 검사 대상 | 신뢰 기준 | 기본 X.509 | UCRT 전용 정책 |
| --- | --- | --- | --- |
| A · iPhone 7 | 시스템 기본값 | 신뢰 안 됨 | 신뢰 안 됨 |
| A · iPhone 7 | 표본 SEP 루트 | 만료 | 통과 |
| B · Apple 테스트 | 시스템 기본값 | 신뢰 안 됨 | 루트 부적합 |
| B · Apple 테스트 | 표본 테스트 루트 | 만료 | 루트 부적합 |

Apple의 전용 검증 정책은 기본 X.509와 유효기간을 다르게 취급한다고 공개 헤더가 설명한다. 표본 A의 notAfter는 2018년 12월 5일로 그대로다. 특정 평가에서의 통과는 인증서 갱신이나 Apple 서버 승인, 소유권 증명 또는 이 Mac의 키 확인을 뜻하지 않는다. 표본 B는 테스트 전용 루트를 쓰며 이 Mac의 기본 UCRT 정책에서 거부됐다.

과거 기준일인 2018년 11월 29일에도 전용 정책 결과는 위 표와 같았다. 기본 X.509는 표본별 루트를 지정한 경우에만 두 표본 모두 통과했다. [시점별 OSStatus와 소스 해시](../data/ucrt_policy_observations.json)에 결과를 기록했다.

## 조사 경계

내부 함수는 Apple 공개 소스의 선언과 구현으로 확인했다. 로컬 실행은 공개 API로 기존 두 인증서 체인을 검증하는 범위로 제한했다. 비공개 함수 직접 호출, 보호 저장소 및 활성화 레코드 접근, 개인키 조회, Apple 인증 요청은 하지 않았다. 별도의 내부 조회 기능이 존재하는지는 확인하지 못했다.

## 검토한 Apple 공개 소스

- [xnu-11417.140.69 · CTEvaluate.h](https://github.com/apple-oss-distributions/xnu/blob/43a90889846e00bfb5cf1d255cdc0a701a1e05a4/EXTERNAL_HEADERS/CoreTrust/CTEvaluate.h#L162-L171)
- [Security-61439.140.12 · SecPolicy.c](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/OSX/sec/Security/SecPolicy.c#L4174-L4214)
- [Security-61439.140.12 · SecPolicyPriv.h](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/trust/headers/SecPolicyPriv.h#L1544-L1562)
- [Security-61439.140.12 · PinningPolicyTrustTest.plist](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/OSX/shared_regressions/si-20-sectrust-policies-data/PinningPolicyTrustTest.plist#L2035-L2052)
- [Security-59306.11.20 · SecPolicy.c](https://github.com/apple-oss-distributions/Security/blob/5366a77746f485a8846aeabf7e8b64d3a25cebfd/OSX/sec/Security/SecPolicy.c#L3674-L3714)
- [Security-59306.11.20 · PinningPolicyTrustTest.plist](https://github.com/apple-oss-distributions/Security/blob/5366a77746f485a8846aeabf7e8b64d3a25cebfd/OSX/shared_regressions/si-20-sectrust-policies-data/PinningPolicyTrustTest.plist#L1852-L1869)

[관련 오프라인 실측](11_local_followup.md) · [전체 목차](../README.md) · [비교 화면](../index.html)
