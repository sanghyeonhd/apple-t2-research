# 30  bridgeOS의 UCRT 파일명과 이 Mac에서 확인할 수 있는 지문

2026년 12월 22일 · MacBookPro15,1 · Apple T2 · macOS 15.7.4 (24G517)

**T2용 bridgeOS의 `mobileactivationd` 시스템 컨테이너를 기준으로 확인한 인증서 경로는 `Library/activation_records/ucrt.pem`이다.** 이 Mac의 실제 T2에서 컨테이너가 배정받은 절대경로, 기기 UCRT 원문과 SHA-256 지문은 확인하지 못했다.

| 항목 | 판정 | 확인 범위 |
| --- | --- | --- |
| 운영체제와 기준 폴더 | CONFIRMED | bridgeOS의 `mobileactivationd` 시스템 컨테이너 |
| 컨테이너 안의 위치 | CONFIRMED | `Library/activation_records/ucrt.pem` |
| 이 T2에서 사용 중인 절대경로와 파일의 존재 | UNKNOWN | 컨테이너 기준 위치를 실행 중에 얻는다. 실제 T2의 파일시스템은 열지 않았다. |
| 첫 인증서의 DER 및 SHA-256 | UNKNOWN | 공개 조회 범위에서 이 Mac의 기기 인증서를 식별하지 못했다. |

## 경로를 대조한 근거

[29번 조사](29_bridgeos_ucrt_delivery.md)와 같은 두 Apple 배포본의 암호화되지 않은 OS 이미지를 읽기 전용으로 열었다. OS 이미지 SHA-384는 배포 명세와 일치했으며 프로그램 SHA-256은 지난 검사와 같았다. 두 빌드에서 시스템 컨테이너를 사용하는 설정과 저장·조회 코드가 참조하는 디렉터리 및 파일명 상수를 대조했다.

| Apple 배포본 | 컨테이너 안의 상대경로 | 배포 OS 이미지에 있는 동명 파일 |
| --- | --- | --- |
| [bridgeOS 10.3 · 23P3120](https://ipsw.me/download/iBridge2%2C3/23P3120/) | `Library/activation_records/ucrt.pem` | 0건 |
| [bridgeOS 11.0 · 24P6005](https://ipsw.me/install/iBridge2%2C3/24P6005/) | `Library/activation_records/ucrt.pem` | 0건 |

컨테이너를 정하는 코드는 운영체제가 반환한 기준 위치를 쓴다. 이 장치에서 그 값이 무엇인지는 배포본만으로 알 수 없다. macOS의 사용자 홈이나 시스템 루트 아래에 상대경로를 붙여도 T2의 파일 위치가 되지 않는다. 배포본에서 파일명이 확인된 것과 실제 사용 중인 기기에 해당 파일이 존재하는지도 구분했다.

## 이 맥북에서 직접 확인한 범위

| 검사 | 관찰 결과 |
| --- | --- |
| 공개 인증서 | 로그인 33건, 시스템 24건, 시스템 루트 154건. 총 211건이고 서로 다른 인증서는 209장이다. |
| UCRT 후보 | 기존 FDRDC-UCRT-SUBCA 공개키로 서명이 검증된 인증서 0건. UCRT 말단 OID 또는 이름이 일치하는 인증서도 0건이다. |
| 대조군 | 기존 iPhone 7 표본은 발급자 서명과 OID가 모두 일치했다. Apple 테스트 표본은 OID가 일치했고 배포용 중간 CA로 서명이 검증되지 않았다. |
| 시스템 정보·IORegistry | 두 컨트롤러 빌드가 표시됐다. 기기 인증서나 지문 관련 속성명 후보 15개에 일치 항목이 없었다. 대조 속성 `model`은 확인했다. |
| macOS Spotlight | `ucrt.pem`, `ucrt.der`, `ucrt.cer`, `ucrt.crt` 이름 검색에서 0건이었다. 이 작업 폴더의 대조 파일도 검색되지 않아 파일이 없다고 판정하지 않았다. |
| 기존 macOS 로그 | `mobileactivationd`의 30일 범위에 UCRT 관련 12건이 있었다. PEM 시작 표지, 파일명, SHA-256·지문 문구, 32바이트 길이의 16진수 후보는 0건이었다. 시계 조정 경고가 있어 전체 기간 보존은 확정할 수 없다. |

## 어느 값을 지문으로 볼 것인가

[배포본의 조회 코드](29_bridgeos_ucrt_delivery.md)는 저장된 PEM의 첫 번째 인증서를 읽어 DER로 돌려준다. 기기 UCRT를 비교하려면 그 인증서의 DER 바이트에 SHA-256을 적용해야 한다. [인증서 PEM 형식](https://www.rfc-editor.org/rfc/rfc7468.html#section-5.1)과 [Apple의 인증서 데이터 API](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/trust/headers/SecCertificate.h#L80-L87)를 참고했다. PEM 파일 전체, 발급 CA, 공개키 또는 다른 기기의 해시를 이번 Mac의 지문으로 대체하지 않았다.

실제 T2의 보호 저장소·활성화 레코드·개인키를 읽지 않았다. 브리지 요청이나 시스템 설정 변경을 하지 않았다. [Apple의 증명 문서](https://support.apple.com/ko-kr/guide/security/sec97eb9e2f2/web)에서도 이 기기의 인증서 원문이나 지문을 macOS 일반 사용자에게 반환하는 방법을 확인하지 못했다.

[빌드별 검사 및 로컬 집계](../data/bridgeos_ucrt_path.json) · [공개 키체인 재검사 코드](../references/check_public_ucrt_match.mjs) · [미확인 항목](09_unverified_items.md) · [목차](../README.md) · [비교 화면](../index.html)
