# REA 저장소 분석

2026년 12월 18일 KST · ASTRA 첫 단계 · [ARTEX 분석](ARTEX_ANALYSIS.md) · [비교와 검증 방법](evidence/README.md)

**REA는 이미 확보한 파일을 분석할 때 제한적으로 활용할 수 있다.** 로컬 사본은 Mach-O의 빌드 정보와 일부 Apple 충돌 보고서를 읽는 기능을 포함한다. A2141에 연결해 T2를 식별하거나, 설치된 bridgeOS 버전을 조회하거나, Apple DFU 복구를 수행하는 기능은 확인되지 않았다.

## A2141과 관련해 확인한 코드

| 발견한 표기 | 코드와 문서에서 확인한 의미 | 판정 |
|---|---|---|
| `BRIDGEOS` | [Mach-O 처리 코드 9–15·425–444행](.astra-snapshots/rea/src/native/MachoBinaryProjection.ts)은 빌드 플랫폼 값 5를 이 이름으로 바꾼다. 함께 표시하는 값은 최소 OS와 SDK 버전이다. [테스트 57행](.astra-snapshots/rea/tests/boundary/providers/native/nativeLoadText.golden.test.ts)에도 같은 대응 관계가 있다. | 바이너리의 빌드 대상만 알 수 있다. 실기기의 펌웨어 버전이나 호환 버전 목록은 미확인이다. |
| `DFU`, `DfuSe` | [형식 설명 1–8·21–29행](.astra-snapshots/rea/docs/uf2-dfuse.md)은 ST의 DfuSe 컨테이너를 다룬다. [디코더 12–35행](.astra-snapshots/rea/src/domain/firmware/dfuse.ts)와 [리더 14–53행](.astra-snapshots/rea/src/artifacts/DfuSeArtifactReader.ts)는 파일의 영역과 체크섬을 읽는다. | 정적 파일 해석 기능이다. Apple DFU 장치 연결 근거로 쓸 수 없다. |
| `USB` | [ADB 문서 1–10행](.astra-snapshots/rea/docs/guides/android/adb-device-analysis.md)는 Android 기기를 다룬다. [패킷 분석 문서 1–13행](.astra-snapshots/rea/docs/guides/data/packet-captures.md)는 Linux에서 기존 캡처를 읽는 기능으로 범위를 한정한다. [데스크톱 코드 366–374행](.astra-snapshots/rea/src/domain/desktop/desktopEntry.ts)에도 Flatpak 옵션이 등장한다. | 해당 기능으로 Mac 호스트의 T2 USB 인식을 판단할 수 없다. |
| `T2` | [N64 계산 변수 297–328행](.astra-snapshots/rea/src/domain/n64Rom.ts)와 [관련 테스트](.astra-snapshots/rea/src/domain/n64Rom.test.ts), [모의 데이터 2290행](.astra-snapshots/rea/src/domain/analysisView/EnvironmentStateWriteSimulation.test.ts), [테스트 파일명 21–22행](.astra-snapshots/rea/tests/fixtures/yara/includeLexerCases.ts)에서만 독립 단어로 검출됐다. | 네 파일 모두 Apple T2 칩과 무관하다. |
| Apple `.ips` | [충돌 보고서 문서 1–8·24–29행](.astra-snapshots/rea/docs/apple-ips.md)은 로컬 파일에서 `bug_type`이 문자열 `309`인 보고서의 본문을 파싱한다. | 사용자가 적법하게 확보한 해당 형식의 충돌 보고서가 있을 때 검토할 수 있다. 펌웨어 패키지 `.ipsw`와 구분해야 한다. |

[검색 결과](evidence/REA_MATCHES.tsv)에서 독립 단어 `DFU`와 `USB`는 각각 22개 파일, `bridgeOS`는 2개 파일에서 확인됐다. `CheckM8`, `A2141`, `Apple T2`, `iBridge`, 독립 단어 `IPSW`, `Apple Configurator`는 일치하는 텍스트가 없었다. [검색식과 파일 수](evidence/REA_INVENTORY.json)를 함께 기록했다. 이 결과는 별도 CheckM8 제품의 지원 여부를 확정하지 않는다.

## 출처와 버전

| 항목 | 확인 결과 |
|---|---|
| 로컬 폴더와 사본 | `~/Desktop/rea` → [별도 사본](.astra-snapshots/rea/) |
| Git origin | [GitHub morluto/rea](https://github.com/morluto/rea) · `https://github.com/morluto/rea.git` · [패키지 정보 1–14행](.astra-snapshots/rea/package.json)과 일치 |
| 분석 기준 | `main` · [220374038be5c7fedb465d81ba21b2c8a2886651](https://github.com/morluto/rea/commit/220374038be5c7fedb465d81ba21b2c8a2886651) · `rea-agents` 7.0.0 |
| 마지막 로컬 커밋 | 2026-11-30 20:59:49 +08:00 · 한국 시각 11월 30일 21:59:49 · `fix(ghidra): explain Windows P0 database edit limits (#15225)` |
| 원격 확인 | 사본에 저장된 `origin/main`은 로컬 HEAD와 같다. 조회 시 GitHub `main`은 [6af8ce84f07cd40e32e45961cfb24da5ff3ed1cb](https://github.com/morluto/rea/commit/6af8ce84f07cd40e32e45961cfb24da5ff3ed1cb)였다. 한국 시각 12월 18일 22:42:22의 커밋이다. 업데이트하지 않았으며 이 버전의 코드는 분석 범위 밖이다. |
| 관련 이슈 | [GitHub 이슈 #7955](https://github.com/morluto/rea/issues/7955)는 임베디드 펌웨어 로드맵이다. STM32 등의 DfuSe 파일 및 Nordic DFU 패키지 논의가 있으며 A2141 지원을 입증하지 않는다. [검색 범위](evidence/README.md)를 별도 기록했다. |

## 구조와 의존성

[전체 경로 및 Git 객체](evidence/REA_TREE.tsv)는 **일반 파일 9,969개와 서브모듈 참조 5개**로 구성된다. 주요 확장자는 TypeScript `.ts` 7,929개, JavaScript `.mjs` 594개, `.mts` 149개, Python 102개, Java 57개다. 테스트와 예시를 포함한 수치다.

| 구성 | 담당 기능 |
|---|---|
| `src/` 5,201개 | [CLI 1–23행](.astra-snapshots/rea/src/cli.ts)와 [MCP 10–30·146·181행](.astra-snapshots/rea/src/main.ts)이 공통 분석 기능에 접근한다. `application/`은 작업 흐름을, `domain/`은 데이터 해석을 맡는다. `ports/`와 `providers/`는 외부 엔진의 인터페이스와 구현을 분리한다. [README 189–206행](.astra-snapshots/rea/README.md) · [구조 원칙](.astra-snapshots/rea/AGENTS.md) |
| `src/artifacts/`, `src/native/`, `src/firmware/`, `src/uefi/` | 형식 식별과 바이너리, 펌웨어, UEFI 자료 처리 코드다. [지원 대상 표 30–33·55행](.astra-snapshots/rea/docs/reference/supported-targets.md)는 내장 기능과 외부 엔진을 구분한다. |
| `scripts/` 969개, `tests/` 3,261개 | [실행 래퍼 13–32·52–73행](.astra-snapshots/rea/scripts/rea.mjs)가 Node.js 버전과 빌드 결과를 확인하고 CLI 또는 MCP로 분기한다. 빌드와 검증 도구, 테스트 자료도 있다. |
| `bridge/`, `native/`, `third_party/`, `patches/` | 외부 분석기 연동, 플랫폼별 코드, 외부 프로젝트 참조 및 패치다. 이곳의 `bridge/`는 분석 도구 연결 코드다. [외부 도구 안내](.astra-snapshots/rea/third_party/README.md) · [경로 목록](evidence/REA_TREE.tsv) |
| `docs/`, `website/`, `assets/`, `examples/`, `licenses/` | 설치와 지원 대상 설명, 웹사이트, 예시와 라이선스다. [문서 색인](.astra-snapshots/rea/docs/README.md) · [설치 문서](.astra-snapshots/rea/docs/getting-started/installation.md) |
| `.agents/`, `.claude-plugin/`, `.codex-plugin/`, `.cursor-plugin/`, `.github/`, `.husky/`, 루트 파일 | 에이전트 연동 자료, 플러그인 설정, CI와 Git 훅, 패키지 및 테스트 구성이다. [상위 폴더별 파일 수](evidence/REA_INVENTORY.json) |

**서브모듈의 한계**  [.gitmodules 1–15행](.astra-snapshots/rea/.gitmodules)에 선언된 Binwalk, Unblob, Ghidra NativeAOT, jadx-headless-mcp, Wakaru는 모두 빈 디렉터리였다. [고정된 커밋 ID](evidence/REA_INVENTORY.json)만 확인했다. 하위 소스를 가져오거나 실행하지 않았다.

## 실행 전 검토 사항

- **환경과 패키지**  [package.json 42–49·382–478행](.astra-snapshots/rea/package.json)에 `rea`와 `rea-agents`의 공통 진입점, Node.js 허용 범위 `^22.23.4 || ^24.22.1 || >=26.12.1`, npm 11.21.3이 선언되어 있다. [.nvmrc](.astra-snapshots/rea/.nvmrc)는 24.22.1을 지정한다. 일반 의존성 44개, 개발용 29개, 선택 사항 1개와 보조 패키지는 [의존성 목록](evidence/REA_DEPENDENCIES.tsv)에 정리했다.
- **플랫폼 제약**  [펌웨어 설명 3–19행](.astra-snapshots/rea/docs/guides/firmware/firmware-analysis.md)과 [구현 145–147행](.astra-snapshots/rea/src/firmware/FirmwareProvider.ts)에 따르면 이 버전의 Binwalk·Unblob 연동은 Linux 전용이다. 이 제약을 내장 파일 판독 기능 전체에 적용할 수는 없다.
- **권한과 부작용**  [설치 안내 3–4·854–858행](.astra-snapshots/rea/docs/getting-started/installation.md)은 승인 후 구성 변경이나 선택적 외부 프로그램 설치가 가능하다고 설명한다. [설치된 외부 도구를 호출할 수 있는 분석 경로](.astra-snapshots/rea/README.md)도 있다. 이번 조사에서는 설치, 등록, 실행 및 관리자 권한 사용이 없었다.
- **통신과 오류 처리**  [래퍼 13–15·52–73행](.astra-snapshots/rea/scripts/rea.mjs)은 표준 입출력과 HTTP 방식의 MCP를 구분한다. [로거 1–15행](.astra-snapshots/rea/src/logger.ts)는 Pino를 이용해 JSON 로그를 표준 오류로 내보낸다. [오류 변환 모듈](.astra-snapshots/rea/src/domain/analysisErrorProjection.ts)은 권한, 입력, 지원 기능, 시간 초과 등을 구분한다. 실제 로그의 민감정보 처리 수준은 검증하지 않았다.
- **라이선스**  [루트 LICENSE](.astra-snapshots/rea/LICENSE)는 MIT다. [제3자 고지 1–12행](.astra-snapshots/rea/THIRD_PARTY_NOTICES.md)에 따라 개별 엔진과 외부 자료에는 각자의 사용 조건이 적용된다.
