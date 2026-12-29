# 문서 전수조사 보고서 — t2-success-1101

**조사 시각:** 2026-12-27 14:58 KST · **대상:** `/Users/deniallee/Desktop/apple-t2-research/t2-success-1101/` 전체
**목적:** "성공한 방식 그대로 다시 하면 성공하는가" + "어디서 실패해도 올바른 길로 돌아갈 수 있는가" 를
문서만 보고 판단할 수 있게 점검·수정.

---

## 1. 폴더 구성 (조사 시점)

| 파일 | 줄 | 역할 |
|---|---|---|
| `README.md` | — | 입구: 성공 요약 + TDM 관건(활성화→비프음) |
| `RUNBOOK.md` | 392 | 실행 매뉴얼 (0~13절) |
| `REPLAY_CHECKLIST.md` | 57 | 단계별 체크리스트 |
| `FULL_HISTORY.md` | 234 | 12/27 시간순 상세 |
| `SESSION_LOG_20261227.md` | 945 | 05:17~14:24 대화·작업 원문 |
| `RETROSPECTIVE_WHY_FAILED.md` | 214 | 실패 복기·전체 시도 카탈로그 (94행 표) |
| `AUDIT_REPORT.md` | (이 문서) | 전수조사 결과 |
| `sha256.txt` | 12행 | files/ 해시 |
| `files/` | 12개 (초기; 현재 14개 — §12) | 페이로드 |

---

## 2. 자동 대조 (프로그램 검사)

| 검사 | 방법 | 결과 |
|---|---|---|
| sha256 | `sha256.txt` 12개 ↔ 실제 파일 | **PASS (12/12)** (현재 14/14 — §12) |
| 파일 존재 | RUNBOOK 표의 파일명 ↔ `files/` | PASS (9/9) — blitz 2개·ret1_110.c 추가 등재 후 PASS |
| offset 정합 | hex ↔ dec (0x42e08↔273928, 0x43650↔276048, 0x43934↔276788, 0x77d4↔30676, 0x4e80↔20096) | **PASS (5/5)** |
| 크기 | 50728 / 1613 / 2085 / 736 / 8 / 4 / 50632 / 1471 / 359 | 본문 기재와 일치 |
| 주요 값 일관성 | container 47584581-…, uuidString 28EEC7BD-…, 스냅샷 이름 EFC6…, 5패치 offset | 문서 전반 동일 |
| 단계 순서 | RUNBOOK ↔ SESSION_LOG(05:17→14:21) ↔ FULL_HISTORY | 일치 |
| 참조 파일명 | 성공 폴더 내부 이름으로 통일됐는가 | 수정 후 PASS |

---

## 3. 이번 조사에서 찾아서 **고친 것**

| # | 문제 | 조치 |
|---|---|---|
| 1 | RUNBOOK 이 옛 파일명을 참조 (옛 이름 RECIPE_1101_FULL_HISTORY.md, 옛 이름 SESSION_20261227_0517_1421.md) | 성공 폴더 이름 `FULL_HISTORY.md` / `SESSION_LOG_20261227.md` 로 수정 |
| 2 | RUNBOOK §2 제목이 "workspace `t2-analysis-84/` 기준" | **`t2-success-1101/files/` 기준**(원본은 t2-analysis-84) 로 정정 |
| 3 | 파일표에 **blitz 2개·ret1_110.c** 가 빠져 있었음 (SHA 표) | 행 추가 (해시 포함) |
| 4 | 제목 신뢰 오류: `snapctl_arm64_ent` "entitlements 서명됨" | **미서명** → `ldid -Ssnapctl_ents.plist` 필요 로 정정 |
| 5 | **실패 시 복구/판단 절차가 없었음** | **RUNBOOK §13 "실패 시에도 올바른 길로 — 판단/복구 트리"** 신설 (표 12행 + 하지 말 것) |
| 6 | FULL_HISTORY 안의 옛 문서 이름/reference | `RUNBOOK.md` · `SESSION_LOG_20261227.md` 로 수정, 스냅샷 파일명 표기 정리 |
| 7 | CHECKLIST 에 실패 대응 링크 없음 | "실패하면 RUNBOOK §13" 안내 추가 예정 |
| 8 | 순서상 누락: STEP 4 시작 전 "다시 DFU→gaster→SSH" | (앞선 개정에서 추가됨) 확인 |

---

## 4. RUNBOOK §13 (신설) 요지 — 실패해도 올바른 길로

- 원칙: **DFU→gaster→ramdisk SSH 는 언제든 재진입 가능** (Pongo 부팅은 볼륨 상태 무관).
- 증상별 복구 표: DFU 안됨 / SSH 안됨 / SSH 1~2분 끊김(사양) / kickstart "Could not find service"(`launchctl bootstrap` 또는 reboot) /
  kickstart 후 Unactivated(STEP3 다시) / dd 후 xxd 그대로(dd 경로 `/cores/binpack/bin/dd`, seek) /
  xxd ASCII(`xxd -r -p` 누락) / snapshot EPERM(ldid) / 스냅샷 후 패치 미반영(rename) /
  부팅 실패(스냅샷 이름 원복: `snapctl rename old-EFC6-B2 <원래이름>`) / enable 후 Unactivated(STEP4 재실행) / 엉켰을 때 "Mac 지우기" 재출발
- **하지 말 것**: NVRAM·버전·다운그레이드·kernelcache 선제 조작, disabled 상태를 성공으로 착각, EPERM 을 "불가능"으로 단정.

---

## 5. 문서가 여전히 전제로 하는 것 (다른 기기에서 확인 필요)

- **bridgeOS 11.0.1 (24P6010)** 이어야 패치 주소(0x42e08 등)가 맞음.
- container UUID / 스냅샷 이름 / ucrt(serial·UDID) 는 그 기기에서 **다르다** → RUNBOOK §7 절차로 확인·교체.
- 위 3개를 제외한 절차(순서·명령·offset·바이트)는 기기 독립.
- "다른 기기에서 이 문서대로 성공" 은 아직 **실측 1회** 뿐(이 기기). 재현 시 이번 성공과 다른 점이 나오면 기록할 것.

---

## 6. 결론

- 문서·파일·해시·offset·단계 순서 **모순 없음** (조사 시점).
- 실패 시 되돌아올 절차(§13) 추가 → "실패해도 올바른 길로" 가능.
- 재현 체크리스트(REPLAY_CHECKLIST)로 단계별 통과 판정 가능.
- 남은 리스크: 타 기기의 가변 값(§7)과 bridgeOS 버전 일치.

---

## 7. 2차 전수조사 (누락 점검) — 2026-12-27 15:0x

SESSION_LOG 의 **14:00~14:21 최종 성공 구간의 실제 명령**을 RUNBOOK §6·§9·§12 와 다시 대조 → 절차 누락 없음.
그 밖에 "따라하다 막힐 수 있는" 빈틈 5개를 찾아 RUNBOOK 에 추가:

| # | 빠져 있던 내용 | 추가 위치 |
|---|---|---|
| 1 | `/cores/a` 내장 51136B `final_patch` 는 verify_ucrt 패치 없음 → `Invalid UDID` 실패. 반드시 ret1_110(50728B)로 교체 | RUNBOOK §5 서두, §8 트러블 표 |
| 2 | DFU 진입은 사용자 물리 조작(문서 범위 밖), 우리가 확인하는 건 `0x1227` 뿐 | §1 |
| 3 | snapctl 업로드도 §12 hex 청크 방식이며 `snapctl_arm64_ent` 는 **미서명**(ldid 필요) | §6-4 |
| 4 | 백업 스냅샷 수는 기기/시도 횟수에 따라 다름 (이 기기 2개, 새 기기 1개) | §6-4 |
| 5 | data_ark hex→plistlib 로 상태 읽는 호스트 헬퍼 (Activated/BrickState 확인용) | §14 신설 |

추가 검증: `sha256.txt` ↔ files 재확인 PASS. RUNBOOK 424줄로 갱신.

---

## 8. 3차 전수조사 (2026-12-27 15:0x) + EXECUTION_SHEET 신설

- sha256 12/12 PASS. 문서 간 상호참조(백틱 `.md` 링크) 전부 해결. RUNBOOK 파일표 ucrt 이름 `ucrt.pem` 으로 정정.
- README 원본위치 경로 `../t2-analysis-84/...` 로 정정(상대경로).
- 남은 CJK 오타 정리(FULL_HISTORY "라・무디스크"→ramdisk, EXECUTION_SHEET "永구화"→영구화).
- **신규: `EXECUTION_SHEET.md`** — "지우기 직후 + DFU + bridgeOS 11.0.1" 같은 상황에서
  §0 준비 → §1 gaster → §2 blitz(1차) → §3 disk patch+snapshot(영구화) → §4 enable→TDM → §5 판정/막히면
  을 위→아래로 그대로 실행하는 시트. README 최상단에 링크.
- 이 시트의 컨테이너 경로는 이 기기(47584581…) 기준 — 다른 기기는 §1 의 for-loop 로 찾은 <C> 로 sed 교체.


---

## 9. 4차 전수조사 (2026-12-27 15:1x) — "초기화부터" 누락 확인

- 요청: "mac 초기화 부터 성공까지 모든 가이드 내용이 포함됐는지"
- **발견: 문서가 "Mac 지우기 직후"를 전제로 시작하고, Mac 지우기 단계 자체의 절차·기대상태가 없었음.**
- 추가: `EXECUTION_SHEET.md` 에 **§-1 "초기화 — Mac 지우기"** (인터넷 복구 → 복구 지원 → Mac 지우기 →
  기대 상태값: 47584581 / Unactivated / BrickState true / 24P6010 / activation_records 없음 / enabled / 51136),
  `RUNBOOK.md` §1-0 추가, `REPLAY_CHECKLIST.md` §0 확장.
- §-1 에서부터 EXECUTION_SHEET §0→§1→§2→§3→§4 로 이어짐: 초기화 → 준비 → gaster/SSH → 1차 blitz → 영구화 → enable → TDM.
- (참고: DFU Restore 의 erase 는 이 성공 레시피가 아님 — 문서에 명시.)


---

## 10. 5차 전수조사 (2026-12-27 15:2x)

- `EXECUTION_SHEET.md` 안의 "§12" 참조가 RUNBOOK 섹션임을 명시(`RUNBOOK §12`) — 수정.
- 호스트 전제 경로 실존 확인: `checkm9/.venv/bin/python`, `gaster-build/run_gaster.py`, `bin/palera1n-macos-x86_64`, `t2-analysis/ramdisk/ramdisk_patched.dmg` → 모두 있음.
- `cd files && shasum -a 256 -c ../sha256.txt` → 12/12 OK.
- EXECUTION_SHEET 내 백틱 파일 참조 유효 (ret1_110.dylib / ucrt.pem / RUNBOOK.md / /tmp/blitz_cmds.txt 등).
- 남은 것: 이 문서는 실기 1회 성공 기준 — 다른 기기 실측은 아직 없음 (AUDIT §5 기재).


---

## 11. 6차 전수조사 — 다른 맥북프로 적용 가능성 (15:3x)

- 신규 문서 `APPLICABILITY_OTHER_MACS.md` 추가.
- 실측 검증 모델: iBridge2,14 11.0.1(성공 전체) / iBridge2,3 11.0.1(ret1 성공) / iBridge2,14 11.0(ret1) / iBridge2,3 8.4(불가-주소다름).
- 판정법: `SystemVersion 11.0.1/24P6010` + 패치 전 바이트 3개(0x77d4 ff4301d1f85f01a9, 0x4e80 ff8305d1fc6f10a9, 0x43934 e1020000) 일치 → 같은 offset 사용 가능.
- 기기별 교체: container uuid, 스냅샷 이름, ucrt(serial), blitz cmd의 container 경로.
- RUNBOOK §7·README·CHECKLIST에 링크/자가진단 추가.
---

## 12. 7차 전수조사 (18:1x) — TDM 이후/다른 기기 문서 추가 후

- 신규 문서: OPTION_BOOT_SUCCESS_RECIPE.md · FIX_OPTION_BOOT_AFTER_TDM.md · SUCCESS_AFTER_RESTORE_20261227.md ·
  AFTER_TDM_SUCCESS_CONDITIONS_FULL.md · SESSION_LOG_20261227_PART2_AFTER.md · OPTION_BOOT_OTHER_MACS.md ·
  verify_success_conditions.sh · verify_success_deep.sh · make_boot0080.py
- README 목록에 전부 수록 확인. 문서 상호 참조 확인 (남은 bad refs 는 기존 SESSION_LOG 의 대화 원문 인용 — 무관)
- files/ 14개 (Boot0080 hex 2개 추가) → sha256.txt 에 2줄 추가, `cd files && shasum -a 256 -c ../sha256.txt` 14/14 OK
- make_boot0080.py 로 우리 값 재생성 → files/boot0080_284B_success_current.hex 와 MATCH 확인
- 공통 핵심 조건(비프음 = 활성화 검증 통과 부팅) 이 README·OPTION 레시피·AFTER_TDM 문서에 들어갔는지 확인

---

## 13. 8차 전수조사 — "성공 폴더 완결성" (18:1x)

- **성공 덤프 3개가 폴더에 없었음** → `dumps/` 로 복사:
  success_dump_1750.txt · success_verify_20261227_180046.txt · success_deep_20261227_180438.txt
- README 에 `dumps/` 표 추가 · "2차 성공" 안내/상태줄 갱신(앞 §) · files 표에 boot0080 hex 2개
- REPLAY_CHECKLIST 에 **§7 2차(복원 후 Option) 체크리스트** 추가
- EXECUTION_SHEET 에 **§6-1 Option/시동디스크 최종 해결 절차** (7단계) 추가
- RUNBOOK · APPLICABILITY 에 2차 성공 문서 포인터 추가
- 최종: md 15 · tools 3 · files 14 · dumps 3 · sha 14/14 OK · 상호링크 정상

---

## 14. 9차 전수조사 (18:2x)

- 키워드 커버리지: 비프음 15문서 · Option 13 · Boot0080 11 · 503E75A5/13A0423D 7 · make_boot0080 5 · dumps 3
- **TDM 단축키 = 부팅 중 T 키** 라는 사실이 EXECUTION_SHEET/RUNBOOK 에 없던 것 → 추가 (T 키 3문서→5문서)
- OPTION_BOOT_SUCCESS_RECIPE 끝에 **E. 증상별 대응 표** 추가 (Option 안 뜸 / Failed to create activation request / kernel panic / 복구모드 반복 / 비프음 없음)

---

## 15. 10차 전수조사 (18:3x)

- **상황별 진입점(네비게이션) 문서가 없었음** → `START_HERE.md` 신설 (A 초기화→TDM / B 복원 후 Option / C 다른 기기 / D 문제해결)
- README 상단·목록에 START_HERE 링크 추가
- 기록 한계 명시: "대상디스크 복원" 의 세부 절차는 세션 로그에 없음 (AFTER_TDM 문서에 주석)

---

## 16. 11차 전수조사 (18:4x)

- verify 스크립트의 `diskutil apfs listSnapshots disk1` 이 실제 실행에서 **오류/무출력**
  (disk1 은 APFS Volume 이 아님 · disk1s1 은 "mount point required -69854") → **`diskutil apfs listSnapshots /`** (마운트된 스냅샷 경로) 로 수정.
  (스냅샷 정보는 `diskutil apfs list` 출력에도 있어 이미 확인됨: Snapshot 38227E18-…, Snapshot Sealed Yes)

---

## 17. 12차 전수조사

- `dumps/` 에 설명(README) 없음 → `dumps/README.md` 인덱스 추가
- macOS `Provisioning UDID`(449273BA-…) ↔ T2 UDID(00008012-0001293234028026) 차이를 주석 (혼동 방지)

---

## 18. 13차 전수조사

- **용어 사전 없음** → `GLOSSARY.md` 신설 (DFU/gaster/ret1/ucrt/UIK/data_ark/TDM·T 키/비프음/boot.efi/Preboot/
  스냅샷/Boot0080/BootOrder/efi-boot-device/정책 3값/AMFI/Activation Lock)
- **시간대 표기 혼동**: 로그는 UTC, 문서 시각은 KST — GLOSSARY 에 주석 (예 06:09 UTC = 15:09 KST)
- README 목록에 GLOSSARY 추가

---

## 19. 14차 전수조사

- **성공 후 주의사항/유지보수 문서가 없었음** → `CAUTIONS_AFTER_SUCCESS.md` 신설
  (하지 말 것: 재 Erase/Revive·nvram -c·amfi boot-args 재설정, 업데이트 시 스냅샷 변경 주의, 백업 명령, 1분 체크)
- README 목록 추가

---

## 20. 15차 전수조사

- 문서가 인용하는 `UCRT_BUILD.md` 가 성공 폴더에 없음 → `refs/UCRT_BUILD.md` 로 복사 (24KB) · 인용 경로 정정
- README 에 `refs/` 섹션 추가

---

## 21. 16차 전수조사 — 문서 간 모순 수정

- **SUCCESS_AFTER_RESTORE_20261227.md** 이 "성공 시점 boot-args = amfi 3종" 으로 적고 있었음 →
  실제 성공 덤프엔 boot-args 항목 **없음** → "없음(빈값)" 으로 정정 (amfi 는 중간 시도)  ← **§26 에서 정정: macOS 덤프 한정, bridgeOS nvram 에는 amfi 3종 있음**
- **FIX_OPTION_BOOT_AFTER_TDM.md §3** "최종 성공 설정 → boot-args amfi 3종" → "성공 시점 덤프에는 없음" 으로 정정 (§6·§7 덤프 근거)
- grep 으로 boot-args 관련 문서 전수 대조 — 위 2곳 외엔 "성공 상태엔 없음" 으로 일관됨

---

## 22. 17차 전수조사 — /tmp 작업 파일 누락

- `/tmp` 에 있던 작업 파일 **142개(약 25MB)가 성공 폴더에 없었음** → `tmp_archive/` 로 전체 복사 (+README)
- 주요: `t2ssh.exp` (RUNBOOK 이 인용하는데 폴더에 없었음) · `snapupload.exp` · data_ark 상태 스냅샷(ark_*.txt, nochime_state 등) ·
  `boot0080_300.hex` · `boot0080_write_cmd.txt` · `efibootdev_val.txt` · `ma_full_hex.txt` · gaster 로그 · blitz 출력들
- RUNBOOK 의 `/tmp/t2ssh.exp` 언급 → `tmp_archive/t2ssh.exp` 사본 안내 추가
- README 에 tmp_archive 섹션 추가
- 제외: greeting4.jsonl(134MB) · mysess2.jsonl(20MB) — 세션 원문은 SESSION_LOG 문서로 이미 보존

---

## 23. 18차 전수조사

- 폴더 전체(문서·dumps·refs·tmp_archive) 무결성 매니페스트가 없었음 → `SHA256SUMS_ALL.txt` 생성 (전체 파일 해시)
- README 목록 추가
- 검사: 문서 외 신규 산출물(dumps·tmp_archive·refs) 도 폴더 안에 존재 확인

---

## 24. 19차 전수조사

- **SHA256SUMS_ALL.txt 가 생성 직후의 README/AUDIT 수정으로 stale** (2 FAILED) → 수정 후 **재생성** (184줄, 재검증 전부 OK)
- README 에 "문서 수정 후 매니페스트 재생성" 명령 기재 (순서 규칙: 편집 → 마지막에 SHA 재생성)

---

## 25. 20차 전수조사

- 폴더 자체를 매번 수동 점검 → `audit_folder.py` 추가 (SHA 파일·SHA256SUMS·README 수록·내부링크·카운트 자동확인)
- README 에 실행 안내 추가

---

## 26. 21차 전수조사 — boot-args 를 둘러싼 큰 모순 (중대)

- 성공 직후 macOS `nvram -p` 덤프에 boot-args 가 없어서 "성공 상태엔 boot-args 없음 → 조건 아님" 으로
  여러 문서(OPTION_BOOT_SUCCESS_RECIPE · FIX · AFTER_TDM · CAUTIONS · OTHER_MACS · EXECUTION_SHEET ·
  START_HERE · REPLAY_CHECKLIST · SUCCESS_AFTER_RESTORE · CODEX_PROMPT)에 적어 두었음.
- 그러나 Tahoe 이후 bridgeOS SSH 의 `nvram -p` 에는 **boot-args amfi 3종이 있음**을 확인.
  우리는 17:40 에 이를 설정한 뒤 지우지 않았음 → **성공 시점에도 있었던 것**.
  macOS `nvram -p` (Mac store) 는 bridgeOS store 의 boot-args 를 안 보여준 것 (store 차이).
- ⇒ "조건 아님" 결론은 근거 부족 — **성공 상태 = bridgeOS boot-args amfi 3종 포함** 으로 정정.
  관련 11개 문서 문장 수정 (boot-args "없음/비움" → "bridgeOS nvram 의 amfi 3종").
  ※ "조건인지" A/B 는 안 함 → 현재는 "성공 상태 값에 포함"으로 기술.
- PLUS: ONE_SHOT_SUCCESS_GUIDE 의 재시도 함정 목록 재검증 (284×3 · 446 %00 · 622 hex · 8BE4DF61 GUID · Macintosh HD2 표기)
