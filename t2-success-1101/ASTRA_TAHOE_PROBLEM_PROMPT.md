# [Astra 지시] MacBookPro16,1 T2 — macOS 26.7.5 Tahoe 가 실기에서 부팅되지 않는 문제의 원인 규명·해결

작업 디렉터리: /Users/deniallee/Desktop/apple-t2-research  (문서: t2-success-1101/)
기기: MacBookPro16,1 (A2141, 1TB, iBridge2,14 J152fAP), ECID 0x0001293234028026

## 1. 지금 상태 (2026-12-29, Revive 후 재적용 완료 = 성공 상태 복귀)
- bridgeOS 11.0.1 (24P6010) · macOS 15.7.4 (24G517) — **Sequoia 로 정상 부팅 성공** (방금 복귀)
- data_ark Activated · mobileactivationd enabled · 패치(20008052c0035fd6 등) 재적용됨
  (Revive → 1차 blitz(ret1→/cores/a, ucrt) → dd 5패치 → snapctl create/rename → enable
   → boot-args amfi 3종 재설정 → **전원 OFF→ON** → 비프음 → Option → Macintosh HD → 성공)
- Sequoia 성공 boot entry: Boot0080 284×3(byte 동일) · efi-boot-device 446(503E75A5…/13A0423D…, %00 포함) ·
  efi-boot-device-data 622 · BootOrder 8000 · StartupManagerPolicy %03 / Managed %00 / AppleSecureBootPolicy %01 ·
  boot-args(bridgeOS) amfi_get_out_of_my_way=1 amfi_allow_any_signature=1 cs_enforcement_disable=1
- Sequoia Preboot 볼륨 UUID 503E75A5-27AF-4B00-A774-655278EBD743 · 볼륨그룹/경로 13A0423D-5B2C-459D-9D97-8523E8987593
- 512GB 파티션(disk0s3, 512GB 컨테이너)에 **macOS 26.7.5 (25G450) Tahoe** 복제본 있음:
  - System 818917AA-A111-469F-BBC2-0B21F2ECA65F · Preboot BAD3D8D2-1202-47F0-B7A2-C934046E65F3
  - 그룹/Data 1BF7E8AE-6C6B-45E0-AB01-FD12D04E0136 · 시동 스냅샷 05735E15-694A-4C25-B56D-05AAAF1B4FDC
  - 시동 메뉴 이름 "Macintosh Tahoe" (볼륨 이름 Macintosh HD2) · boot.efi 7238ca9b… · snapshot sealed
  - ⚠ Preboot `<그룹폴더>/System/Library/CoreServices/.root_uuid` = 1A097231-3ECF-4F97-8A15-47C9F38D1407
    (15인치 원본 그룹) — 이 복제본 그룹 1BF7E8AE 와 **다름** (미수정, 실제 영향 미확인)

## 2. 문제
**Option(⌥) → Macintosh Tahoe → 부팅 시: 배가 꺼지거나 곧바로 복구모드로 간다** (비프음 없음). 실제 Tahoe 로 부팅된 적 없음.
- 최신 관찰: Tahoe 부팅 시도 시점에 `/private/var/mobile/Library/Logs/CrashReporter/mobileactivationd-2026-12-28-174409.ips`
  — `"signal":"SIGKILL - CODESIGNING"`, subtype `UNKNOWN_0x32 at 0x00000001041a4300` (예전 Sequoia 에서 봤던 그 CODESIGNING 크래시)
- 로그: 대개 검증 전에 실패 (`mobileactivationd.log` 마지막 = 그 전 검증 성공 18:34:12 UTC, 새 로그 없음)
- `-v` boot-args 를 줘도 화면에 커널 메시지가 나오지 않음
- Sequoia 쪽 설정은 성공값과 **byte 단위로 전수 일치** (nvram 전 항목, 스냅샷 이름, 정책, BootOrder … 대조 완료)

## 3. 지금까지 시도·배제 (반복하지 말 것)
- Tahoe 값으로 boot entry 적용(Boot0080 284·efi-boot-device·data) → 부팅 실패 (여러 번, 되돌림)
- Sequoia 값 복원 → (한때는 이걸로 복구됐으나) 어느 시점부터 성공값인데도 복구모드 → 원인 미확정
- `-v` 추가 → 안 보임. boot-args amfi 3종 유지
- data_ark Unactivated→kickstart 재활성 → 그 부팅에서도 chime 없음
- AppleFailedBootVolumeUUID (Tahoe 그룹 1BF7E8AE 로 박혀 있었음) 삭제 → 변화 없음
- A5CE328C…:Boot0080 이 성공값이 아니었던 것 발견→성공값으로 덮어씀 → 그래도 안 됨
- HW_BOOT_DATA 카운터·backlight-level 외 nvram 차이 없음
- snapctl list: 스냅샷 `old-…` + `com.apple.os.update-…` 정상 (Revive 뒤 새 이름)
- **Volatile: Revive(되살리기) 여러 번** → 이후 재적용(blitz·dd·snapshot rename·enable·boot-args) → Sequoia 복귀는 성공했으나 **Tahoe 부팅은 여전히 실패**
- 부팅 성공의 패턴: gaster/SSH 확인만 하고 **`reboot` 대신 전원 OFF→ON** → 비프음 → Option → 시동디스크
- 아직 안 한 것: 위 `.root_uuid` 불일치 수정. Sequoia 재설치(데이터 유지)도 미시도.

## 4. 후보 가설 (조사할 방향)
1. Tahoe(26.x) 부팅 때 T2 활성화 검증이 Sequoia 와 다르게 동작 → mobileactivationd CODESIGNING crash
   (bridgeOS 11.0.1 / 24P6010 은 Tahoe 호환 최소? 설치 이미지 BridgeProductBuildVersion 도 24P6010)
2. `.root_uuid` mismatch (1A097231 ↔ 그룹 1BF7E8AE) 가 Tahoe 부팅 root 마운트 실패 유발
3. Tahoe 복제본의 Preboot/bless/snapshot 정합 문제 (sealed/root-to false 등), blesh pointer
4. Tahoe boot entry 의 미세 값 문제 (efi-boot-device-data 등 — 확정 안 됨)
5. Tahoe 설치가 미완료? — 단 12/29 Astra 재검사로 「홈 0개·설정지원 전」은 **정정**. HD2 Data 에 설정 완료 표식+홈 1개 있음. 한때 Sealed Broken

## 5. 자료
- 성공 상태 문서·덤프: t2-success-1101/README.md, ONE_SHOT_SUCCESS_GUIDE.md, OPTION_BOOT_SUCCESS_RECIPE.md,
  TAHOE_BOOT_DECISION_PLAN.md, TAHOE_ATTEMPT_AND_RECOVERY.md, TAHOE_RECOVERY_HOWTO_DETAIL.md, AUDIT_REPORT.md
- dumps/: success_dump_1750.txt, success_verify_*.txt, success_deep_*.txt, tahoe_*preflight*.txt, tahoe_hd2_*info*.txt
- files/: boot0080_284B_success_current.hex, efi_boot_device_tahoe_candidate.txt, efi_boot_device_data_tahoe_candidate.*,
  boot0080_284B_tahoe_candidate.hex, ret1_110.dylib, ucrt.pem, snapctl_arm64_ent …
- DFU→gaster→SSH: `cd checkm9 && GASTER_TIMEOUT=900 .venv/bin/python -u ../gaster-build/run_gaster.py
  ../bin/palera1n-macos-x86_64 -r ../t2-analysis/ramdisk/ramdisk_patched.dmg -f -v`
  SSH: `T2CMD='...' /usr/bin/expect -f /tmp/t2ssh.exp` (pw alpine, iproxy 2222 44)
- bootguard (자동 복구 아이디어): t2-success-1101/bootguard/

## 6. 제약 (반드시)
- **Sequoia 15.7.4 볼륨·성공 상태를 지울 것(Erase)·nvram -c 금지.** 작업 전 현재값 덤프 필수.
- 성공으로 되돌아가는 절차는 TAHOE_BOOT_DECISION_PLAN.md 갈래 1 / TAHOE_RECOVERY_HOWTO_DETAIL.md.
- 정답을 모르면 "가설 → 실험 → 되돌리기" 로. 실패 시 원래 성공값(위 1절)으로 복귀 가능해야 함.
- 결과는 문서로 남겨라 (무엇을 바꾸고/읽고/무엇을 알게 됐는지).

## 7. 요청
**Tahoe 26.7.5 가 실기에서 부팅되게 하는 원인과 해결책을 찾아라.**
특히 ① Tahoe 부팅 실패의 정확한 지점/문구(로그·crash·기록), ② .root_uuid mismatch 의 영향 검증(수정 포함),
③ T2 활성화 검증이 Tahoe 에서 왜 CODESIGNING 으로 죽는지 — 이 셋을 우선 조사하라.
성공하면 Option → Macintosh Tahoe → Setup Assistant 가 뜬다.
