# T2 bridgeOS 11.0.1 — 성공 방식 모음

> ⭐ **공통 핵심 조건**: 성공한 모든 부팅은 **비프음**과 함께였다 — 그 부팅에서 활성화 검증이 통과(`Successfully validated production UCRT.` → `Activated`)돼 부팅됐다는 뜻. 비프음 없는 부팅(복구모드 등)은 성공 아님.

**2026-12-27 성공** · MacBookPro16,1 (A2141 1TB) / iBridge2,14 J152fAP / **bridgeOS 11.0.1 (24P6010)**
**상태: Mac 지우기(초기화) 직후 → 활성화 → TDM 성공 (14:21) → 대상디스크 복원 → Option/시동디스크 부팅 성공 (17:43:51)**

**2차 성공(Option/시동디스크) 문서 → `OPTION_BOOT_SUCCESS_RECIPE.md` · `AFTER_TDM_SUCCESS_CONDITIONS_FULL.md`**

---

## 결론 — TDM 이 안 뜨던 이유

> **TDM 모드(단축키)가 안 뜨던 관건은 기기가 "활성화 상태"가 아니었기 때문이다.**
> 활성화가 안 된 상태에서는 부팅 때 **애플 로고만 뜨고 비프음이 안 들렸고** TDM으로 들어가지지 않았다.
> 이 문서의 작업을 완료한 순간 **활성화가 되면서 비프음이 들리고 TDM 모드(단축키)로 진입**되었다.

즉: **활성화(Activated) → 부팅 비프음 → TDM 진입 가능.** TDM 단축키/시동디스크 설정 자체의 문제가 아니었다.

---

## 성공 공식 (5단계 요약)

| 단계 | 하는 일 | 통과 기준 |
|---|---|---|
| 0 | DFU(0x1227) 확인 | USB `0x1227` |
| 1 | gaster + `ramdisk_patched.dmg` → SSH | `0x8600`, remotectl iBridge2,14 11.0.1 |
| 2 | `ret1_110.dylib` → `/cores/a` + `ldid -S` | `LDID=0` |
| 3 | `ucrt.pem`(1613B) → `<컨테이너>/Library/activation_records/`; `launchctl kickstart -k system/com.apple.mobileactivationd` → **Activated** → `launchctl disable` → reboot | 로그 `ret1 patched ok=5` · `Successfully validated production UCRT.` · data_ark ActivationState=**Activated** · **활성화 비프음** |
| 4 | **영구화**: 디스크 `/usr/libexec/mobileactivationd` 에 ret1 5패치 dd → 새 스냅샷 생성 → 기존 이름(`com.apple.os.update-EFC6…`)으로 rename → reboot | 재부팅 후 xxd `20008052c0035fd6` · `60020000` 유지 |
| 5 | `launchctl enable system/com.apple.mobileactivationd` → reboot | 로그 `Successfully validated production UCRT.`→`Activation State: Activated` · **enabled** · **TDM 단축키 성공** |

요점: 3단계의 ret1 5패치를 **디스크 + 스냅샷**으로 영구화(4단계)하면, 매 부팅마다 UIK 공개키가 새로 만들어져도
`valid_ucrt_and_uik`·`verify_ucrt` 가 항상 통과 → **daemon enabled 상태로도 Activated 유지** → 비프음 → TDM.

---

## 이 폴더의 문서

> **🧭 처음 보면: `START_HERE.md`** — 상황별로 어느 문서를 볼지 안내.

> **⚡ 바로 실행: `EXECUTION_SHEET.md`** — 같은 상황(지우기 직후+DFU)에서 순서대로 따라하는 실행 시트.

| 파일 | 내용 |
|---|---|
| **ASTRA_OPENCORE_TAHOE_ATTEMPT_PROMPT.md** | ⭐ Astra 지시문 — 15인치 OpenCore/BridgePatcher EFI 로 16,1 Tahoe 부팅 시도 |
| **ASTRA_DFU_ELIMINATION_PROMPT.md** | ⭐ Astra 지시문 — DFU 없이 부팅항목 자동복구 (OpenCore NVRAM write + bootguard bless/reboot) |
| **ASTRA_TAHOE_PROBLEM_PROMPT.md** | ⭐ Astra 지시문 — Tahoe 부팅 실패 원인 규명·해결 (현재 상태·시도·가설) |
| **CODEX_ASTRA_TAHOE_PROMPT.md** | Codex Astra 에 전달할 Tahoe 새 볼륨 시도 프롬프트(원문) |
| **TAHOE_RECOVERY_HOWTO_DETAIL.md** | Tahoe 설치 후 15.7.4 복귀 — 상세 명령 (Boot0080·efi-boot-device·-data) |
| **TAHOE_BOOT_DECISION_PLAN.md** | HD2 부팅 시도 전 대비 — 성공/실패 두 갈래 조치 (값·명령) |
| **TAHOE_ATTEMPT_AND_RECOVERY.md** | Tahoe 설치 시도 → 복구기 → 15.7.4 부팅 회복 (1차 + 2차 Installer후 표준 EFI Boot0080 복원) |
| **TAHOE_NEW_VOLUME_HANDOFF.md** | Tahoe(26) 새 APFS 볼륨 설치 시도 — Codex 인수인계 (위험·체크) |
| **CAUTIONS_AFTER_SUCCESS.md** | 성공 후 주의·유지보수 (하지 말 것, 백업, 1분 체크) |
| **GLOSSARY.md** | 용어 사전 (DFU·gaster·ret1·UIK·BrickState·Boot0080·AMFI 등) |
| **REVISION_LOG.md** | 문서 개정·감사 이력 요약 |
| **BOOTGUARD_SIMULATION_20261229.md** | bootguard 시뮬레이션 결과·한계 |
| **MASTER_PROCEDURE_DFU_TO_LAYER4.md** | ⭐ DFU 복원→Option부팅→L1→bootguard→복구모드 보안옵션→L3→L4 전체 절차 |
| **TAHOE_512GB_EVIDENCE_ANALYSIS.md** | 512GB 증거 분석 (crash stack·page 매핑·S/G NVRAM 정정) |
| **NEXT_SESSION_TAHOE_SECURITY_DELTA_PROMPT.md** | Tahoe↔Sequoia 전환 시 보안 변경사항 전수 파악 프롬프트 |
| **NEXT_SESSION_AMFI_BOOTARGS_TAHOE_TEST_PROMPT.md** | AMFI 완화 boot-args 시험 (Sequoia 켜진 채로 설정→재시동→Tahoe) |
| **NEXT_SESSION_TAHOE_512GB_EVIDENCE_PROMPT.md** | 512GB Tahoe 볼륨 기록 전수조사(읽기전용) 지시 프롬프트 |
| **NEXT_SESSION_MINIMAL_OC_EXTERNAL_PROMPT.md** | ⭐ 외장 USB EFI + 최소 OpenCore config 시험 (충돌 NVRAM 항목 제외) |
| **NEXT_SESSION_LAYER3_PROMPT.md** | 레이어2 완료 후 새 세션용 — Layer 3 (OpenCore NVRAM write + BootProtect) 지시 |
| **NEXT_SESSION_SAFETYNET_PROMPT.md** | 새 세션(16인치) 지시 프롬프트 |
| **SAFETYNET_DEEPSEEK_BUNDLE_20261229.zip** | 16인치 새 세션용 zip (프롬프트 + bootguard + 문서) |
| **SAFETY_NET_PLAYBOOK.md** | ⭐ 최종 방어 조합 — 업데이트 차단·bootguard·OpenCore/RefindPlus·USB·DFU |
| **bootguard/README.md** | DFU 없이 부팅항목 자동 복구 — macOS LaunchDaemon bootguard |
| **ONE_SHOT_SUCCESS_GUIDE.md** | ⭐ 한 번에 성공하는 체크리스트 (재시도 유발 함정 전부 정리) |
| **START_HERE.md** | 🧭 상황별 진입점 (A 초기화→TDM · B 복원 후 Option · C 다른 기기 · D 문제해결) |
| **EXECUTION_SHEET.md** | 바로 실행용 시트 — 지우기 직후+DFU 에서 위→아래로 그대로 실행 |
| **AFTER_TDM_SUCCESS_CONDITIONS_FULL.md** | TDM 이후 되살리기~Option 성공 전과정 요약+성공조건 (기간·타임라인) |
| **SESSION_LOG_20261227_PART2_AFTER.md** | 14:24~18:10 대화록 원문 (2,820줄) |
| **OPTION_BOOT_OTHER_MACS.md** | 다른 맥북프로에 Option 부팅 해결 적용 (기기별 값·치환 도구) |
| **OPTION_BOOT_SUCCESS_RECIPE.md** | ⭐ Option(⌥) 시동디스크 부팅 최종 성공 레시피 (17:43:51) |
| **FIX_OPTION_BOOT_AFTER_TDM.md** | TDM 후 Option/시동디스크 부팅 문제 해결 기록 — 성공 설정 전부 |
| **SUCCESS_AFTER_RESTORE_20261227.md** | 2차 성공 — 대상디스크 복원 후 시동디스크 부팅 성공 상태·설정(17:49) |
| **RUNBOOK.md** | 실행 매뉴얼 — 단계별 명령·기대값·SHA-256·트러블슈팅·타기기 주의·UIK 영구화 부록 |
| **FULL_HISTORY.md** | 성공 당일 시간순 전체 기록 (05:17 초기화 직후 → 14:21 TDM 성공, 실패 시도 포함) |
| **SESSION_LOG_20261227.md** | 그 구간의 실제 대화 세션 원문 (사용자 발화·어시스턴트 답변·그때마다 한 작업) |
| **RETROSPECTIVE_WHY_FAILED.md** | 실패 복기 — 왜 그 전까지 실패했는지(잘못된 전제 4가지·실패 시도표·전환점·재발방지) |
| **APPLICABILITY_OTHER_MACS.md** | 다른 맥북프로 적용 조건·자가진단(바이트)·미검증 범위 |
| **AUDIT_REPORT.md** | 전수조사 보고서 (해시·offset·순서 대조, 수정 내역, §13 복구 트리 요지) |
| **REPLAY_CHECKLIST.md** | 단계별 체크리스트 (통과 기준 확인용) |
| **SHA256SUMS_ALL.txt** | 폴더 전체(문서·dumps·tmp_archive 포함) SHA-256 매니페스트 — 문서 수정 후 마지막에 재생성 (`find . -type f ! -name SHA256SUMS_ALL.txt -print0 \| sort -z \| xargs -0 shasum -a 256 > SHA256SUMS_ALL.txt`) |
| **sha256.txt** | `files/` 안 모든 파일(14개)의 SHA-256 |

## `files/` (실제 사용한 페이로드)

| 파일 | 크기 | 설명 |
|---|---|---|
| `ret1_110.dylib` / `ret1_110.c` | 50728 | ret1 5패치 dylib (source 포함) |
| `ucrt.pem` | 1613 | ucrt 인증서 |
| `Fpad_2085.bin` | 2085 | anchor6 (FDR-LOCAL-V1 PEM 1504B + zero pad) |
| `Apad_736.bin` | 736 | anchor7 (anchor_root PEM 607B + zero pad) |
| `ret1_8b.bin` | 8 | `20 00 80 52 C0 03 5F D6` = mov w0,#1; ret |
| `len_4b.bin` | 4 | `60 02 00 00` (=608) |
| `snapctl_arm64_ent` | 50632 | 스냅샷 툴 (ldid entitlement 서명 필요) / `snapctl.c`, `snapctl_ents.plist` |
| `blitz_after_erase.exp`, `blitz_cmds_after_erase.txt` | | 1차 적용 일괄 스크립트 (hex 청크 업로드) |
| `boot0080_284B_template_old.hex` | 568 hex | 성공기 Boot0080 284B 템플릿 (옛 Preboot UUID 기준) |
| `boot0080_284B_success_current.hex` | 568 hex | 현재 Preboot(503E75A5/13A0423D)로 치환한 최종 Boot0080 |

**폴더 자체 점검**: `python3 audit_folder.py` (매니페스트·링크·README 수록 자동 확인)
**VM 전달용 zip**: `VMWARE_ASTRA_BUNDLE_20261227.zip` (README_VM_BUNDLE.md 포함)
**Tahoe VM 값 추출**: `extract_tahoe_vm_info.sh` (VM 안에서 실행, 읽기 전용)
**검증 스크립트/도구**: `verify_success_conditions.sh` · `verify_success_deep.sh` (읽기전용, macOS에서 실행) · `make_boot0080.py` (다른 기기 UUID로 Boot0080 hex 생성)

## /tmp 작업 파일 보관 (tmp_archive/)

`/tmp`(호스트)의 작업 파일 142개(약 25MB) — `t2ssh.exp`, `snapupload.exp`, data_ark 상태 스냅샷, boot0080 hex, gaster 로그 등. → `tmp_archive/README.md`

## 참고 자료 (refs/)

- `refs/UCRT_BUILD.md` — ucrt(1613B) 제작 노트 (원본: ../t2-analysis/notes/UCRT_BUILD.md)

## 성공 덤프 (dumps/)

| 파일 | 내용 |
|---|---|
| `dumps/success_dump_1750.txt` | 성공 직후 macOS 덤프 (sw_vers·SPiBridge·nvram·bless·diskutil·ioreg EFI) |
| `dumps/success_verify_20261227_180046.txt` | verify_success_conditions.sh 출력 (Boot0080 경로·정책·snapshot·AMFI 등) |
| `dumps/success_deep_20261227_180438.txt` | verify_success_deep.sh 출력 (boottime 17:43:51·Activation Lock Disabled·ART enabled·log) |
| `dumps/README.md` | 덤프 인덱스 (각 파일 설명) |

## 빌드/호스트 조건 (요약)

- 대상 기기 bridgeOS **11.0.1 (24P6010)** (패치 주소가 11.0/11.0.1 용)
- 호스트: `/Users/deniallee/Desktop/apple-t2-research/checkm9/.venv` python, `gaster-build/run_gaster.py`, `bin/palera1n-macos-x86_64`,
  `t2-analysis/ramdisk/ramdisk_patched.dmg`, `iproxy 2222 44`, `expect`, USB-C
- DFU 진입은 물리 조작. DFU→gaster 후 SSH 는 1~2분내에 끊김(지구본) → 한 SSH 세션에서 일괄.

## 원본 위치 (이 폴더는 사본)

- `../t2-analysis-84/RECIPE_AFTER_ERASE_1101.md` (= RUNBOOK.md)
- `../t2-analysis-84/RECIPE_1101_FULL_HISTORY.md` (= FULL_HISTORY.md)
- `../t2-analysis-84/SESSION_20261227_0517_1421.md` (= SESSION_LOG_20261227.md)
- `../t2-analysis-84/notes.md` — 진행 로그

**이전의 "Activated + mobileactivationd disabled" 레시피는 구식/폐기.**

> **이 폴더가 최신·정본(canonical)이다.** (t2-analysis-84/ 의 원본 파일들은 이전 개정판일 수 있음 — 이 폴더 문서를 따를 것.)
