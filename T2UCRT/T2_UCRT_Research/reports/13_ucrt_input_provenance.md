# 13  CTEvaluateUcrt에 전달되는 인증서의 출처

2026년 12월 22일 · MacBookPro15,1 · Apple T2 · macOS 15.7.4 (24G517)

**호출자가 인증서 원문을 준비해 `CTEvaluateUcrt`에 넘긴다.** 이 Mac에서 누가 어떤 원본을 읽어 함수에 전달하는지는 **UNKNOWN**이다. Apple이 공개한 T2 활성화 절차와 공개 테스트에서 확인한 파일의 출처를 아래에 구분했다.

## Apple이 공개한 세 가지 경로

| 근거와 적용 대상 | 확인된 동작 | 이 자료로 판정할 수 없는 부분 |
| --- | --- | --- |
| **DOCUMENTED** · [CoreTrust 함수 선언](https://github.com/apple-oss-distributions/xnu/blob/43a90889846e00bfb5cf1d255cdc0a701a1e05a4/EXTERNAL_HEADERS/CoreTrust/CTEvaluate.h#L162-L171) | `certsData`는 말단부터 시작하는 DER 인증서 바이트, `certsLen`은 전체 길이다. 성공하면 `leafKeyData`는 입력 안의 말단 공개키 위치를 가리킨다. | 호출자, 파일명, 저장 위치, 입력을 가져오는 방법 |
| **DOCUMENTED** · [Intel T2 Mac 시동](https://support.apple.com/ko-kr/guide/security/sec0f8dfd030/web) | T2 펌웨어가 활성화 인증서의 유효성을 확인한다. UEFI는 T2에 활성화 상태를 조회한다. 복구용 OS가 미활성 상태를 감지하면 활성화 서버에 인증서를 요청한다. | 이 인증서와 함수의 입력이 동일한지, 어느 구성 요소가 이 함수를 호출하는지 |
| **DOCUMENTED** · [Apple 증명 서비스](https://support.apple.com/ko-kr/guide/security/sec97eb9e2f2/web) | Apple은 증명 과정에서 UIK 공개키에 대응하는 `ucrt`를 Apple 활성화 레코드에서 찾는다. | 이 Mac의 로컬 원본이나 읽기 인터페이스 |

[Apple Silicon의 LocalPolicy 문서](https://support.apple.com/ko-kr/guide/security/sec1f90fbad1/web)는 서버가 발급된 `ucrt`를 저장하고 기기에도 반환한다고 설명한다. Intel T2의 저장 방식에 대해서는 이 설명만으로 결론을 내릴 수 없다.

## 공개 소스에서 찾은 호출 관계

**CONFIRMED** · 설치본은 XNU 11417.140.69.708.3과 Security 61439.140.12.702.1이다. 버전 앞부분이 일치하는 [xnu-11417.140.69](https://github.com/apple-oss-distributions/xnu/tree/43a90889846e00bfb5cf1d255cdc0a701a1e05a4)의 일반 파일 5,502개와 [Security-61439.140.12](https://github.com/apple-oss-distributions/Security/tree/69137e520532e175818418ad240a16f56684e8ad)의 15,585개를 검색했다. `CTEvaluateUcrt`와 테스트용 변형 이름은 XNU 헤더의 주석 및 선언에서만 확인됐다. 직접 호출하는 코드는 두 공개본에서 찾지 못했다. 공개본은 설치 바이너리 및 bridgeOS 전체를 포함하지 않는다.

**CONFIRMED** · Apple의 공개 회귀 테스트에서는 인증서의 출처를 파일까지 확인했다.

1. [PolicyTests.m](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/tests/TrustTests/EvaluationTests/PolicyTests.m#L71-L107)은 별도 디버깅용 목록이 없을 때 테스트 번들에서 `PinningPolicyTrustTest.plist`를 읽는다.
2. [UniqueDeviceCert의 두 테스트](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/OSX/shared_regressions/si-20-sectrust-policies-data/PinningPolicyTrustTest.plist#L2032-L2079)는 모두 `ucrt`, `ucrtTestIntermediate`, `ucrtTestRootCA`를 지정한다. [정책 목록](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/OSX/sec/Security/SecPolicy.list#L80-L92)에서 UCRT와 BAA-UCRT는 별개 항목이다.
3. [테스트 도우미](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/tests/TrustTests/TrustEvaluationTestHelpers.m#L198-L216)는 번들의 이름에 맞는 `.cer`를 읽어 인증서 객체를 만든다. 그다음 [SecTrust 객체를 생성하고 테스트 루트를 설정](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/tests/TrustTests/TrustEvaluationTestHelpers.m#L476-L512)한 뒤 [결과를 확인](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/tests/TrustTests/TrustEvaluationTestHelpers.m#L534-L566)한다. 이 코드에서 `CTEvaluateUcrt`를 직접 호출하는 부분은 찾지 못했다.

## 이 맥북에서 읽기 전용으로 검증한 결과

| 대상 | 관측 결과 |
| --- | --- |
| 시스템 정보 | 하드웨어 항목 17개 필드와 T2 컨트롤러 출력 2건의 각 4개 필드를 확인했다. 관련 필드는 `activation_lock_status` 한 개였다. 이 값은 잠금 상태를 나타내며 인증서나 공개키 바이트는 제공하지 않았다. |
| 설치된 SDK | Command Line Tools의 macOS 15.5 SDK에서 9,103개, Xcode의 macOS 26.2 SDK에서 10,372개의 공개 헤더·모듈 파일을 검색했다. 두 SDK 모두 대조용 `SecCertificateCopyKey`는 확인됐다. `CTEvaluateUcrt` 선언은 없었고, 단독 `UCRT` 일치 1건은 Windows 런타임 관련 주석이었다. |
| 연구 폴더의 표본 B | 말단 839바이트, 중간 499바이트, 루트 551바이트의 SHA-256이 모두 해당 Apple 공개본과 일치했다. 테스트 설정에 명시된 루트 지문도 일치했다. 세 파일 모두 DER로 해석됐고 체인 서명을 재확인했다. |
| 현재 Mac의 UCRT 및 UIK 대응 공개키 | **UNKNOWN** · 위 파일들은 Apple 테스트용으로 확인됐다. 이 Mac에 발급된 원본을 식별하지 못했다. |

[이전 정책 검사](12_ucrt_policy.md)는 이미 확보한 표본을 macOS의 Security API에 제공해 진행했다. 이번에는 공개 소스와 표본을 대조했다. 실제 실행 중인 함수의 인자나 보호된 프로세스를 관찰하지 않았다. 활성화 레코드·토큰·개인키·보호 저장소에 접근하지 않았고 인증·활성화 요청, 관리자 권한 사용, 설정 변경도 없었다. 기기 식별값과 잠금 상태의 실제 값은 기록하지 않았다.

[검증 데이터와 출처별 판정](../data/ucrt_input_provenance.json) · [미확인 항목](09_unverified_items.md) · [전체 목차](../README.md) · [비교 화면](../index.html)
