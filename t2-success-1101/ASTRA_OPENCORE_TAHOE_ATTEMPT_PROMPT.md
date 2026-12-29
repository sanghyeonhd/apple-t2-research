# [Astra 지시] MacBookPro16,1 — 15인치에서 성공한 OpenCore(BridgePatcher) EFI 로 Tahoe 26.7.5 부팅 시도

## 0. 판단 (사용자 결론)
Tahoe 는 Sequoia 와 보안 요소가 달라, Sequoia 에서 성공한 조합(Boot0080/efi-boot-device + activation 패치)이 통하지 않는다.
**15인치(MacBookPro15,1) 에서 OpenCore EFI 로 Tahoe 가 실제 구동 중** → 이 EFI 를 16,1 에 맞춰 시도하는 것이 남은 유일한 길.
지금 16,1 은 Sequoia 15.7.4 (24G517) 성공 부팅 상태 (bridgeOS 11.0.1 / 24P6010 · data_ark Activated · 패치됨).

## 1. 대상·값
- 16치: MacBookPro16,1 / iBridge2,14 J152fAP · 512GB 볼륨 `Macintosh HD2` = macOS 26.7.5 (25G450)
  System 818917AA-… · Preboot BAD3D8D2-1202-47F0-B7A2-C934046E65F3 · 그룹 1BF7E8AE-6C6B-45E0-AB01-FD12D04E0136
  스냅샷 05735E15-694A-4C25-B56D-05AAAF1B4FDC · 시동 메뉴 이름 "Macintosh Tahoe" · boot.efi 7238ca9b…
- Sequoia 성공값: Boot0080 284×3(8BE4DF61 / A5CE328C / 7C436110) · efi-boot-device 446 (503E75A5, 13A0423D) ·
  efi-boot-device-data 622 · BootOrder 8000 · StartupManagerPolicy %03 / Managed %00 · AppleSecureBootPolicy %01 ·
  boot-args(bridgeOS) amfi 3종 · data_ark Activated · mobileactivationd enabled · 패치(30676/20096=20008052c0035fd6, 276788=60020000)
  스냅샷 old-603D + com.apple.os.update-603D68EF…
  → `bootguard/` golden · `files/boot0080_284B_success_current.hex` · `dumps/success_dump_1750.txt`
- 15인치 쪽 자료: ~/Desktop/Tahoe-OpenCore-Installation/ (05-EFI-GENERATED: OpenCore-Build-MacBookPro15,1, Internal/External OpenCore,
  04-EFI-BACKUP*, 06-EFI-VALIDATION.md, 03-INSTALLATION-PLAN.md, 09-INSTALLATION-LOG.md …)
  15인치에서 쓴 것: **BridgePatcher 4.0.0.2024000 (OCLP 기반)** — T2TahoeFixup kext 포함.
- 문서: `TAHOE_ATTEMPT_AND_RECOVERY.md` (Astra 1차 조사 · 웹 사례), `AH...` 아니고 `TAHOE_RECOVERY_HOWTO_DETAIL.md`,
  `TAHOE_BOOT_DECISION_PLAN.md`, `ONE_SHOT_SUCCESS_GUIDE.md`, `ASTRA_TAHOE_PROBLEM_PROMPT.md`

## 2. 할 일
1. **백업 먼저**: 현재 nvram 값(성공값 그대로), 정책, EFI(ESP disk0s1) 전체(SIP: 예전 04-EFI-BACKUP*), `bless --info /`, `diskutil apfs list`.
2. **16,1 용 EFI 확보**:
   - BridgePatcher 4.0.0.2024000 에서 모델 MacBookPro16,1 로 빌드 가능한지 확인 (가능하면 그걸 사용).
   - 불가하면 15,1 빌드 EFI 를 베이스로 SMBIOS/board-id(16,1) 를 16,1 값으로 바꿔 — 단 T2TahoeFixup 은
     "native supported T2 Macs — dormant unless forced" 이므로 **force 옵션(`-t2tahoeforce`) / `-t2acmfallback`** 검토.
   - OpenCore NVRAM Add 로 성공값(efi-boot-device 등)도 쓸 수 있음 (앞선 ASTRA_DFU_ELIMINATION_PROMPT).
3. **설치 위치**: ESP(disk0s1) 또는 외장 USB EFI (후자가 안전 — 내부 EFI 는 백업 후).
4. **보안 설정**: BridgePatcher 지침은 "보안 없음(No Security) + 외부 부팅 허용" 이 필요할 수 있음
   → 현재 AppleSecureBootPolicy %01 · StartupManagerPolicy %03 값을 먼저 기록하고, 바꿨다면 나중에 원래대로.
5. **시도**: 재시동 → Option(⌥) → **EFI Boot / BridgePatcher (SSD)** → OpenCore picker → **Macintosh Tahoe** → 부팅 결과 기록.
6. **결과**: 성공하면(로그인·데스크톱) — 그 상태 기록 + Tahoe 를 기본으로 할지 결정.
   실패하면 — 화면/로그(부트 로그, `mobileactivationd` 크래시 여부, CODESIGNING 인지) 확보 → **Sequoia 성공값으로 복귀**
   (TAHOE_RECOVERY_HOWTO_DETAIL.md; 최근 성공 패턴: gaster·SSH 확인만 → 전원 OFF→ON → 비프음 → Option → Macintosh HD)
7. 결과를 문서로 남길 것 (`OPENCORE_TAHOE_ATTEMPT_20261229.md` 같은 파일).

## 3. 제약
- Sequoia 15.7.4 볼륨 Erase · nvram -c 금지. Tahoe 볼륨 Erase 금지(복제본만 시도).
- 시험 중 실패해도 성공값 복귀 절차 보장. 모든 변경은 기록·롤백 가능하게.
- 15인치의 EFI/자료는 읽기 전용으로만; 15인치 자체 설정은 건드리지 말 것.
