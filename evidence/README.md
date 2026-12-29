# A2141 조사 첫 단계 · 저장소 비교와 근거

2026년 12월 18일 KST · [ARTEX](../ARTEX_ANALYSIS.md) · [REA](../REA_ANALYSIS.md) · [설치 파일 및 과거 기록](../PRIOR_RECORDS.md)

**두 로컬 저장소에서 A2141을 USB로 인식하거나 Apple DFU 복구를 수행한다는 근거를 찾지 못했다.** ARTEX는 복구 환경에서 제외하고 REA는 추후 이미 확보한 진단 파일에 한해 적용 가능성을 검토할 수 있다. 실제 연결 여부와 bridgeOS 버전은 미확인이다.

| 비교 항목 | [ARTEX](../ARTEX_ANALYSIS.md) | [REA](../REA_ANALYSIS.md) |
|---|---|---|
| 분석 대상 | 웹·네트워크 보안 테스트 작업과 HTTP 통신 | 바이너리·앱·파일·기록된 동작 |
| 주요 구조 | Go 서버, Next.js UI, PostgreSQL, 트래픽 색인 | TypeScript CLI와 MCP 서버, 공통 분석 코드, 외부 분석기 연동 |
| 추적 파일 / UTF-8 검색 파일 | 549 / 531 | 9,969 / 9,964 |
| 폴더 수 | 추적 파일이 있는 폴더 85개 | 추적 파일이 있는 폴더 641개 및 빈 서브모듈 5개 |
| Git 실행 비트가 있는 파일 | 6개 | 10개 |
| `T2` 표기 | 순서도의 작업 번호 | 계산 변수, 테스트용 문자열 등 |
| `bridgeOS`와 `DFU` | 직접 일치 없음 | Mach-O 플랫폼 이름, ST DfuSe 파일 형식 |
| 주요 주의점 | HTTP 본문과 모델 입출력 기록 가능 | 일부 기능은 Linux에 한정되며 외부 도구를 호출할 수 있음 |

## 조사 범위와 검증

1. 원본 디렉터리를 먼저 `.astra-snapshots/` 아래에 별도 복사했다. Git 조회는 사본에서만 수행했다. 원본을 대상으로 한 대조는 파일 읽기와 메타데이터 확인에 한정했다. Git 이력 받기, 서브모듈 초기화, 의존성 설치, 프로젝트 코드 실행은 하지 않았다.
2. 사본의 `HEAD` 트리 전체를 열거했다. 두 저장소의 추적 파일 **10,518개**는 원본과 사본의 바이트 및 권한 비트가 모두 일치했다. Git 객체 ID는 각 파일의 Git blob 내용을 해시해 대조했다. [ARTEX 줄바꿈 규칙](../.astra-snapshots/ARTEX/.gitattributes)과 [REA 줄바꿈 규칙](../.astra-snapshots/rea/.gitattributes)에 따라 `.bat` 1개와 `.cmd` 3개는 비교할 때만 메모리에서 CRLF를 LF로 바꿨다.
3. 사본과 원본의 `.git/HEAD`, `config`, `index`, `packed-refs`가 일치했고, 두 사본에서 Git이 보고한 변경은 0건이었다. ARTEX에는 Git이 무시하는 기존 Python 캐시 한 개가 있었다. [무시 규칙 8–10행](../.astra-snapshots/ARTEX/.gitignore)을 확인하고 분석 집계에서 제외했다. 이러한 대조는 기존 파일과 사본의 일치 여부를 확인한다. 소프트웨어의 안전성이나 개발자 신원을 보증하지 않는다.
4. 추적 경로 전체와 이미지 23개를 제외한 UTF-8 파일 **10,495개**에 대해 대소문자를 구분하지 않고 검색했다. 명칭이 겹치는 결과는 문서와 코드에서 용도를 확인했다. 전체 코드를 한 줄씩 감사하거나 동작을 실험한 결과가 아니다. 다른 커밋, 외부 의존성 내부, 비어 있는 서브모듈과 실기기는 범위 밖이다.
5. 공개 원격 저장소의 상태와 이슈를 별도로 조회했다. 로컬 자료나 장치 정보를 업로드하지 않았다. 대상 장비 모델과 EMC는 사용자 제공 정보이며 실기기에서 확인하지 않았다.

## 파일별 근거

| 자료 | ARTEX | REA |
|---|---|---|
| 커밋, 원격 주소, 파일 수, 실행 권한, 검색식 | [조사 기록](ARTEX_INVENTORY.json) | [조사 기록](REA_INVENTORY.json) |
| 모든 추적 경로, Git 모드, 객체 ID, 크기 | [전체 구조](ARTEX_TREE.tsv) | [전체 구조](REA_TREE.tsv) |
| 패키지 선언, 버전과 용도 | [의존성](ARTEX_DEPENDENCIES.tsv) | [의존성](REA_DEPENDENCIES.tsv) |
| 검색어별 파일과 최초 8개 일치 행 | [검색 위치](ARTEX_MATCHES.tsv) | [검색 위치](REA_MATCHES.tsv) |

TSV는 탭으로 구분한 UTF-8 텍스트다. `gitlink`는 다른 저장소의 커밋 참조다. 경로에서 일치한 항목은 `path` 행으로 표시했다. 의존성 표는 Go 모듈, npm 패키지, Python 요구사항 파일의 선언을 집계했다. 패키지 잠금 파일에만 있는 재귀적 의존성 전체와 실제 설치 상태는 포함하지 않았다.

## 공개 원격 자료

- [ARTEX Gitee 프로젝트](https://gitee.com/api/v5/repos/kiang70/ARTEX)는 `main`을 기본 브랜치로 표시했다. [해당 브랜치](https://gitee.com/api/v5/repos/kiang70/ARTEX/branches/main)의 커밋과 로컬 커밋을 대조했다. [Gitee 이슈](https://gitee.com/api/v5/repos/kiang70/ARTEX/issues?state=all&per_page=100) 전체 상태의 첫 페이지는 빈 목록이었다. README에 적힌 [GitHub 저장소](https://github.com/Autumn-27/ARTEX)는 접근할 수 없어 해당 이슈를 확인하지 못했다.
- [REA GitHub 이슈](https://github.com/morluto/rea/issues)의 제목과 본문에 대해 `Apple T2`, `bridgeOS`, `CheckM8`, `A2141`, `DFU`를 각각 따옴표로 묶어 검색했다. 처음 네 검색어는 결과가 없었고 마지막 검색어는 [#7955](https://github.com/morluto/rea/issues/7955) 한 건이었다. 댓글과 PR은 제외했다. 검색 결과만으로 제품 지원 범위를 단정할 수 없다.

다음 단계 후보는 호스트의 읽기 전용 환경 조사다. [Apple의 펌웨어 복구 문서](https://support.apple.com/ko-kr/108900)는 호스트 요건과 되살리기·복원의 차이를 확인할 때 사용할 수 있다. 이번 단계에서 USB 진단, 펌웨어 작업 및 초기화는 수행하지 않았다.
