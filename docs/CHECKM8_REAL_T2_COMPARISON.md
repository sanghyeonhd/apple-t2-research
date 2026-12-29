**checkm8-real의 T2 관련 자료와 Checkm8.info 6.0 비교**

로컬 저장소 16개의 최상위 README를 대상으로 기종·목적을 분류하고, 관련성이 있는 7개 저장소의 파일 구조·의존성 선언을 추가 확인했다. 읽을 문서와 일반 자료 처리 소스는 `t2-repo-comparison/snapshots/`에 복사했다. 원본 코드를 실행·컴파일·수정하지 않았다.

**확인된 공통점은 기기 통신, 파일 전송, 속성 목록·인증서 등 일반 자료 처리 기능이다. 설치된 상용 앱과 동일한 구현이거나 A2141에서 그대로 사용할 수 있다는 증거는 확보하지 못했다.** 특히 문서에 T2가 언급되는 것, 포함된 펌웨어 자료의 지원 기종, 프로젝트 자체의 작동 지원은 서로 다른 판단이다.

사용자가 지정한 MacBook Pro 16형 2019 모델군은 Apple의 T2 탑재 목록에 해당한다. Apple의 모델 식별 문서는 이 모델군에 `MacBookPro16,1`과 `MacBookPro16,4`를 기재한다. 이번 작업에서 실제 대상 장비의 내부 식별자를 새로 읽지는 않았다. [Apple T2 탑재 모델](https://support.apple.com/en-us/103265) · [Apple 모델 식별 문서](https://support.apple.com/en-us/108052)

16개 최상위 README에서 `A2141`, `EMC 3347`, `MacBookPro16,1`, `MacBookPro16,4`의 명시적 언급은 찾지 못했다. 이것이 미지원의 증명은 아니지만 A2141 시험 완료를 주장할 근거도 아니다. [검색어와 README 행 번호](/Users/deniallee/Desktop/apple-t2-research/t2-repo-comparison/readme-target-terms.json)

| 저장소 | README 및 소스 구조에서 확인한 역할 | 설치본과 겹치는 범위 | 입증되지 않은 부분 |
|---|---|---|---|
| `apple-t2-xpc` | macOS↔T2 통신 연구. Python의 XPC 자료형·래퍼, 패킷 해석 코드, HTTP/2 모듈 묶음과 진단 클라이언트가 있다. | 장치 통신·진단이라는 목적 수준의 공통점 | Checkm8의 MobileDeviceFramework·libimobiledevice가 이 프로젝트의 XPC/HTTP2 구현을 사용한다는 근거 없음 |
| `t8012-DTS` | README는 T2 내부 저장장치 접근·자료 전송을 설명한다. Python 보조 모듈과 펌웨어 메타데이터·이미지·가공 산출물·네이티브 도구가 함께 있다. | USB 기기 처리와 파일·자료 전송의 기능 범주. Checkm8에는 libirecovery, libimobiledevice, NMSSH/SFTP가 존재 | Checkm8의 저장장치 마운트 방식이나 전체 펌웨어 처리 흐름이 같다는 증거 없음. A2141 작동 미검증 |
| `apple-knowledge` | bridgeOS·T2·Apple 형식 문서와 YAML·스키마·심볼 자료. Jekyll/Ruby 기반 문서 구조 | plist·펌웨어 형식·기기 통신을 해석할 때의 참고 주제 | Checkm8에 포함된 실행 구성 요소로 확인된 것이 아님 |
| `go-aapl-integrity` | README는 Apple 무결성 형식 검증을 표방한다. `pkg/`에 chunklist·IMG4·trustcache 등의 형식별 모듈, `cmd/`와 `testdata/`가 있다. Go의 x509·ASN.1·binary 패키지 참조 확인 | 인증서·바이너리 자료 해석이라는 일반 기능 범주 | Checkm8의 OpenSSL/X509 코드가 이 Go 구현 또는 각 Apple 형식 검증을 포함한다는 근거 없음. 형식별 완성도 미검증 |
| `bibimbap` | README에 T8012 Mac이 명시된다. 로컬 구성은 README·LICENSE와 빌드별 plist 자료 7개다. | plist라는 자료 형식의 공통점만 확인 | Checkm8의 libplist 존재만으로 같은 설정 동작을 입증할 수 없음. 보안 상태 변경 내용·적용 호환성은 분석 제외 |
| `smcutil` | README는 T1 및 이전 기기의 SMC 자료를 읽고 검증·분리하는 Ruby 도구라고 설명한다. `file_reader`, `file_validator`, `file_extractor` 등으로 분리되며 OpenSSL 참조가 있다. | 파일 처리·암호 라이브러리 사용이라는 일반 범주 | T2 전용 도구로 분류할 근거 없음. Checkm8의 동일 SMC 분석 기능도 미확인 |
| `usbpatchd` | README의 주 대상은 iOS이며 시험 환경도 iOS로 적혀 있다. 다만 파일 구조에는 bridgeOS라는 이름의 서비스 설정 자료도 있다. 설치 스크립트와 장치용으로 보이는 `root/` 묶음이 중심이다. | SSH·USB 통신이라는 넓은 주제. Checkm8의 NMSSH는 SSH 클라이언트 역할을 제공 | README와 번들 명칭만으로 T2/A2141 실행 지원을 확정할 수 없음. 서비스 측 자료와 호스트 클라이언트 구현은 동일 역할이 아님 |

위 표는 README의 설명, 파일명·의존성·일반 자료 처리 구조와 기존 설치본 조사 결과를 연결한 것이다. 우회 성공률·취약점 적용 대상·패치 방법을 비교하거나 특정 코드를 상용 앱의 우회 기능에 대응시키지 않았다. [저장소별 HEAD와 사본 해시](/Users/deniallee/Desktop/apple-t2-research/t2-repo-comparison/repository-manifest.json) · [소스 구조와 import 선언](/Users/deniallee/Desktop/apple-t2-research/t2-repo-comparison/source-structure.json)

**설치본을 기준으로 한 기능 대조**

| 기능 | Checkm8.info 6.0에서 확인한 근거 | 저장소 측 근거 | 판단 |
|---|---|---|---|
| 기기 연결·서비스 통신 | MobileDeviceFramework, libimobiledevice, libusbmuxd, iproxy 포함 | apple-t2-xpc의 통신 계층, t8012-DTS의 USB 의존성·자료 처리 구조 | 기능 범주는 겹친다. 프로토콜·호출 흐름 동일성은 미확인 |
| SSH·파일 송수신 | NMSSH의 연결·SFTP 읽기/쓰기 메서드 선별 디컴파일 | usbpatchd의 SSH 관련 서비스 자료, t8012-DTS의 자료 전송 목적 | 역할 수준의 관련성. 같은 라이브러리 구현으로 확인하지 않음 |
| 기기 속성·plist 처리 | I/O Registry 속성 조회 호출과 libplist 포함 | apple-knowledge의 자료 형식 설명, bibimbap의 plist 자료 | 자료 형식이 같아도 수행 동작이 같다는 뜻은 아님 |
| 인증서·무결성 | OpenSSL 라이브러리와 X509 검증 API 호출 | go-aapl-integrity의 x509/ASN.1, smcutil의 OpenSSL 참조 | 범용 기능의 공통점. Apple 전용 무결성 처리까지 동일하다고 판정하지 않음 |
| 외부 정보 조회 | 주 실행 파일 안에 libcurl·TLS·소켓 코드 존재. 제품 서버·전송 본문은 미확인 | t8012-DTS의 펌웨어 메타데이터 API 및 보관된 CDN 주소 | 서로 다른 자료의 증거다. 저장소의 주소를 Checkm8 서버 목록으로 옮겨 적을 수 없음 |

설치본 측 근거는 [Ghidra 정적 분석](/Users/deniallee/Desktop/apple-t2-research/CHECKM8_6_GHIDRA_PRIVACY.md), [NMSSH 추가 분석](/Users/deniallee/Desktop/apple-t2-research/NMSSH_PRIVACY_FOLLOWUP.md), [파일별 집계](/Users/deniallee/Desktop/apple-t2-research/ghidra-audit/summary.json)다. 주 앱과 NMSSH의 전체 자동 분석에는 시간 제한이 있었고, 실제 앱·기기 통신은 수행하지 않았다.

**호스트 실행 파일과 장치 리소스의 구분**

이번에는 확장자에 관계없이 파일 헤더를 조사했다. `t8012-DTS`의 Mach-O 파일 19개는 x86_64 전용 16개, ARM64 전용 2개, 양쪽 아키텍처를 포함한 1개로 나뉜다. `usbpatchd`에서 확인한 Mach-O 106개는 ARM64다. Checkm8 설치본의 기존 조사 대상 Mach-O 14개는 x86_64였다. 이 차이는 호스트 도구와 다른 실행 환경의 자료가 섞여 있음을 판단할 단서다. CPU 형식만으로 운영체제·펌웨어 호환성이나 실행 안전성을 보증하지 않는다. [헤더 검사 결과](/Users/deniallee/Desktop/apple-t2-research/t2-repo-comparison/binary-architecture-summary.json)

일반 통신·암호 라이브러리 이름을 제한적으로 검색해 설치본의 보조 구성 요소 12개와 파일 해시도 비교했다. 이름 조건에 맞은 저장소 파일은 HACKTIVATOR 안의 iproxy 6개였으며, 설치본과 전체 파일 해시가 일치하는 것은 없었다. 이는 지정한 이름·파일 범위에만 해당한다. 다른 이름, 정적 링크, 수정 빌드, 파일 일부의 코드 재사용은 배제할 수 없다. [제한적 구성 요소 비교](/Users/deniallee/Desktop/apple-t2-research/t2-repo-comparison/common-components.json)

나머지 저장소도 README의 대상은 확인했다. `HACKTIVATOR`, `a12-bypass`, `tr4mpass` 계열은 iOS·iPhone·iPad 대상으로 설명하며, 이를 Mac T2 지원으로 해석하지 않았다. `Bypass-Mac-MDM`과 `bypass-mdm`은 macOS MDM 등록을 대상으로 설명한다. 두 iOS triage 저장소는 iOS 진단·사고 대응 자료다. 일부 문서에 Checkm8 설치본과 같은 라이브러리 이름이 등장하지만 이는 코드 동일성이나 A2141 호환성의 근거가 아니다. [문서·의존성 명칭 검색](/Users/deniallee/Desktop/apple-t2-research/t2-repo-comparison/dependency-mentions.json)

`t8012-DTS`의 추가 자료 분류와 메타데이터·일반 파일 처리 분석은 [별도 심층 보고서](/Users/deniallee/Desktop/apple-t2-research/T8012_DTS_MATERIALS_REVIEW.md)에 정리했다. 원본 저장소·앱·기기를 변경하지 않았고, 패치·우회 코드의 구현·실행 절차·결합 방법은 검토하지 않았다. 최상위 README의 과거 연구 보고서 링크 중 Duo 링크는 조사 시 일반 블로그로 이동해, 원래 연구 내용을 확인한 출처로 사용하지 않았다.
