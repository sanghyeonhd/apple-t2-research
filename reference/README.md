# reference — 이 작업에 실제로 쓰인 upstream 소스 발췌

third-party 저장소 전체(checkm8-oss 3.7G, checkm8-real 1.0G)는 용량/라이선스 때문에 넣지 않았고,
우리가 실제로 포트·비교한 최소 파일만 발췌해 두었습니다. 원본 경로는 각 소스 머리말과
`checkm9/checkm9/t2/README.md` 의 출처 표를 참고.

| 경로 | 원본 | 용도 |
|---|---|---|
| `t8012-DTS/` | mcampetta/t8012-DTS | `resources/ipwndfu8012` (checkm8 T2, usbexec, nop_image4), `odts.py`, `pwn.py`, `img4.py` — checkm9 T2 포트의 원본 |
| `0x7ff-gaster/` | 0x7ff/gaster (Apache-2.0; LICENSE 포함) | gaster main. `CHECKM8_REAL_T2_COMPARISON`, gaster-build 의 원본 |
| `svc64-ipwndfu/checkm8.py` | svc64/ipwndfu (LICENSE 포함) | 최초 T2 support 커밋(e482231): `disable_wxn`, `+0x2000000` 콜백 — `CHECKM9_T2_PAYLOAD_VARIANT=original` |
| `hack-different-ipwndfu/checkm8.py` | hack-different/ipwndfu (LICENSE 포함) | MCMrARM "T2: don't trash heap": `ttbr_patch_code`, `-0x2000000` 콜백 — checkm9 기본 payload |
| `HoolockLinux-docs/SETUP_pongoOS.md` | HoolockLinux/docs (LICENSE 포함) | T2 에서 `palera1n -lp -k Pongo.bin` 으로 PongoOS 부팅 (아직 실기 미시도) |

제외: `t8012-DTS` 의 대용량 데이터(018-*.dmg, kernel2.im4p, StagedFiles, resources/bin),
`checkm8-oss`/`checkm8-real` 의 나머지 저장소, Apple 앱 디컴파일(`full-decomp`).
