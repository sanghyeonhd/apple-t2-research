# Git에 포함하지 않은 대용량 파일 (2026-12-29)

아래 폴더는 45MB 이하 파일만 Git에 포함했다. 큰 원본은 로컬 작업공간에 남아 있으며 Git에는 들어 있지 않다.

- `t2-analysis-84/` — 파일당 45MB 이하 파일만 포함
- `t2-boot-control/` — 파일당 45MB 이하 파일만 포함
- `vm/` — 파일당 45MB 이하 파일만 포함

| path | bytes |
|---|---:|
| `t2-analysis-84/fw/iBridge_10.0_23P350_Restore.ipsw` | 572,137,472 |
| `t2-analysis-84/fw/iBridge_11.0.1_24P6010_Restore.ipsw` | 742,591,465 |
| `t2-analysis-84/fw/iBridge_11.0_24P6005_Restore.ipsw` | 742,648,126 |
| `t2-boot-control/bs_work/BaseSystem_rw.dmg` | 1,342,211,584 |
| `t2-boot-control/ghidra/T2Boot.rep/idata/00/~00000000.db/db.18.gbf` | 470,122,496 |
| `vm/BaseSystem.raw` | 1,342,211,584 |
| `vm/OpenCore.img` | 209,715,200 |
| `vm/share.img` | 67,108,864 |
| `vm/share2.img` | 67,108,864 |
| `vm/share3.img` | 67,108,864 |

이들은 `.gitignore` 대상이 아니라 단순히 이번 커밋에서 제외했다. GitHub에 올리려면 Git LFS나 외부 저장소가 필요하다.
