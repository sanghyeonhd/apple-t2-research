# [Astra/Codex 지시] DFU 없이 부팅 항목 자동 복구 — OpenCore NVRAM Write(프리부트) + bootguard(bless·auto-reboot)

작업 폴더: /Users/deniallee/Desktop/apple-t2-research/t2-success-1101  (호스트는 MacBookPro15,1 · 15.7.4 — 대상 16인치가 아님)
대상: MacBookPro16,1 (iBridge2,14 J152fAP) · bridgeOS 11.0.1 (24P6010) · macOS 15.7.4 (24G517) — **지금 Sequoia 정상 부팅 상태**

## 0. 목표
Tahoe 시도 등으로 boot entry 가 Tahoe 쪽으로 바뀌면 **DFU(0x1227)→gaster→SSH→nvram 수작업** 을 해야만 Sequoia 로 돌아왔다.
이 **DFU 왕복을 없애는 자동 복구 장치**를 만들어라 — 두 축:

- **① OpenCore NVRAM Write (프리부트·가장 강력)** — macOS 가 부팅하지 못해도(복구모드) 매 부팅 전에 성공값을 써 넣음.
- **② bootguard LaunchDaemon 보완** — macOS 가 뜨면 검사·복구 + `bless --setBoot` 공식 경로 + 복구 후 auto-reboot.

(이것은 Tahoe 자체 부팅 실패의 원인 규명과는 별개다 — 그건 `ASTRA_TAHOE_PROBLEM_PROMPT.md`(Astra 1차 조사가 이미 있음) · 손대지 말 것.)

## 1. 현재 성공값 (golden — byte 까지 검증됨 / 이 state 전용)
- `efi-boot-device` 446B-text: `bootguard/efi_boot_device.txt` (IOMatch UUID **503E75A5-27AF-4B00-A774-655278EBD743** · Path `\13A0423D-5B2C-459D-9D97-8523E8987593\System\Library\CoreServices\boot.efi` · 끝 %00 포함)
- `efi-boot-device-data` 622자 %-문자열: `bootguard/efi_boot_device_data.txt` (원 바이너리 276B)
- `Boot0080` 284B: `files/boot0080_284B_success_current.hex` (— `bootguard/boot0080.hex`/`.esc` 852자)
  **GUID 사본 3개 모두 이 값**: 8BE4DF61-93CA-11D2-AA0D-00E098032B8C / A5CE328C-769D-11E9-94C7-8C85906BAC48 / 7C436110-AB2A-4BBB-A880-FE41995C9F82
- `BootOrder` : 8BE4DF61 쪽 2B `0x8000` / 7C436110 쪽 ASCII "8000" (둘 다)
- `StartupManagerPolicy` %03 · `StartupManagerManagedPolicy` %00 · `AppleSecureBootPolicy` %01 · `AppleSecureBootUefiPolicy` %02
- boot-args (bridgeOS store): `amfi_get_out_of_my_way=1 amfi_allow_any_signature=1 cs_enforcement_disable=1`
- data_ark Activated · mobileactivationd enabled · 패치 : `/usr/libexec/mobileactivationd` 30676·20096 = `20008052c0035fd6`, 276788 `60020000`
- 스냅샷: `old-603D` + `com.apple.os.update-603D68EFC092A7EB7047EB5ECC8C2AB22995BFA0494243927AFC8F86CF306007A401F370046AE74C02891C3AE5390B7F`
- **※ 위 값은 이번 Revive 이후 state 기준. Revive/재설치로 UUID·스냅샷 이름이 바뀌면 golden 재생성 필요.**

## 2. 이미 있는 것
- `bootguard/` — bootguard.sh / install.sh / com.t2.bootguard.plist / golden / README
  - Astra 1차 지적: Boot0080 체크가 %-escape 때문에 오판하던 버그 → **`%10%5b%12%0e` 로 고침** 함, 보안설정 쓰기 줄 제거. 그 외 미검증.
  - 현재 `bootguard.sh` 는 nvram 직접 쓰기만; `bless` 없음 · auto-reboot 없음.
- 문서: `ONE_SHOT_SUCCESS_GUIDE.md`, `OPTION_BOOT_SUCCESS_RECIPE.md`, `TAHOE_BOOT_DECISION_PLAN.md`, `TAHOE_ATTEMPT_AND_RECOVERY.md`(Astra 1차 조사 포함), `AUDIT_REPORT.md`
- dumps/: success_dump_1750.txt 등 (성공 상태 원문)
- OpenCore 자료: ~/Desktop/Tahoe-OpenCore-Installation/ (07~10 문서, EFI 등), ~/Desktop/apple-t2-research/efiboot/, vm/OpenCore.img (이전 사용 흔적)
- DFU 복구 경로(백업 플랜): `TAHOE_RECOVERY_HOWTO_DETAIL.md` — gaster: `cd checkm9 && GASTER_TIMEOUT=900 .venv/bin/python -u ../gaster-build/run_gaster.py ../bin/palera1n-macos-x86_64 -r ../t2-analysis/ramdisk/ramdisk_patched.dmg -f -v` · SSH `T2CMD='...' /usr/bin/expect -f /tmp/t2ssh.exp` (pw alpine)

## 3. 할 일

### A. OpenCore NVRAM Write (프리부트)
1. OpenCore config.plist `NVRAM → Add` 에 아래를 **data(base64, 원 바이트)** 로 넣는 안 작성:
   - GUID `7C436110-…`: `efi-boot-device`, `efi-boot-device-data`
   - GUID `8BE4DF61-…`: `Boot0080`(284B), `BootOrder`(0x8000)
   - GUID `A5CE328C-…`: `Boot0080`(284B)  ← macOS 의 nvram 명령은 GUID 접두를 못 받는 약점을 OpenCore 가 보완
   - (선택) `7C436110-…`: `Boot0080`(284B), `BootOrder`("8000" ASCII)
2. `NVRAM → Delete` 에 같은 항목을 먼저 두기. `WriteFlash=true` 확인.
3. **구조 문제 풀기**: OpenCore 로 부팅하려면 efi-boot-device 가 ESP 의 OpenCore 를 가리켜야 하는데,
   OpenCore 가 그 값을 Sequoia Preboot 로 덮으면 다음 부팅부터는 OpenCore 를 안 거친다.
   → 설계 결정을 문서화: (a) OC 가 계속 상주(efi-boot-device→OC 유지, OC 가 Sequoia/Tahoe 체인로드) vs
   (b) OC 1회 구동 뒤 값 복원(그 뒤 DFU 없이 다시 OC 진입 불가) — (a) 를 우선 검토.
   T2 의 시동 보안(Startup Security: "보안 약화 + 외부 부팅 허용") 상태에서 OpenCore 부팅은 이 기기에서 이미 경험 있음(복제 때 사용).
4. config 편집·설치는 **반드시 기존 EFI 백업 후**, 실패 시 rolback 가능하게 (~/Desktop/Tahoe-OpenCore-Installation/04-EFI-BACKUP* 있음).

### B. bootguard 보완 (macOS 안)
- `bless` 추가: 상태 mismatch 시 `bless --setBoot --volume /` (또는 `--setBoot --snapshot …`) 을 실행해 Apple 공식 경로로 blessed snapshot 포인터까지 재설정.
- 복구 후 **auto-reboot** (옵션; 기본은 로그만)
- `--check` 모드 유지(지금 성공 상태에서 "OK" 로 나오는지 반드시 확인 — 이전 버그 수정 검증)
- `sudo bash install.sh` 로 설치 시 동작 확인 / 로그 `/var/log/t2bootguard.log`

### C. 검증·문서
- 작은 변경으로 시험(예: nvram 한 항목을 후보값으로 했다가 재부팅 → 자동 복구 되는지) → 복구 보장 확보.
- **실패 시 언제든 DFU 복구 경로** (TAHOE_RECOVERY_HOWTO_DETAIL) 로 성공값 복귀.
- 결과를 문서로: 무엇이 자동화되고/안되고 · OC 설정 파일 · 테스트 결과 · rollback.

## 4. 제약
- **Sequoia 15.7.4 볼륨 Erase · nvram -c · Tahoe 재시도 금지** (이번 과제는 자동복구 장치 만들기까지).
- 성공 상태를 잃지 말 것. 작업전 값 덤프. 마지막 상태는 Sequoia 정상 부팅 state 그대로.
- Astra 1차 권고: Tahoe 시도 반복 중단 · T2 CODESIGNING 원인은 별도 과제(`ASTRA_TAHOE_PROBLEM_PROMPT.md`).
- bootguard 가 macOS 부팅 실패(복구모드) 중엔 못 돈다 → ① OpenCore 가 그 구멍을 메우는지가 핵심 질문.
