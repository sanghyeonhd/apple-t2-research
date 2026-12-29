# Checkm8 T2 6.0 설치본 안전 점검 (호스트 영향 중심)

2026년 12월 18일 23:xx KST · 모든 시각 KST · [설치 이력](PRIOR_RECORDS.md) · [호스트 환경](HOST_ENVIRONMENT.md)

**범위 한정.** 이 문서는 "이미 설치된 미서명 설치본이 이 Mac에 무엇을 설치·변경했고 위험한가"만 정적으로 점검한 결과다. 설치 도구·앱·우회 바이너리를 **실행하지 않았고**, 활성화 잠금 우회의 동작 원리나 수행 방법은 분석·기록하지 않았다. 디스어셈블리나 런타임 분석도 하지 않았다.

## 결론 요약

- 호스트 악성 행위의 근거는 이번 정적 점검에서 **발견되지 않았다**: 자동 실행(지속성) 등록 없음, 외부 서버로의 비컨/유출 흔적 없음, 설치 스크립트 없음, 추가 파일 드롭 없음.
- 그러나 이 설치본은 **미서명·미공증**이며 Gatekeeper가 거부하는 신뢰되지 않은 출처(이전 기록상 mega.nz)의 배포물이다. 격리 속성이 제거되어 경고를 우회해 실행 가능한 상태다.
- "정적 점검에서 악성 흔적 없음"은 **안전 보증이 아니다.** 실행하지 않았고 심층 역분석을 하지 않았으므로, 런타임 동작과 내부 대형 페이로드(아래)는 검증 범위 밖이다.

## 설치된 것

| 항목 | 값 |
|---|---|
| 번들 | `/Applications/Checkm8.info [iCloud Bypass MacOS T2].app` |
| 패키지 식별자 / 버전 | `com.checkm8.checkm8t2Software` · 6.0 |
| 설치 시각 | 2026-12-18 23:10:37 KST (오늘) |
| 아키텍처 / 최소 OS | x86_64 전용 · macOS 10.11+ |
| 설치 파일 수 | 67개 (모두 앱 번들 내부) |

구성요소: 오픈소스 계열 도구 묶음 — `libimobiledevice`(`idevicediagnostics`, `iproxy`, `libplist`, `libusbmuxd`), `libirecovery`, OpenSSL 1.1(`libssl`/`libcrypto`), `NMSSH`(SSH 클라이언트 프레임워크). 여기에 벤더 자체 프레임워크 `com.removesoftware.MobileDeviceFramework`(내부 프로젝트명 `MacBypass-1`)와 부팅 이미지 `boot.raw`/`bootNew.raw`가 포함된다. 동작상 USB로 연결된 기기와 통신하는 로컬 기기 도구이며, 호스트 상주형 악성코드 구조는 아니다.

## 서명·공증

| 점검 | 결과 |
|---|---|
| 코드 서명 | **ad-hoc 서명** (`flags=0x2(adhoc)`, `TeamIdentifier=not set`, 내부 요구사항 0개) — Apple Developer ID 서명 아님 |
| 공증(Notarization) | 없음 |
| Gatekeeper 평가 | `spctl` → **rejected** |
| 엔타이틀먼트 | `com.apple.security.get-task-allow = true` (디버거 접속 허용. 미공증/개발 빌드에서 흔함. 그 자체가 악성은 아니나 정식 배포물의 특성은 아님) |
| 격리 속성 | 앱에 `com.apple.quarantine` 없음 → Gatekeeper 경고를 지우고 실행을 허용한 상태 |

## 호스트 변경 / 지속성

| 점검 | 결과 |
|---|---|
| 설치 스크립트(pre/postinstall) | **없음** (Scripts 디렉터리 비어 있음). `auth=root`는 `/Applications` 쓰기용일 뿐 |
| LaunchDaemons / LaunchAgents | 이 벤더 관련 항목 없음, 오늘 추가·수정된 항목 없음 |
| 로그인 항목 / 기타 `/Applications` 드롭 | 이 앱 외 오늘 추가된 것 없음 |
| 커널 확장 / 시스템 확장 | 이 벤더의 kext·시스템 확장 없음 |

→ 호스트 영향은 사실상 `/Applications`의 앱 번들 하나로 국한된다. 앱을 지우면 영수증과 (과거 기록상) 비어 있는 캐시 폴더 외에는 남는 것이 거의 없다.

## 네트워크 / 데이터 유출

| 점검 대상 | 결과 |
|---|---|
| 메인 실행 바이너리 문자열 | 외부 URL/도메인 **없음**. `https://curl.haxx.se/...`, `ftp@example.com` 등 libcurl/OpenSSL 기본 문자열만 존재 |
| `MobileDeviceFramework` 문자열 | 외부 URL/도메인 **없음**. `ActivationInfo`/`ActivationState`/`ActivationResponseHeaders` 등 기기 활성화 관련 문자열과, 내부에 포함된 대형 base64 블록(약 12MB)만 확인 |

→ 라이선스 서버 비컨, C2, 일련번호 외부 전송 엔드포인트의 흔적은 **발견되지 않았다.** 통신은 로컬에 연결된 기기를 향한다. 단, 내부 base64 페이로드와 기기 측 SSH/부팅 페이로드는 디코드·검증하지 않았다(의도적으로 범위 밖으로 둠).

## 한계

- 실행·디버깅·디스어셈블리를 하지 않았다. 문자열·구조·서명·지속성 위주의 정적 점검이다.
- 12MB 내부 블록, `boot.raw`/`bootNew.raw`, 기기 측 동작은 분석하지 않았다. 이는 우회 메커니즘 자체에 해당하므로 조사 대상에서 제외했다.
- 따라서 이 문서는 "호스트에 설치되며 생긴 변경과 상주성·통신"에 대한 판단이며, 이 프로그램 전반의 안전성·무해성을 보증하지 않는다.

## 참고: 제거를 원할 경우(실행하지 않음)

```bash
sudo rm -rf "/Applications/Checkm8.info [iCloud Bypass MacOS T2].app"
sudo pkgutil --forget com.checkm8.checkm8t2Software
```

삭제는 사용자 판단이다. 필요하면 영수증 삭제·캐시 정리까지 함께 안내하겠다.
