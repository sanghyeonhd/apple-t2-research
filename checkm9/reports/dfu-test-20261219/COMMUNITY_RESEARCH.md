# T8012 checkm8 커뮤니티 조사 (2026-12-19)

## 이슈/자료

- **0x7ff/gaster issue #53** — "Hangs after PATCH stage on 8012(T2)" (open)
  https://github.com/0x7ff/gaster/issues/53
  - first-bad-commit: 7ffffff927... / previous works: 7ffffff236...
  - root cause 로 PATCH 끝의 DNLOAD 두 개(DFU_FILE_SUFFIX_LEN + zero length) 지목.
  - "그 두 호출을 빼면 첫 gaster 명령은 실패, 두 번째부터는 ok" 라는 댓글.
  - 우리가 t2fix 로 그 두 호출을 건너뛰었더니 240초간 117회 PATCH 루프만 반복 (PWND 없음).
- **0x7ff/gaster issue #1** — A9 에서 PATCH 후 hang (A10/A11 은 정상이라고 언급, 수정됨).
- **0x7ff/gaster issue #5** — "8012 patch bootloop": config_overwrite_pad 0x580→0x540 로 해결(0x7ff 확인).
  (우리 gaster.c 는 이미 0x540.)
- **mcampetta/t8012-DTS issue #3** — "Help with T2 Macbook16,1"
  로그에 "Device already in PWNDFU mode, not re-running exploit.." — 즉 누군가는 T2 가 PWNDFU
  상태가 되는 것을 확인했다. 그 글에서는 iBSS 패칭 소스가 비공개 부분이라고 언급.
- **hack-different/ipwndfu-t8012 / h0m3us3r/ipwndfu** — T2 용 checkm8 fork.
  t8012-DTS 의 ipwndfu8012/checkm8.py 와 hack-different 의 checkm8.py 는 동일 (diff -w 로 확인).
- **T8012 Apple Wiki** — "A fork of checkm8 with support for the t2 exists at h0m3us3r ..."
  https://theapplewiki.com/wiki/T8012
- **t8012 blog — "t2 checkra1n guide"** (archive 존재): T2 에서는 checkra1n 경로로 PongoOS 부팅이
  가능하다고 안내.
- **Hackers-In-inTrusion/T2_PWN_PongoOS** — T2 용 PongoOS 로, `checkra1n -c -v -k
  PongoConsolidated.bin -p` 로 진입 후 `sep pwn` 하는 흐름을 안내.
- **checkra1n/PongoOS issue #93** — T8012 에서 PongoOS 가 실제로 돌고 iBoot-6723... 를
  "Booted by" 로 표기. i.e. T2 PongoOS 부팅 사례가 있음 (SEP는 iBoot patch 필요).

## 다른 확인 도구

- `checkm9 t2 status` (pyusb) — serial / CPID / pwned(시리얼에 PWND 포함?)
- `irecovery -q` (t8012-DTS/resources/bin) — **DYLD_LIBRARY_PATH** 로
  `libirecovery.3.dylib` 을 잡아줘야 실행됨. 출력에 `MODE: DFU` 와 `PWND:` 행이 있으면 pwned.
  현재 출력: CPID 0x8012 … SRTG iBoot-3401.0.0.1.16, MODE: DFU, PWND 행 없음.
- `irecovery2` (westbaer) — connect/출력 가능.
- `ioreg -p IOUSB -l -w 0` / `system_profiler SPUSBDataType -json` — USB serial 직접 확인.
- Achilles/gaster 로그 자체.

## 시사점

- T2 checkm8 자체는 커뮤니티에서 성공 사례(PWNDFU)가 있다.
- gaster 의 최신 main 은 T2 PATCH 후 hang (#53, open) — 우리가 그대로 재현.
- t8012-DTS / hack-different 의 ipwndfu8012 경로는 T2 용 fork 이고, 우리 Python 포트는
  cancel rc=-4 에서 멈춘다 (원인 미해결).
- checkra1n 쪽 구현(T2 용 PongoOS 경로)은 아직 시도 안 함 — checkra1n 바이너리 확보 필요.
