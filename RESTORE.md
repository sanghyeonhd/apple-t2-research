# 다른 컴퓨터에서 그대로 복원하기

작업 폴더 전체는 세 곳에 나뉘어 있습니다.

| 위치 | 내용 |
|---|---|
| 이 저장소 | 문서와 45MB 이하 파일 |
| [릴리스 `large-artifacts-20261229`](https://github.com/sanghyeonhd/apple-t2-research/releases/tag/large-artifacts-20261229) | 큰 폴더의 분할 압축, 저장소에 없는 나머지 파일, `/tmp` 작업 로그 |
| [`Deepseek/`](Deepseek/) | DeepSeek(dsh) 작업 세션 |

`ForestSatellite`는 별도 저장소라 여기에 없습니다.

받는 파일은 약 9.7GB, 풀린 파일은 약 15GB입니다. 여유 공간을 30GB 이상 확보하세요.

## 1. 저장소 받기

비공개 저장소라 [GitHub CLI](https://cli.github.com) 로그인이 필요합니다.

```bash
gh auth login
gh repo clone sanghyeonhd/apple-t2-research ~/Desktop/apple-t2-research
cd ~/Desktop/apple-t2-research
```

문서, 설정, DeepSeek 세션에는 `/Users/deniallee/Desktop/apple-t2-research` 경로가 기록돼 있습니다. macOS 사용자 이름이 `deniallee`이고 위 위치에 받으면 경로가 그대로 맞습니다. 사용자 이름이 다르면 파일은 모두 복원되지만 기록된 경로는 직접 바꿔야 합니다.

## 2. 릴리스 파일 받고 확인하기

```bash
gh release download large-artifacts-20261229 --repo sanghyeonhd/apple-t2-research --dir ~/Downloads/t2-release --skip-existing
(cd ~/Downloads/t2-release && shasum -a 256 -c ~/Desktop/apple-t2-research/RELEASE_SHA256SUMS)
```

13개가 모두 `OK`여야 합니다. `FAILED`가 나온 파일은 지우고 위 명령을 다시 실행하세요.

## 3. 압축 풀기

`~/Desktop/apple-t2-research`에서 실행합니다.

```bash
for first in ~/Downloads/t2-release/*.tar.gz.part-aa; do
  name="${first%.part-aa}"
  echo "$name"
  cat "$name".part-* | tar -xzf - || echo "실패: $name"
done
tar -xzf ~/Downloads/t2-release/missing-supplement.tar.gz
tar -xzf ~/Downloads/t2-release/tmp-logs-20261229.tar.gz
tar -xzf ~/Downloads/t2-release/path-fix-20261229.tar.gz
```

- `missing-supplement`에는 심볼릭 링크, 빈 폴더, `.DS_Store`가 있습니다. `local-versions/`는 저장소와 내용이 달랐던 `checkm9` 파일 4개의 원래 컴퓨터 버전입니다.
- `path-fix-20261229`는 **반드시 마지막에** 풉니다. 큰 압축 파일은 폴더 이름을 바꾸기 전(`Desktop/reverse`)에 만든 것이라, 새 경로로 고친 파일을 덮어씁니다.
- `tmp-logs-20261229/`는 원래 `/tmp`에 있던 작업 로그입니다.
- 원래 최상위에 있던 분석 문서, 설치 패키지, `fix_efi_type.py`는 저장소의 `docs/`, `packages/`, `scripts/`에 있습니다.
- `checkm9/.venv`는 원래 컴퓨터의 Python 3.13 경로를 가리킵니다. 실행되지 않으면 새로 만드세요.

## 4. DeepSeek 세션 복원

Node.js 24.22.3 이상의 24.x 또는 26.13.1 이상이 필요합니다.

```bash
npm install -g @deepseek-ai/dsh@0.3.0-rc.4
```

dsh를 실행하지 않은 상태에서 풉니다. 이미 `~/.dsh`가 있으면 먼저 옮겨 둡니다.

```bash
[ -e ~/.dsh ] && mv ~/.dsh ~/.dsh.backup
cd ~/Desktop/apple-t2-research/Deepseek
shasum -a 256 -c SHA256SUMS
cat dsh-sessions.tar.gz.part-* | tar -xzf - -C ~
```

로그인 파일을 풉니다. 이 파일은 이 계정으로 접속할 수 있는 정보라서 저장소가 아닌 비공개 릴리스에만 있습니다.

```bash
tar -xzf ~/Downloads/t2-release/dsh-login.tar.gz -C ~
```

작업 폴더에서 dsh를 엽니다. 로그인 화면이 나오면 로그인 정보가 만료됐거나 새 컴퓨터에서 인정되지 않은 것이니 DeepSeek 계정으로 다시 로그인하세요.

```bash
cd ~/Desktop/apple-t2-research
dsh web
```

저장소를 공개로 바꾸거나 다른 사람을 초대하기 전에는 릴리스에서 `dsh-login.tar.gz`를 먼저 삭제하고 로그인을 새로 하세요.

## 경로 변경 기록 (2026-12-29)

작업 폴더 이름이 `reverse`에서 `apple-t2-research`로 바뀌어, 텍스트 파일과 DeepSeek 세션에 적힌 경로를 모두 새 이름으로 고쳤습니다.

- 고친 파일의 SHA-256이나 크기를 기록한 목록(`SHA256SUMS_ALL.txt`, `validation-evidence.json` 등)도 새 값으로 갱신했습니다. 따라서 그 목록에 적힌 작성 시각은 갱신 전 시각입니다.
- 컴파일된 파일과 Ghidra 데이터베이스(`.pyc`, `.o`, `.gbf` 등)에 들어 있는 예전 경로는 그대로입니다. 직접 고치면 파일이 깨질 수 있습니다.
- 고치기 전 내용은 커밋 `a77502e`와 릴리스의 큰 압축 파일에 남아 있습니다.
