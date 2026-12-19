# checkm9 0.1.0 검증 기록

> 이 문서는 0.1.0 초기 진단·서명 모듈 검증 시점(T2 checkm8 작업 이전)의 기록입니다.
> T2 통합 후 테스트는 80개로 늘었고, 현재 진행 상태는 루트 `README.md` 와
> `reports/dfu-test-20261219/` 가 기준입니다.


## macOS 진단 앱

[진단 앱의 검증 결과](macos/README.md#검증-결과)에 해당하는 테스트 49개가 모두 통과했다. 기본 Python으로 별도 지정한 진단 테스트 27개도 통과했다. 패키지에 포함된 프로젝트 모듈은 devices, logs, runner, privacy, report, integrity, signatures와 패키지 초기화 코드다.

앱에서 현재 Mac의 내부 USB 장치 7개를 확인했다. 수집 당시 최근 한 시간의 관련 기록은 0건이었다. 예시 로그 5건에서 오류 코드 4013 한 건을 검색했다. 표본 파일의 SHA-256과 Ed25519 서명이 모두 일치했고, 내보낸 HTML·JSON·Markdown 세 파일에서 마스킹과 결과를 확인했다. 저장 폴더 권한은 0700, 파일은 0600이다. 배포용 ZIP을 새 폴더에 풀어 원본과 파일별로 대조하고 두 앱의 로컬 코드 서명을 확인했다.

## 기존 명령줄 진단과 서명 모듈 검증 당시 기록

macOS 15.7.4(빌드 24G517), x86-64, Python 3.13.7에서 확인했다. 기본 진단에는 외부 Python 패키지 설치가 필요하지 않았다.

`python3 -m unittest discover -s tests -v`의 26개 테스트가 통과했다. 검사 범위는 내부 T2와 외부 DFU 후보 구분, 음수로 표현된 USB 위치값 병합, 부분 수집, JSON·ndjson·텍스트 입력, 오류 코드 0과 실제 오류의 구분, 잘못된 완료 판정 방지, 마스킹, HTML 데이터 삽입, 비공개 파일 권한, 출력 한도와 시간 초과, 사용자 중단 시 프로세스 정리다.

선택 기능인 서명 검증은 Python 3.13.7, `cryptography` 48.0.1, `PyNaCl` 1.6.2를 설치한 가상환경에서 확인했다. `.venv/bin/python -B -m unittest discover -s tests -v`로 기존 진단 26개와 서명 검증 14개가 모두 통과했다. `pip check`도 통과했다. 선택 패키지가 없는 기본 환경에서는 진단 26개가 통과했고 서명 테스트 모듈만 건너뛰었다.

공개키 입력 검사를 보완하기 전에는 새 테스트의 하위 사례 7개에서 잘못된 설정을 거부하지 않았다. 수정 후에는 여러 키를 합친 PEM, 다른 내용이 섞인 PEM, 모든 바이트가 0인 공개키를 초기화 단계에서 거부했다. CRLF 줄바꿈을 쓴 단일 공개키로 정상 서명이 통과하는 것도 확인했다.

서명 테스트는 메모리에서 생성한 임시 키와 더미 데이터로 정상 서명, 데이터·서명 변경, 다른 서명자, 누락·형식 오류, 변경 가능한 입력, 잘못된 공개키, 다른 알고리즘, 내부 오류 전파를 확인했다. [RFC 8032 §7.1의 첫 번째 예제](https://www.rfc-editor.org/rfc/rfc8032.html#section-7.1)로 빈 메시지에 대한 서명도 확인했다. 테스트용 개인키를 파일에 저장하지 않았다.

실제 Mac에서 다음 결과를 확인했다.

| 실행 | 결과 |
|---|---|
| USB 수집기 두 개 | 정상 수집, 호스트 내부 장치 7개, DFU 후보 0개 |
| 최근 1시간, 제한 45초 | 수집 완료, 관련 로그 0개 |
| 최근 24시간, 제한 45초 | 시간 초과를 부분 결과로 표시, 관련 로그 46개 보존 |
| 최근 24시간, 제한 120초 | 수집 완료, 관련 로그 140개, 오류로 분류된 메시지 18개 |
| 합성 로그 파일 CLI 입력 | 예시 이벤트 5개 분석, 일련번호·이메일·토큰 마스킹 확인 |

오류 메시지 18개는 복구 실패 횟수 18회를 뜻하지 않는다. 과거 장치 서비스 접근 실패와 DFU 제품 ID 조회 실패 등의 메시지가 포함된다. 로그는 특정 A2141에 자동으로 귀속하지 않았다. OS가 출력한 시계 변경 관련 안내도 보고서의 수집원 상세에 남겼다.

HTML의 JavaScript 문법을 Node로 검사했고, 간단한 DOM 환경에서 최초 표시·오류 필터·검색을 확인했다. 실제 브라우저의 시각적 배치까지 자동화 검사한 것은 아니다. `zsh -n Checkm9.command`도 통과했다.

이번 실제 스냅샷에는 외부 DFU 장치가 없었다. 외부 DFU 후보 판정은 합성 데이터로 검증했으며, 실제 A2141을 DFU로 연결한 상태의 성공 감지를 확인했다고 주장하지 않는다. `.logarchive` 입력 경로는 구현했으나 실제 아카이브 파일을 사용한 검증은 하지 않았다.

관찰 결과는 다음 파일에 남겼다.

- [최근 24시간 전체 보고서](/Users/deniallee/Desktop/reverse/checkm9/reports/verified-live/report.html)
- [같은 결과의 JSON](/Users/deniallee/Desktop/reverse/checkm9/reports/verified-live/report.json)
- [시간 초과 시 부분 결과](/Users/deniallee/Desktop/reverse/checkm9/reports/first-live/report.json)
- [최근 1시간 결과](/Users/deniallee/Desktop/reverse/checkm9/reports/recent-live/report.json)
- [합성 자료 CLI 결과](/Users/deniallee/Desktop/reverse/checkm9/reports/synthetic-validation.json)
