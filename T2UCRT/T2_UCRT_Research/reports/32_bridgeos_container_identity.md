# 32  bridgeOS의 시스템 컨테이너 식별자와 경로 기록

2026년 12월 22일 · MacBookPro15,1 · Apple T2 · macOS 15.7.4 (24G517)

**이 T2의 일반적인 자기 컨테이너 조회에 쓰일 것으로 보이는 식별자는 `com.apple.mobileactivationd`다.** 두 bridgeOS 배포본에서 이 프로그램의 코드 서명 식별자와 관리자의 기본 조회 규칙을 확인했다. 이 맥북의 실행 중인 T2에서 조회 인자나 경로 문자열을 관찰하지는 않았다.

| 판정 대상 | 상태 | 확인 결과 |
| --- | --- | --- |
| 프로그램 서명 식별자와 서비스 이름 | CONFIRMED | 두 값 모두 `com.apple.mobileactivationd` |
| 컨테이너 종류 | CONFIRMED | `systemData` · 클래스 12 |
| 식별자 목록을 생략한 일반 자기 조회 | CONFIRMED | 클라이언트의 코드 서명 식별자 하나를 조회 목록에 넣는 경로가 있다. |
| 이 T2의 실제 요청에 적용된 식별자 | INFERRED | 위 규칙을 적용하면 `com.apple.mobileactivationd`가 된다. |
| 절대경로 원문을 영구 기록하는 특정 파일이나 DB | UNKNOWN | 컨테이너 메타데이터와 캐시의 역할은 확인했다. 경로 전체가 디스크에 문자열로 저장되는 위치는 특정하지 못했다. |
| 이 기기의 실제 파일 경로, 원문, SHA-256 | UNKNOWN | 공개 조회 결과에서 이 T2의 말단 인증서를 식별할 수 없었다. |

## 식별자를 선택하는 방법

[bridgeOS 10.3 · 23P3120](https://ipsw.me/download/iBridge2%2C3/23P3120/)과 [bridgeOS 11.0 · 24P6005](https://ipsw.me/install/iBridge2%2C3/24P6005/)의 Apple 배포 OS 이미지를 차례로 읽기 전용으로 열었다. 두 이미지의 SHA-384와 각 프로그램의 SHA-256을 [29번 조사](29_bridgeos_ucrt_delivery.md)와 대조했다.

- [31번 조사](31_bridgeos_container_resolution.md)에서 확인한 클라이언트 코드는 별도 식별자 목록을 지정하지 않는다. 두 빌드의 `Container.Class.systemData.plist`에서 이 조회가 시스템 데이터 클래스임을 확인했다.
- 두 관리 프로그램 `containermanagerd`와 `containermanagerd_system`이 공통으로 사용하는 `ContainerManagerCommon`에서 조회 처리 코드를 확인했다. 명시적인 목록이 없는 서명된 클라이언트의 일반 자기 조회에서는 요청 프로그램의 코드 서명 정보에서 식별자를 얻어 조회 목록을 구성한다.
- 두 배포본 모두 `mobileactivationd`의 서명 식별자와 서비스 이름이 일치했다. [Apple의 코드 서명 식별자 설명](https://developer.apple.com/documentation/technotes/tn3127-inside-code-signing-requirements/)에 따라 서명에서 직접 읽은 값을 사용했다. 이 문자열로 디렉터리 이름이나 UUID를 확정할 수 없다.

## 경로와 메타데이터는 어디에 있는가

| 위치 또는 구조 | 두 빌드에서 확인한 기능 |
| --- | --- |
| 컨테이너 루트의 `.com.apple.mobile_container_manager.metadata.plist` | 관리 코드가 이 이름을 루트 URL에 결합해 메타데이터를 읽는다. 식별자, UUID, 컨테이너 클래스, 사용자 식별 정보 필드를 확인했다. |
| 관리자의 `MCMContainerCacheEntry` | 식별자, UUID, 컨테이너 경로 객체를 함께 다룬다. 이 기기의 실제 캐시 내용은 읽지 않았다. |
| `MCMContainerPath` | 클래스별 기본 위치에 디렉터리 구성요소를 결합해 루트 URL을 만들고, 데이터 위치를 따로 계산할 수 있다. |
| `mobileactivationd` | 시스템에서 받은 기준 경로를 프로세스 안에서 재사용한다. [30번 조사](30_bridgeos_ucrt_path.md)의 상대경로 `Library/activation_records/ucrt.pem`을 여기에 적용한다. |

메타데이터를 해석하는 함수는 컨테이너 경로 객체를 별도 인수로 받는다. 확인한 필드 이름은 `MCMMetadataIdentifier`, `MCMMetadataUUID`, `MCMMetadataContentClass`, `MCMMetadataUserIdentity`다. 해당 코드에서 절대경로 전체가 든 별도 필드는 확인하지 못했다. 다른 저장 방식의 존재 여부까지 판정할 근거는 부족하다.

메타데이터 파일은 이미 찾은 루트를 기준으로 읽는다. 이 파일명을 아는 것만으로는 이 Mac에 할당된 위치를 역산할 수 없다. 또한 관리자가 쓰는 컨테이너 루트와 프로그램이 받은 데이터 폴더를 동일한 경로로 가정하지 않았다.

## 현재 Mac에서 직접 확인한 범위

- 진단 메타데이터에는 23P3120이 표시됐다. T2에서 실제로 사용한 컨테이너 경로나 UCRT 지문을 담은 필드는 없었다.
- macOS의 두 컨테이너 관리자 로그를 각각 1일 범위로 조회했다. `mobileactivationd` 또는 `ucrt.pem` 언급은 각각 0건이었다. 한 조회는 처음에 시간 초과가 발생해 다시 실행했다. 이 로그는 호스트 측 기록이므로 bridgeOS의 요청 유무를 판정할 수 없다.
- macOS `mobileactivationd`의 30일 범위에서 UCRT 관련 12건을 확인했다. 경로, PEM 시작 표지, 지문 후보는 0건이었다. 시계 조정 경고가 있어 전체 기간의 보존은 확정하지 않았다.
- 로그인·시스템·시스템 루트 키체인에서 공개 인증서 211건, 중복 제외 209장을 다시 대조했다. 기기 UCRT 후보는 0건이었다. 시스템 정보와 IORegistry에서도 기기 말단을 식별하지 못했다.

두 배포 이미지와 임시 분석 캐시는 정리했다. 실제 T2의 보호 저장소, 활성화 레코드, 개인키는 열지 않았다. 시스템 설정 변경이나 브리지 요청 없이 확인했다.

[빌드별 증거와 로컬 집계](../data/bridgeos_container_identity.json) · [호스트 공개 조회 코드](../references/check_container_public_view.py) · [미확인 사항](09_unverified_items.md) · [목차](../README.md) · [비교 화면](../index.html)
