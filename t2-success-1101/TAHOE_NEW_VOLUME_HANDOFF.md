# Tahoe(26) — 새 APFS 볼륨에 설치 시도 — Codex 세션 인수인계

## 현재 성공 상태 (건드리지 말 것 먼저 읽기)
- macOS **15.7.4 (24G517)** · bridgeOS **11.0.1 (24P6010)** · MacBookPro16,1 / iBridge2,14
- T2: data_ark Activated · mobileactivationd enabled · **패치 스냅샷 Sealed** (ret1 5패치) · ucrt 1613
- Boot0080(284B, 503E75A5/13A0423D) · BootOrder 8000 · StartupManagerPolicy %03 · AppleSecureBootPolicy %01 · efi-boot-device
- boot-args 비어 있음 · Activation Lock Disabled · SIP / Authenticated Root enabled
- 성공 상태 문서: `START_HERE.md` · `OPTION_BOOT_SUCCESS_RECIPE.md` · `CAUTIONS_AFTER_SUCCESS.md` · `dumps/`

## 목표
"Mac을 지우지 않고" **같은 APFS container 에 새 볼륨**을 만들어 macOS 26 Tahoe 를 설치 → 그 볼륨으로 부팅 →
확인 후 옛(15.7.4) 볼륨을 삭제 — 즉 지금 성공 상태를 보존한 채 시험.

## 위험 (반드시 인지)
1. **macOS 26 설치/업데이트는 bridgeOS(T2 펌웨어)도 올린다** → 우리 패치는 bridgeOS 11.0.1 의 offset 전용.
   새 bridgeOS 가 되면 패치 무효 → verify 실패 → Unactivated → 시동디스크 부팅 불가(이번 사건과 같은 상태).
   → 새 bridgeOS 용 offset 재분석 필요 (APPLICABILITY_OTHER_MACS.md 의 자가진단 방식: xxd 바이트가 다르면 멈춤).
2. 현재 OS 업데이트 경로에서 "**T2 칩 상태값이 안 맞다(1)**" 는 메시지가 나옴 → installer 가 T2 상태를 검사.
   (우리 T2 Activated 는 ret1 패치로 통과시킨 상태 — 정품 검증 아님)
3. 이전 Tahoe 시도가 이번 사건의 시작 (RETROSPECTIVE_WHY_FAILED.md §2.5).
4. bridgeOS 업그레이드는 볼륨 무관 **기기 전체**에 영향을 준다 → "15.7.4 보존" 이 안전장치가 안 될 수 있음.

## 하기 전 체크
- [ ] 현재 상태 덤프: `nvram -p`, `sudo ioreg ...` (이미 dumps/ 에 있음) — 새 값은 새로 저장
- [ ] 같은 APFS container 에 **APFS 볼륨 추가** (파티션 재분할 아님): Disk Utility → 볼륨 추가 (예 "Tahoe")
      — 충분한 여유 공간 확인 (diskutil apfs list 에서 container free)
- [ ] "Install macOS Tahoe" 전체 installer 확보 (Software Update 아님)
- [ ] 15.7.4 볼륨은 절대 삭제하지 않음 (Option 에서 두 볼륨 보여야 함)
- [ ] 부팅 후 bridgeOS 버전 먼저 확인: `system_profiler SPiBridgeDataType | grep -i firmware` (24P6010 → 달라짐=패치 무효)

## 하지 말 것
- Software Update(자동 업데이트 포함) 로 업데이트하지 말 것 (B-위험 2)
- 옛 볼륨을 먼저 지우지 말 것
- 새 bridgeOS 에 11.0.1 용 offset 그대로 적용하지 말 것 (다르면 멈춤)

## 결과 기록용 체크 (되면)
- 새 볼륨 부팅 성공 여부 / bridgeOS 새 버전 값 / data_ark 상태 / chime 여부 / Option 시동 관리자 두 볼륨 표시
- 실패시 어디서 (부팅 못 함·복구모드·T2 상태 메시지) — 원문 텍스트 저장
