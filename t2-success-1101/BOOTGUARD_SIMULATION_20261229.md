# bootguard 시뮬레이션 (2026-12-29, host 15인치에서 가짜 nvram 으로)

방법: /tmp/sim 에 fake `nvram`(python·canonical %-escape 재현) + fake bless 를 두고, bootguard.sh 의 NVRAM 경로만 치환해 실행.
성공 덤프 값(success_dump_1750.txt)을 상태로 세팅.

| 시나리오 | 결과 |
|---|---|
| 성공 상태 | `--check` → **OK: boot entries match the 15.7.4 success state** |
| efi-boot-device/efi-boot-device-data/Boot0080 을 Tahoe 후보값으로 | `--check` → **MISMATCH** |
| 위 상태에서 복구 실행 | nvram 기록 → `--check` → **OK** |

## 시뮬레이션 중 발견해 고친 것
- **efi-boot-device-data 체크가 prefix(%02%01%0c%00)만 봤음** → Tahoe 변종(828자)도 이 prefix 를 갖음 → "OK" 로 오판(복구 안 됨). → **전체값 exact 비교**로 교체.
  (efi-boot-device·Boot0080 도 전체값 비교로 통일. `bootguard/boot0080.txt` (canonical 덤프값) 추가.)
- Boot0080 판별은 dump canonical(%10[%12%0e) 기준 → `.esc`(all-%xx)로 쓴 뒤의 mавacos nvram -p canonical 과 일치함(가정). exact 비교로 대체.

## 시뮬레이션으로 확인 안 되는 / 한계
1. **macOS `nvram -p` 는 Boot0080 를 1개만 보여줌** — ioreg 에 있는 GUID 사본 3개(8BE4DF61·A5CE328C·7C436110) 중 어느 게 보이는지 검증 안 됨.
   → 사본 하나만 깨진 경우(우리가 실제로 겪은 A5CE…)는 bootguard 가 **못 잡을 수 있음**.
2. macOS 의 `nvram` 이 `GUID:Boot0080` 접두 이름 쓰기를 받는지 — 미검증(스크립트는 시도하고 FAILED 로그).
3. macOS 가 부팅 못 하면(복구모드) bootguard 는 못 돈다 → Layer 3 (OpenCore NVRAM write) 필요.
4. `bless --setBoot --volume /` 는 fake 로만 호출 — 실기 검증 필요.
5. Layer 1(업데이트 차단 defaults) 과 Layer 3/RefindPlus 는 시뮬레이션対象 아님 (문서만).
