# 31  bridgeOS가 UCRT의 기준 경로를 결정하는 방식

2026년 12월 22일 · MacBookPro15,1 · Apple T2 · macOS 15.7.4 (24G517)

**bridgeOS의 `mobileactivationd`는 처음 경로가 필요할 때 시스템에 컨테이너를 조회한다. 조회 결과에서 기준 디렉터리를 읽어 같은 프로세스에서 재사용한다.** 이 맥북의 T2가 실제로 반환받은 경로 문자열과 기기별 인증서 지문은 공개 정보에서 확인할 수 없었다.

| 확인 항목 | 결과 |
| --- | --- |
| 기준 경로 결정과 재사용 | CONFIRMED · 두 bridgeOS 배포본에서 동일한 호출 관계를 확인했다. |
| 기준 경로 이후의 부분 | CONFIRMED · `Library/activation_records/ucrt.pem` |
| 실제 T2에 할당된 절대경로 및 파일의 존재 | UNKNOWN · 실행 중인 T2의 조회 결과는 관찰하지 않았다. |
| 기기 인증서 원문과 첫 인증서의 DER SHA-256 | UNKNOWN · 기기 인증서에 대응하는 공개 자료를 찾지 못했다. |

## 배포본에서 확인한 처리 순서

[bridgeOS 10.3 · 23P3120](https://ipsw.me/download/iBridge2%2C3/23P3120/)과 [bridgeOS 11.0 · 24P6005](https://ipsw.me/install/iBridge2%2C3/24P6005/)의 Apple 배포 이미지를 읽기 전용으로 검사했다. OS 이미지 SHA-384와 프로그램 SHA-256은 [이전 검사](29_bridgeos_ucrt_delivery.md) 결과와 일치했다. 이번에는 실행 파일과 함께 배포되는 시스템 라이브러리의 동작도 대조했다.

1. **실행 설정** · 두 빌드 모두 시스템 컨테이너 사용 설정이 켜져 있다. 서비스 실행 설정에 기준 디렉터리, 고정 컨테이너 경로 또는 홈 경로를 따로 지정한 항목은 없었다.
2. **시스템에 조회** · `mobileactivationd`가 `container_system_path_for_identifier`에 별도 식별자 문자열을 넘기지 않는다. 시스템 라이브러리는 시스템 컨테이너 종류와 실행 플랫폼을 반영해 조회한다. 이 경로에서는 명시적인 식별자 목록이나 그룹 목록을 지정하지 않았다.
3. **경로 반환** · 라이브러리는 조회 결과의 첫 객체에서 경로를 읽어 복사한다. 컨테이너 관리 서비스와 통신할 수 있는 코드가 있다. 실제 T2에서 어느 프로세스가 이 요청을 처리했는지, 어떤 식별자와 저장 디렉터리를 연결했는지는 확인하지 못했다.
4. **재사용과 파일명 결합** · 기준 경로와 UCRT 하위 디렉터리에 각각 [Apple의 일회성 초기화 방식](https://developer.apple.com/documentation/dispatch/dispatch_once_t)이 쓰인다. 같은 프로세스에서 처음 구한 값을 재사용하며 [30번에서 확인한 상대경로](30_bridgeos_ucrt_path.md)를 적용한다. 재시동 이후에도 동일한 경로가 유지되는지는 별개다.

서비스 이름 `com.apple.mobileactivationd`가 그대로 폴더명이라는 증거는 없다. [Apple의 일반 앱 컨테이너 설명](https://developer.apple.com/library/archive/technotes/tn2406/_index.html)은 iOS 앱 대상이다. 해당 문서에서 다루는 디렉터리나 UUID 규칙을 T2의 시스템 컨테이너에 대입하지 않았다.

## 이 맥북에서 직접 확인한 결과

| 대상 | 관찰 결과 |
| --- | --- |
| Intel용 macOS 프로그램 | Apple 서명과 28번 조사의 파일 해시 일치를 확인했다. 같은 서비스 이름을 사용해도 bridgeOS에 있는 시스템 컨테이너 설정은 이 프로그램에 없었다. |
| T2 진단 메타데이터 | 빌드 23P3120이 표시됐다. 컨테이너나 UCRT·인증서·지문 관련 필드는 없었다. 컨트롤러 정보에는 빌드가 두 개 표시된다. |
| 공개 키체인 | 로그인 33건, 시스템 24건, 시스템 루트 154건. 서로 다른 209장 중 기존 중간 CA의 서명, UCRT OID 또는 이름에 일치하는 후보 0건. |
| 시스템 정보와 IORegistry | 관련 속성명 후보 15개에서 일치 항목 0건. 대조용 model 속성은 확인됐다. |
| 기존 macOS 통합 로그 | 30일 범위를 요청해 관련 기록 12건을 집계했다. 파일명, 컨테이너 문구, 인증서 원문 표지 및 지문 후보는 모두 0건이었다. 시계 조정 경고가 있었다. |
| Spotlight | `ucrt.pem` 이름의 결과 0건. 기존 대조 파일도 검색되지 않아 파일 부재를 판정하는 데 사용하지 않았다. |

[브리지 응답 코드](29_bridgeos_ucrt_delivery.md)에서 확인한 성공 응답의 인증서 데이터는 첫 번째 인증서의 DER이다. 컨테이너 절대경로를 반환하는 항목은 이 응답에서 확인되지 않았다. [Apple의 증명 절차](https://support.apple.com/ko-kr/guide/security/sec97eb9e2f2/web)에도 이 기기에서 해당 값을 일반 사용자에게 공개하는 절차를 찾지 못했다.

검사는 Apple 배포본과 해당 Mac에서 공개적으로 읽을 수 있는 정보에 한정했다. T2의 실제 컨테이너나 활성화 레코드·개인키를 열지 않았고 인증 요청이나 브리지 호출도 하지 않았다. 공개 배포 이미지와 분석용 임시 파일은 정리했다.

[검증 결과](../data/bridgeos_container_resolution.json) · [macOS 공개 조회 재검사 코드](../references/check_container_public_view.py) · [미확인 사항](09_unverified_items.md) · [목차](../README.md) · [비교 화면](../index.html)
