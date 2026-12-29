# 29  Intel T2용 bridgeOS의 UCRT 검증과 Mac으로의 반환

2026년 12월 22일 · MacBookPro15,1 · Apple T2 · macOS 15.7.4 (24G517)

**Apple이 배포한 T2용 bridgeOS 10.3과 11.0의 `mobileactivationd`에 모두 `verify_ucrt`, FDRDC-UCRT-SUBCA, SEP Root CA가 있다.** 정상 저장 경로에서 검증에 사용한 PEM의 첫 인증서를 나중에 읽어 Mac에 돌려주는 구조다. 특정 응답의 인증서가 이 T2에서 실제 검증을 통과했는지는 **UNKNOWN**이다.

| 질문 | 판정 | 근거 |
| --- | --- | --- |
| 실제 bridgeOS 배포본에 함수와 두 CA가 있는가 | CONFIRMED | Apple 배포본 두 개의 OS 이미지에서 `/usr/libexec/mobileactivationd`를 각각 확인했다. [28번](28_ucrt_pem_sources.md)의 macOS용 ARM 코드와 별개로 검사했다. |
| 이 Mac에 가장 잘 맞는 빌드는 무엇인가 | INFERRED | T2의 최근 진단 메타데이터는 10.3, 23P3120이었다. 호스트 로그도 이 빌드를 지지한다. |
| 브리지가 무엇을 돌려주는가 | CONFIRMED | 두 배포본에서 UCRT 조회 성공 경로가 저장된 PEM의 첫 번째 인증서를 DER로 변환해 응답한다. |
| 그 인증서가 앞서 검증한 말단인가 | INFERRED | 저장과 조회가 같은 파일을 지정한다. 그 사이의 변경 이력과 실제 메모리 객체는 관찰하지 않았다. |
| 현재 T2의 실제 파일·응답 지문과 일치하는가 | UNKNOWN | 실행 중인 T2의 파일이나 반환 원문을 직접 얻지 않았다. |

## 현재 Mac에서 직접 확인한 버전

컨트롤러 정보는 23P3120과 24P6005를 함께 표시했다. 같은 Mac에서 최근 부팅 뒤 갱신된 T2 진단 메타데이터에 `Bridge OS 10.3`과 `23P3120`이 함께 있었다. 이를 바탕으로 두 빌드를 모두 비교했다. [초기 시스템 정보](02_system_environment.md)의 관측 범위를 넓혔다.

macOS의 `mobileactivationd` 기존 1일 로그에서 23P3120과 버전·빌드 문구가 함께 나온 기록이 2건이었다. 24P6005, 검증 함수명, 반환 함수명, 두 CA 이름은 각각 0건이었다. 두 기록에 UCRT 문구는 없었다. 여러 프로세스를 묶은 조회는 시간 초과로 제외했다. 시계 조정 경고가 있어 정확한 실행 시점이나 로그 보존 기간은 확정하지 않았다.

## 두 배포본의 독립적인 확인

[23P3120 공개 목록](https://ipsw.me/download/iBridge2%2C3/23P3120/)과 [24P6005 공개 목록](https://ipsw.me/install/iBridge2%2C3/24P6005/)에서 Apple 배포 주소를 확인했다. 실제 검사에 쓴 파일은 Apple CDN의 Intel T2용 복원 패키지에서 읽었다. 각 패키지의 32개 빌드 항목은 같은 OS 이미지와 다이제스트를 지정했다.

| 검사 항목 | bridgeOS 10.3 · 23P3120 | bridgeOS 11.0 · 24P6005 |
| --- | --- | --- |
| OS 이미지 SHA-384와 BuildManifest | 일치 | 일치 |
| 이미지 내부 버전 | Bridge OS 10.3 | Bridge OS 11.0 |
| `mobileactivationd`의 ARM64 실행 파일 크기 | 751,328바이트 | 773,536바이트 |
| 프로그램의 코드 해시와 배포본 신뢰 캐시 | 일치 | 일치 |
| `verify_ucrt` → `evaluateUCRTTrustWithCerts` 직접 호출 | 1곳 | 1곳 |
| FDRDC-UCRT-SUBCA / SEP Root CA | 각 1장 | 각 1장 |

프로그램의 서명은 두 빌드 모두 ad hoc 형태였다. 파일의 코드 무결성 검사와 해당 빌드의 정적 신뢰 캐시에서 프로그램 코드 해시가 한 번씩 나타나는 것을 확인했다. 캐시 자체의 SHA-384도 배포 명세와 일치했다. [Apple의 신뢰 캐시 설명](https://support.apple.com/ko-kr/guide/security/sec7d38fbf97/web)을 참고했다. 전체 IPSW를 받지 않아 전체 아카이브의 해시는 직접 검증하지 않았다.

## 인증서가 검증되고 반환되는 순서

1. **저장 시 검증** · `storeUCRT`가 전달받은 PEM을 `verify_ucrt`에 넘긴다. 검증 함수가 인증서 세 장을 처리하는 `evaluateUCRTTrustWithCerts`를 호출한다. 정상 저장 경로에서 같은 PEM 데이터가 저장 단계에 전달된다.
2. **조회 시 선택** · `copyUCRT`는 저장할 때와 동일한 위치를 계산해 PEM에서 첫 번째 인증서로 X.509 객체를 만든다. 두 CA를 함께 돌려주는 처리는 이 경로에서 보이지 않았다.
3. **Mac으로의 응답** · `com.apple.mobileactivationd.bridge` 수신 코드와 연결된 `copyUCRTMacOS`가 조회 결과에서 DER를 얻는다. 응답을 구성하는 코드가 이 값을 Mac이 읽는 응답 항목에 옮긴다. 두 빌드 모두 해당 항목과 이 Mac의 Intel용 코드가 읽는 항목의 값이 일치했다.
4. **Mac에서 재생성** · [27번 조사](27_bridge_ucrt_identity.md)에서 확인한 것처럼 호스트는 받은 DER로 인증서 객체를 새로 만든다. 같은 인증서가 건너가더라도 두 운영체제에서 같은 메모리 객체를 쓰는 것은 아니다.

조회와 응답 함수에서 `verify_ucrt`로 직접 연결되는 호출은 각각 0곳이었다. 매번 전송 직전에 재검증하는지는 확정할 수 없다. 이 코드만으로 이 맥북의 요청이 실제 성공했거나 현재 저장된 인증서가 특정 시점의 검증 입력과 같다고 판정할 수도 없다.

## 공개 CA 원문 비교

각 배포본의 PEM을 디코딩한 다음 별도로 OpenSSL에서 X.509 DER로 변환했다. 기존 연구용 DER 및 [같은 Mac의 macOS 내장 사본](28_ucrt_pem_sources.md)과 모두 일치했다.

| 인증서 | DER | SHA-256 |
| --- | --- | --- |
| [FDRDC-UCRT-SUBCA](../references/public/FDRDC-UCRT-SUBCA.der) | 539바이트 | `cbcb453fc59c36f7edef85c6cb2098bf61bc86d6c71c04c342898e4d8fa53e8d` |
| [SEP Root CA](../references/public/SEP-Root-CA.der) | 504바이트 | `d1df8200f3894ee996f377df763b0a168fd96c58c03ec9b05fa56479c0e8c9e7` |

위 지문은 기기별 UCRT의 지문과 구분해야 한다. [Apple의 증명 문서](https://support.apple.com/ko-kr/guide/security/sec97eb9e2f2/web)는 UCRT의 용도를 설명한다. 이 문서로 개별 Mac의 응답이 검증됐는지는 알 수 없다.

## 범위와 재검사

암호화되지 않은 Apple 배포 OS 이미지를 읽기 전용으로 연결해 필요한 파일을 대조한 뒤 연결을 해제하고 임시 이미지를 삭제했다. 기존 Catalina 설치 파일을 변경하지 않았다. 실제 T2에 새 요청을 보내지 않았고 펌웨어 설치, 보호된 저장소·활성화 레코드·개인키 열람, 시스템 설정 변경은 하지 않았다.

[검증 데이터](../data/bridgeos_ucrt_delivery.json)에 Apple 배포 주소와 이미지·프로그램의 해시, 집계 결과를 남겼다. [재검사 코드](../references/check_bridgeos_public_ca.py)는 같은 빌드의 배포 프로그램 파일 두 개가 있을 때 CA와 직접 호출을 대조한다. 원본 프로그램은 프로젝트에 포함하지 않았다. 저장·조회와 응답 항목의 연결은 별도 정적 대조 결과다.

[미확인 사항](09_unverified_items.md) · [목차](../README.md) · [비교 화면](../index.html)
