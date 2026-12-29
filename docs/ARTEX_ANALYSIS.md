# ARTEX 저장소 분석

2026년 12월 18일 KST · ASTRA 첫 단계 · [REA 분석](REA_ANALYSIS.md) · [비교와 검증 방법](evidence/README.md)

**A2141 복구 작업에서는 ARTEX를 제외하는 편이 안전하다.** ARTEX는 웹과 네트워크에 대한 승인된 보안 테스트를 자동화한다. 조사한 버전에서 Apple T2 장치 연결이나 펌웨어 복구를 담당하는 구성 요소는 확인되지 않았다. 특히 대상 HTTP 통신의 본문을 가리지 않고 보관하는 기능이 있어 계정 인증이나 복구 자료가 오가는 환경에 부적합하다. [프로젝트 개요 5·277–307행](.astra-snapshots/ARTEX/README.md) · [기록 방식 1–4·431–437행](.astra-snapshots/ARTEX/traffic/traffic.go)

## 출처와 버전

| 항목 | 확인 결과 |
|---|---|
| 로컬 폴더와 사본 | `~/Desktop/ARTEX` → [별도 사본](.astra-snapshots/ARTEX/) |
| 실제 Git origin | [Gitee kiang70/ARTEX](https://gitee.com/kiang70/ARTEX) · `https://gitee.com/kiang70/ARTEX.git` |
| 브랜치와 커밋 | `main` · [0ec51e37993aa50047317b009a05593c61bbdf1e](https://gitee.com/kiang70/ARTEX/commit/0ec51e37993aa50047317b009a05593c61bbdf1e) |
| 마지막 커밋 | 2026-09-17 13:17:39 −04:00 · 한국 시각 9월 18일 02:17:39 · `docs(changelog): 定版 0.3.12` |
| 버전 표시 | [CHANGELOG 7행](.astra-snapshots/ARTEX/CHANGELOG.md)의 `0.3.12`와 [프런트엔드 패키지 2–4행](.astra-snapshots/ARTEX/web/package.json)의 `2.2.0`은 각각 별도 표기다. |
| 원격 대조 | 로컬 HEAD, 사본의 `origin/main`, [Gitee main](https://gitee.com/api/v5/repos/kiang70/ARTEX/branches/main)이 일치했다. [원격 커밋](https://gitee.com/api/v5/repos/kiang70/ARTEX/commits/0ec51e37993aa50047317b009a05593c61bbdf1e)의 트리 ID도 [로컬 기록](evidence/ARTEX_INVENTORY.json)과 같다. |

**GitHub 주소는 별도 확인이 필요하다.** [README 95·110·126행](.astra-snapshots/ARTEX/README.md)은 [Autumn-27/ARTEX](https://github.com/Autumn-27/ARTEX)를 가리킨다. [Go 모듈 1행](.astra-snapshots/ARTEX/go.mod)과 [업데이트 모듈 13–18행](.astra-snapshots/ARTEX/selfupdate/github.go)에도 이 이름이 남아 있다. 조회 당시 GitHub 저장소 API는 404, 이슈 검색은 422를 반환했다. 삭제 여부, 비공개 여부, Gitee 사본과 GitHub 원본의 동일성은 미확인이다. [Gitee 이슈 API](https://gitee.com/api/v5/repos/kiang70/ARTEX/issues?state=all&per_page=100)는 전체 상태 조회에서 빈 목록을 반환했다.

## 구조와 역할

[전체 경로 및 Git 객체](evidence/ARTEX_TREE.tsv) 기준으로 일반 파일은 **549개**다. Go 285개, TSX 145개, TypeScript 34개가 주를 이룬다. 파일 수에는 테스트를 포함한다.

| 구성 | 역할과 근거 |
|---|---|
| `cmd/`, `config/`, `server/` | [Go 진입점 49–75·98–125행](.astra-snapshots/ARTEX/cmd/artex/main.go)이 설정과 로그, 업데이트 상태를 읽고 작업 관리자와 HTTP 서버를 만든다. [관리자 344–404행](.astra-snapshots/ARTEX/server/manager.go)이 DB와 트래픽 기록기를 연결한다. |
| `web/` | Next.js와 React로 구성한 화면이다. [루트 레이아웃 1–22행](.astra-snapshots/ARTEX/web/src/app/layout.tsx)과 [구조도 285–291행](.astra-snapshots/ARTEX/README.md)에서 UI와 백엔드의 경계를 볼 수 있다. |
| `agent/`, `skills/`, `sidequestion/` | 모델 기반 작업 계획과 실행, 작업 지침, 대화 시점의 상태 보존을 담당한다. [모델 연결 1–8행](.astra-snapshots/ARTEX/agent/provider.go) · [상태 기록 1–6행](.astra-snapshots/ARTEX/sidequestion/capture.go) |
| `db/`, `traffic/`, `evidence/`, `report/` | [주 저장소 1–20·132행](.astra-snapshots/ARTEX/db/db.go)에서는 PostgreSQL을 사용한다. [트래픽 색인 1–4·143행](.astra-snapshots/ARTEX/traffic/traffic.go)은 SQLite를 사용한다. [증거 보관](.astra-snapshots/ARTEX/evidence/store.go)과 [보고서 생성](.astra-snapshots/ARTEX/report/report.go)은 별도 모듈이다. |
| `guard/`, `intercept/` | [감사 기록](.astra-snapshots/ARTEX/guard/guard.go)과 [도구 사용 심사 1–11행](.astra-snapshots/ARTEX/intercept/intercept.go)를 담당한다. 동작은 설정한 규칙에 따라 달라진다. |
| `llmpool/`, `llmrec/`, `mcphttp/`, `enrich/` | [모델 장애 전환](.astra-snapshots/ARTEX/llmpool/health.go), [요청과 응답 기록](.astra-snapshots/ARTEX/llmrec/llmrec.go), [외부 MCP 통신](.astra-snapshots/ARTEX/mcphttp/client.go), [네트워크 정보 보완](.astra-snapshots/ARTEX/enrich/enrich.go)을 맡는다. |
| `selfupdate/`, `.github/`, `docs/`, `screenshots/`, 루트 파일 | 배포와 업데이트, 문서, 화면 예시, 빌드 및 설치 관련 파일이다. [업데이트 소스](.astra-snapshots/ARTEX/selfupdate/github.go) · [설치 설명 88–165행](.astra-snapshots/ARTEX/README.md) |

## 실행 전 검토 사항

- **의존성**  [go.mod 1–18행](.astra-snapshots/ARTEX/go.mod)에 Go 1.26.3, 직접 모듈 12개가 선언되어 있다. 간접 모듈은 41개다. [웹 패키지 22–81행](.astra-snapshots/ARTEX/web/package.json)은 일반 의존성 41개와 개발용 15개를 선언한다. 하위 패키지 1개도 [선언 목록](evidence/ARTEX_DEPENDENCIES.tsv)에 구분했다. 설치 상태와 빌드 가능성은 검증하지 않았다.
- **권한과 변경 위험**  Git 실행 권한이 있는 셸 스크립트는 6개다. [설치 스크립트 14–41행](.astra-snapshots/ARTEX/install.sh)의 관리자 명령은 Linux 분기에 있으며 macOS에서는 Docker Desktop을 안내한다. 설치 시 설정 파일을 쓸 수 있다. [시작 코드 71–78행](.astra-snapshots/ARTEX/cmd/artex/main.go)은 준비된 업데이트를 처리할 수 있다. 분석에는 관리자 권한을 쓰지 않았다.
- **네트워크와 로그**  [서버 시작 코드 54–69·98–125행](.astra-snapshots/ARTEX/cmd/artex/main.go)에 HTTP 수신, 로그 수집, 서버 오류 처리가 있다. [트래픽 처리 301·343–392·436행](.astra-snapshots/ARTEX/traffic/traffic.go)은 기록 오류와 본문 저장을 처리한다. [모델 기록기 1–3행](.astra-snapshots/ARTEX/llmrec/llmrec.go)에도 전체 요청과 응답을 DB에 저장하는 기능이 있다. 과거에 이 기능으로 실제 자료가 수집됐는지는 미확인이다.
- **라이선스**  [README 463–465행](.astra-snapshots/ARTEX/README.md)은 허가된 테스트와 연구 용도로 한정한다. [web/LICENSE](.astra-snapshots/ARTEX/web/LICENSE)에 MIT 문구가 있으나 루트의 별도 라이선스 파일은 확인되지 않았다. 저장소 전체의 재배포 조건은 미확인이다.

## A2141과의 관련성

[검색 결과](evidence/ARTEX_MATCHES.tsv)에서 `T2`는 [README 428–441행](.astra-snapshots/ARTEX/README.md)의 순서도에서 두 번째 작업을 나타낸다. 검색한 UTF-8 파일 531개에서 `CheckM8`, `A2141`, `Apple T2`, `bridgeOS`, `DFU`, `USB`, `firmware`의 직접 언급은 찾지 못했다. 파일명과 검색식은 [조사 기록](evidence/ARTEX_INVENTORY.json)에 담았다.

[REA](REA_ANALYSIS.md)와 달리 이 사본에서는 복구 자료를 오프라인에서 해석하는 용도도 뚜렷하지 않다. 이 판정은 현재 사본의 역할에 한정하며, 별도 CheckM8 제품의 지원 여부는 미확인이다.
