# DeepSeek(dsh) 작업 세션 백업

2026-12-29에 `~/.dsh`를 통째로 압축한 것입니다. dsh 버전은 `0.3.0-rc.4`입니다.

- `dsh-sessions.tar.gz.part-aa`, `part-ab` — 45 MiB 단위 분할 압축
- `SHA256SUMS` — 분할 파일 체크섬

## 들어 있는 것

- `sessions/` — 세션 17개. T2 작업 세션은 `--Users-deniallee-Desktop-apple-t2-research--` 폴더에 7개 있습니다.
- `attachments/`, `cache/` — 세션에 첨부한 이미지와 파일
- `storages/`, `llm-deepseek/` — 세션 관련 저장 데이터
- `profiles/` — `web`, `headless` 프로필 설정

로그인 파일(`.credentials.yaml`)과 익명 사용자 ID(`.anonymous-user-id`)는 이 폴더에 없고, 비공개 릴리스의 `dsh-login.tar.gz`에 따로 있습니다.

## 다른 컴퓨터에서 복원

설치부터 로그인까지의 순서는 [RESTORE.md의 4번](../RESTORE.md#4-deepseek-세션-복원)에 있습니다.

세션에 기록된 작업 폴더는 `/Users/deniallee/Desktop/apple-t2-research`입니다. 예전 이름인 `reverse`에서 바꾼 것입니다. 바꾸기 전 백업은 커밋 `a77502e`에 있습니다.
