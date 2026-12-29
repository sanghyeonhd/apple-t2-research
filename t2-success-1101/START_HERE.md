# START HERE — 상황별 읽는 순서 (성공 문서 진입점)

**공통 핵심 조건: 성공한 부팅은 "비프음"과 함께였다** = 그 부팅에서 활성화 검증(`Successfully validated production UCRT.`
→ `Activation State: Activated`)이 통과됐다는 뜻. 비프음 없는 부팅(복구모드 등)은 성공 아님.

## 지금 어느 상황인가?

### A. "Mac 지우기(초기화) 직후" (macOS 볼륨 없음) → TDM 성공까지
→ **`EXECUTION_SHEET.md`** (위→아래)
- §-1 초기화(인터넷 복구 → 복구 지원 → Mac 지우기)
- §0 호스트 준비 → §1 DFU→gaster→SSH → §2 blitz(ret1+ucrt→Activated) → §3 dd+스냅샷 → §4 enable → §5 판정
- 자세한 배경: `RUNBOOK.md` · 통과 기준: `REPLAY_CHECKLIST.md` · 막히면 `RUNBOOK.md §13`

### B. "TDM 성공 후 대상디스크 복원" → Option(⌥)/시동디스크 부팅이 안 될 때
→ **`OPTION_BOOT_SUCCESS_RECIPE.md`** (최종 정답, 17:43:51 성공)
- 상태: Activated · enabled · 패치 스냅샷(Sealed)
- 현재 Preboot UUID·경로를 efi-boot-device 에서 읽어 → Boot0080(284B) 재작성 + BootOrder=8000 + GUID 정책 3값
- 경위·증거: `FIX_OPTION_BOOT_AFTER_TDM.md` · 전과정 타임라인: `AFTER_TDM_SUCCESS_CONDITIONS_FULL.md`
- 덤프: `dumps/`

### C. "다른 맥북프로" 에서 재현
→ **`APPLICABILITY_OTHER_MACS.md`** (TDM 레시피 적용 조건·자가진단 바이트)
→ **`OPTION_BOOT_OTHER_MACS.md`** (Option 부팅 해결의 기기별/공통 구분 · `make_boot0080.py`)

### D. 안 되면
→ `RUNBOOK.md §13` (실패 시에도 올바른 길로 — 증상→원인→복구 표)
→ `OPTION_BOOT_SUCCESS_RECIPE.md §E` (Option 경로 증상별 대응)
→ `RETROSPECTIVE_WHY_FAILED.md` (잘못된 전제·실패 카탈로그)

## 필수 3조건 (요약)
1. **활성화**: data_ark Activated · mobileactivationd enabled · (영구화) 패치 스냅샷 Sealed
2. **부팅 항목**: 현재 Preboot 로 맞춘 Boot0080(284B) + BootOrder=8000 + efi-boot-device + bless
3. **정책**: StartupManagerPolicy %03 · StartupManagerManagedPolicy %00 · AppleSecureBootPolicy %01
   (boot-args(bridgeOS) = amfi 3종)

## 로그·덤프
- `SESSION_LOG_20261227.md` (05:17~14:24) · `SESSION_LOG_20261227_PART2_AFTER.md` (14:24~18:10)
- `dumps/success_dump_1750.txt` · `dumps/success_verify_20261227_180046.txt` · `dumps/success_deep_20261227_180438.txt`
