# 14  T2의 시동 전 활성화 인증서와 UCRT는 같은가?

2026년 12월 22일 · MacBookPro15,1 · Apple T2 · macOS 15.7.4 (24G517)

**판정은 UNKNOWN이다.** T2의 활성화 인증서가 UCRT와 같은 종류인지를 명시한 근거는 확인하지 못했다. 이 Mac에서 두 역할에 쓰이는 인증서가 완전히 같은 한 장인지도 확인할 수 없었다. 서로 다른 인증서라고 결론 내릴 근거 역시 없다.

## Apple이 기기별로 설명한 범위

| 적용 대상 | 공식 자료에 나오는 내용 | 해석 |
| --- | --- | --- |
| Intel T2 | [활성화 잠금 보안](https://support.apple.com/ko-kr/guide/security/sec0f8dfd030/web) · [영문 원문](https://support.apple.com/en-gb/guide/security/sec0f8dfd030/web) | T2 펌웨어가 macOS 시동 전 유효한 활성화 인증서의 존재를 확인한다. UEFI는 T2에 활성화 상태를 묻는다. T2 단락에서 인증서의 UCRT 명칭, 발급자, UIK 또는 정책 번호는 제시하지 않는다. |
| Apple Silicon | [LocalPolicy 서명 키 생성 및 관리](https://support.apple.com/ko-kr/guide/security/sec1f90fbad1/web) · [영문 원문](https://support.apple.com/en-gb/guide/security/sec1f90fbad1/web) | UIK 인증과 `Activation Lock/ucrt`를 직접 연결한다. 활성화 잠금 문서에서 RemotePolicy를 언급한 부분도 Apple Silicon 단락에 속한다. |
| Apple 증명 서비스 | [증명 프로세스 보안](https://support.apple.com/ko-kr/guide/security/sec97eb9e2f2/web) | Apple이 UIK 공개키에 대응하는 `ucrt`를 활성화 레코드에서 조회한다. 이 문서에는 T2의 시동 전 검사에 어떤 인증서가 들어가는지 명시돼 있지 않다. |

**DOCUMENTED** · Apple 자료에서 활성화와 UCRT의 관련성은 확인된다. 그 관련성만으로 T2에서 두 이름이 같은 인증서를 가리킨다고 판단할 수 없다.

## 현재 맥북에서 직접 확인한 결과

**CONFIRMED** · 시스템 정보의 간략·전체 출력과 세 키체인에서 일반 사용자가 조회할 수 있는 공개 인증서를 확인했다.

| 확인 항목 | 관측 결과 |
| --- | --- |
| 하드웨어 및 T2 컨트롤러 | 전체 출력에서 관련 필드는 `activation_lock_status` 하나였다. 인증서, 발급자, 공개키, 지문을 대조할 값은 찾지 못했다. |
| 로그인 키체인 | 33건 중 후보 0건 |
| 시스템 키체인 | 24건 중 후보 0건 |
| 시스템 루트 키체인 | 154건 중 후보 0건 |
| 합계 | 211건, 해석 실패 0건, 후보 0건. 키체인 사이의 중복을 제거하지 않은 조회 건수다. |

주체·발급자에서 Activation, UCRT, UIK 및 신원 인증서 관련 명칭을 찾았다. [Apple의 UCRT 검증 코드](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/OSX/sec/Security/SecPolicy.c#L4174-L4214)에 나온 말단 확장 `1.2.840.113635.100.10.1`과 중간 CA 확장 `1.2.840.113635.100.6.44`도 OpenSSL 해석 결과와 DER 인코딩 양쪽에서 대조했다. 기존 iPhone 7과 Apple 테스트 체인에서는 두 표지를 각각 검출했다.

## 동일성 판정에 쓰기 어려운 두 가지 단서

**CONFIRMED** · Apple Security 공개 테스트에서 아래 세 파일을 메모리로 읽어 키 종류, 발급자, 확장과 인증서 전체의 SHA-256을 확인했다. 세 지문은 모두 달랐다.

| Apple 테스트 | 말단 파일 | 공개키 | 말단 확장 100.10.1 |
| --- | --- | --- | --- |
| [UniqueDeviceCert](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/OSX/shared_regressions/si-20-sectrust-policies-data/PinningPolicyTrustTest.plist#L2032-L2079) | ucrt.cer | EC | 있음 |
| [iPhoneActivation](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/OSX/shared_regressions/si-20-sectrust-policies-data/PinningPolicyTrustTest.plist#L2081-L2100) | [device_activation.cer](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/OSX/shared_regressions/si-20-sectrust-policies-data/device_activation.cer) | RSA | 없음 |
| [BAA_UCRT](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/OSX/shared_regressions/si-20-sectrust-policies-data/PinningPolicyTrustTest.plist#L3303-L3324) | [baa_ucrt_leaf.cer](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/OSX/shared_regressions/si-20-sectrust-policies-data/baa_ucrt_leaf.cer) | EC | 있음 |

1. **파일명** · Apple의 `device_activation.cer`는 [iPhoneActivation 정책](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/OSX/sec/Security/SecPolicy.c#L2048-L2081)용으로 발급자가 Apple iPhone Certification Authority다. T2 펌웨어가 사용하는 표본이라는 근거가 없다.
2. **확장 한 개** · UCRT와 BAA 말단이 하드웨어 확장 하나를 공유한다. 이 확장만으로는 발급 경로나 인증서의 동일성을 특정할 수 없다.

추가로 [Security 59306.11.20](https://github.com/apple-oss-distributions/Security/tree/5366a77746f485a8846aeabf7e8b64d3a25cebfd), [Security 61439.140.12](https://github.com/apple-oss-distributions/Security/tree/69137e520532e175818418ad240a16f56684e8ad), [XNU 11417.140.69](https://github.com/apple-oss-distributions/xnu/tree/43a90889846e00bfb5cf1d255cdc0a701a1e05a4)의 코드·설정·문서에서 활성화 인증서와 UIK 또는 UCRT를 직접 연결하는 표현을 찾지 못했다. 검색한 공개본만으로 T2 펌웨어의 내부 구현을 판단할 수 없다.

## 동일성을 확인하려면

T2에 적용되는 Apple 문서나 검증 규칙에서 시동 전 인증서를 UCRT로 명시한다면 같은 종류라는 근거가 된다. 실제 한 장인지 확인하려면 출처가 확인된 양쪽 말단의 DER 전체 또는 SHA-256 지문을 대조할 수 있어야 한다. [RFC 5280 §4.1.2.2](https://www.rfc-editor.org/rfc/rfc5280#section-4.1.2.2)에 따른 발급자와 일련번호 조합도 식별 근거가 된다. 동일한 공개키가 여러 인증서에 들어갈 수 있으므로 키 일치만으로는 충분하지 않다.

상태값과 기기 식별자, 키체인 인증서 원문·지문은 저장하지 않았다. 보호 저장소·활성화 레코드·토큰·개인키에 접근하지 않았다. 활성화·증명 요청, 설정 변경, 재시동은 하지 않았다.

[실측 집계와 공개 표본 지문](../data/t2_activation_identity.json) · [이전 입력 경로 조사](13_ucrt_input_provenance.md) · [목차](../README.md) · [비교 화면](../index.html)
