# DeepSeek(dsh) 작업 세션 백업

2026-12-29에 `~/.dsh`를 통째로 압축한 것입니다. dsh 버전은 `0.3.0-rc.4`입니다.

- `dsh-sessions.tar.gz.part-aa`, `part-ab` — 45 MiB 단위 분할 압축
- `SHA256SUMS` — 분할 파일 체크섬

## 들어 있는 것

- `sessions/` — 세션 17개. T2 작업 세션은 `--Users-deniallee-Desktop-reverse--` 폴더에 7개 있습니다.
- `attachments/`, `cache/` — 세션에 첨부한 이미지와 파일
- `storages/`, `llm-deepseek/` — 세션 관련 저장 데이터
- `profiles/` — `web`, `headless` 프로필 설정

로그인 파일(`.credentials.yaml`)과 익명 사용자 ID(`.anonymous-user-id`)는 뺐습니다. 새 컴퓨터에서 다시 로그인해야 합니다.

## 다른 컴퓨터에서 복원

dsh를 끄고 이 폴더에서 실행합니다. 이미 `~/.dsh`가 있으면 먼저 다른 이름으로 옮겨 두세요. 같은 이름의 파일은 덮어씁니다.

```bash
shasum -a 256 -c SHA256SUMS
cat dsh-sessions.tar.gz.part-* | tar -xzf - -C ~
```

세션에는 작업 폴더 경로 `/Users/deniallee/Desktop/reverse`가 기록돼 있습니다. 이 폴더는 원래 컴퓨터에서 `apple-t2-research`로 이름이 바뀌었습니다. 경로가 다르면 세션 안의 파일 경로가 맞지 않을 수 있습니다.
