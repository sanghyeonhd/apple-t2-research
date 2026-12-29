**t8012-DTS 자료 및 일반 처리 모듈 심층 확인**

`t8012-DTS`에는 T2 관련 자료가 상당량 포함돼 있다. 전체 215개 파일 중 203개가 `resources/`에 있고, Python 소스 외에 보관된 펌웨어 목록, BuildManifest, 이미지, 가공된 것으로 명명된 산출물과 네이티브 도구가 함께 들어 있다. **이 자료의 존재는 확인했지만, 각 자료의 생성 과정·공식 배포본과의 동일성·현재 A2141 작동 여부는 확인하지 않았다.**

분석 기준은 로컬 HEAD가 `7ba2380`인 작업 폴더이며, 읽을 일반 처리 소스·기종 JSON·주요 자료의 별도 사본을 만들었다. 작업 폴더의 모든 파일이 해당 커밋에 포함됐는지까지 대조한 것은 아니다. 아래 내용은 사본의 정적 확인 결과다. 파일 삭제·다운로드·압축 해제·이미지 마운트·펌웨어 변경 명령을 실행하지 않았다.

| 구역 | 파일 수 | 확인한 구성과 한계 |
|---|---:|---|
| 최상위 | 5 | README, Python 실행 제어 파일, 의존성 목록, 기종 JSON 등. 실행 제어 흐름은 분석하지 않음 |
| `iospythontools/` | 7 | 메타데이터·일반 파일 처리 보조 코드와 캐시 |
| `resources/` 바로 아래 | 11 | 이미지·plist·서명 관련 확장자의 자료, Python 파일 등. 인증 자료의 값이나 사용 흐름은 추출하지 않음 |
| `resources/StagedFiles/` | 30 | IM4P·IMG4·raw 자료와 `.patched`, `.pwn`, `.bpatch` 등으로 명명된 파일. 변경 내용·적용 방법은 미분석 |
| `resources/bin/` | 18 | 네이티브 보조 도구와 기타 파일. 실행하지 않음 |
| `resources/iospythontools/` | 12 | 보조 Python 소스와 바이트코드 캐시 |
| 저수준 기기 제어 소스 묶음 2개 | 129 | Python·어셈블리·바이너리 등. 우회·패치 구현과 호출 경로는 분석 제외 |
| `resources/__pycache__/` | 3 | Python 캐시. 역컴파일·실행하지 않음 |

파일 구조는 [저장소 목록](/Users/deniallee/Desktop/apple-t2-research/t2-repo-comparison/repository-manifest.json)에 기록했다. 확장자나 이름은 역할을 추정하는 단서이며 파일 내용·실행 결과의 보증이 아니다.

**기종 JSON에서 확인한 정보**

보관된 JSON의 `name`과 `identifier`는 모두 `iBridge2,5`, `platform`은 `t8012`다. 펌웨어 기록은 17개이며, 내장된 업로드·릴리스 날짜 범위는 2020년 1월부터 2021년 12월이다. 기록에는 버전·빌드·파일 크기·해시·URL·서명 상태 필드가 있다. `signed` 값은 참 1개, 거짓 16개이지만 **과거 파일의 값이므로 현재 Apple의 서명 상태로 해석할 수 없다.**

URL은 HTTPS의 `updates.cdn-apple.com` 4개와 HTTP의 `updates-http.cdn-apple.com` 13개로 분류됐다. 실제 요청을 보내거나 펌웨어를 내려받지 않았다. 또한 이 주소는 이 저장소에 보관된 펌웨어 자료의 주소이며 Checkm8.info 6.0의 실제 통신 대상이라는 근거는 아니다. [기종 메타데이터 집계](/Users/deniallee/Desktop/apple-t2-research/t2-repo-comparison/t8012-device-metadata.json)

**별도의 BuildManifest와 이미지 자료**

포함된 BuildManifest는 약 1.84MB의 XML plist이며, 지원 제품 식별자 16개와 빌드 식별 항목 32개를 담고 있다. 따라서 최상위 기종 JSON 한 파일보다 넓은 제품 자료가 포함돼 있다. 다만 펌웨어 패키지의 `SupportedProductTypes`는 프로젝트 실행 코드의 시험·지원 목록과 동일하지 않다. 매니페스트의 세부 파일 경로·개인화·서명·패치 정보를 사용해 실행 구성을 재구성하지 않았다. [상위 메타데이터](/Users/deniallee/Desktop/apple-t2-research/t2-repo-comparison/t8012-resource-metadata.json)

약 84.3MB의 `.dmg` 파일도 있다. macOS `file`은 이를 단순 `data`로 분류했고, 이번 검사에서 일반적인 UDIF 꼬리 표식은 확인되지 않았다. 따라서 확장자만으로 일반 DMG라고 확정하지 않았다. 손상 여부나 암호화·포장 방식도 판정하지 않았으며, 마운트하거나 내부 내용을 추출하지 않았다. [파일 형식·해시 확인](/Users/deniallee/Desktop/apple-t2-research/t2-repo-comparison/t8012-resource-format-check.json)

확장자에 관계없이 조사한 Mach-O 19개 중 16개는 x86_64, 2개는 ARM64, 1개는 두 아키텍처를 포함한다. 호스트에서 사용할 코드와 다른 실행 환경의 코드가 함께 있을 수 있다는 단서지만, 각 파일의 역할·호환성을 아키텍처만으로 확정하지 않았다. [아키텍처 집계](/Users/deniallee/Desktop/apple-t2-research/t2-repo-comparison/binary-architecture-summary.json)

**일반 메타데이터·파일 처리 소스**

`manifest.py`, `ipswapi.py`, `utils.py`에서 메타데이터와 파일 처리에 해당하는 메서드를 선별해 구문 트리로 확인했다. 기기 보안 변경·키 처리·우회 코드는 분석하지 않았다.

| 모듈 | 정적으로 확인한 기능 | 한계 |
|---|---|---|
| `manifest.py` | 기종·버전 입력을 받는 클래스. 메타데이터 파일 읽기, 원격 ZIP 자료 처리, 매니페스트 읽기와 문자열 치환·검색 호출 | 매니페스트 전체의 구조적 검증이나 모든 버전 호환성을 입증하지 않음 |
| `ipswapi.py` | 기종·버전 등의 입력, 펌웨어 정보 조회와 JSON 처리, 아카이브 자료를 다루는 보조 메서드. `api.ipsw.me`의 HTTPS 주소 상수 | 실제 접속이나 다운로드 없음. 전체 기기 제어 프로그램의 데이터 흐름과 연결하지 않음 |
| `utils.py` | JSON 응답 읽기·로컬 기록, 파일명 처리, 진행 표시, 파일 정리 | 호출하는 쪽의 입력·작업 폴더·오류 처리 정책까지 확인한 결과는 아님 |

[선별 메서드와 일반 API 참조](/Users/deniallee/Desktop/apple-t2-research/t2-repo-comparison/t8012-metadata-helper-analysis.json) · [소스 사본 해시](/Users/deniallee/Desktop/apple-t2-research/t2-repo-comparison/t8012-safe-source-snapshot.json)

루트의 `iospythontools/`와 `resources/iospythontools/`에 있는 `__init__.py`, `manifest.py`, `ipswapi.py`, `utils.py`는 각각 파일 전체 해시가 일치했다. 두 벌의 파일이 있다는 사실만으로 서로 다른 구현이라고 볼 수 없다. 루트 보조 코드에도 `resources.iospythontools` import가 있으므로 파일을 한쪽에서 수정했다고 실행 시 그 사본을 사용한다고 단정할 수 없다. 이번에는 어느 쪽도 수정하지 않았다. [중복 파일 대조](/Users/deniallee/Desktop/apple-t2-research/t2-repo-comparison/t8012-duplicate-helper-files.json)

**실행 전 알아야 할 구체적인 파일 처리 동작**

`utils.py`의 `clean()`은 현재 작업 디렉터리의 이름을 나열하고, 이름이 `json`으로 끝나는 항목에 `os.remove`를 호출하는 구조다. 정리 대상 이름을 이 프로그램이 만든 파일 목록으로 한정하는 근거는 이 함수에서 확인되지 않았다. 따라서 호출될 경우 작업 폴더의 다른 JSON 파일도 대상이 될 수 있다. 이 함수나 호출 지점은 실행하지 않았다.

같은 파일의 JSON 다운로드 보조 함수에는 쓰기 모드 `w`의 파일 열기와 `urlopen`이 있고, 함수 안에 명시적인 `timeout` 키워드 인수나 예외 처리 구문은 없었다. 이는 해당 함수의 관찰이며 전체 프로그램에 오류 처리가 전혀 없다는 판정은 아니다. [파일 처리 관찰](/Users/deniallee/Desktop/apple-t2-research/t2-repo-comparison/t8012-file-handling-observations.json)

**Checkm8 6.0과 비교한 의미**

Checkm8 설치본에서 확인된 libirecovery·libimobiledevice·NMSSH/SFTP·파일 입출력은 기기 통신과 자료 전송이라는 범주에서 이 저장소의 설명과 관련된다. 하지만 t8012-DTS는 Python 제어 코드와 다수의 외부 리소스를 묶은 형태이고, 설치본은 호스트 앱·프레임워크·보조 바이너리로 구성돼 있다. 자료 전송 기능의 공통점만으로 동일한 마운트 방식, 펌웨어 처리 또는 코드 재사용을 입증하지 못한다.

이 저장소에 펌웨어 목록·매니페스트·가공 파일이 많다는 사실은 확인했다. 각 파일을 어떤 순서로 결합하거나 대상 기기에 적용하는지, 우회 기능과 상용 제품을 어떻게 대응시키는지는 분석하지 않았다. 원래 요청한 다른 저장소와의 기능 비교는 [전체 비교 보고서](/Users/deniallee/Desktop/apple-t2-research/CHECKM8_REAL_T2_COMPARISON.md)에 있다.
