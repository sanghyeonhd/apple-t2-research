[MacBookPro16,1 T2 — macOS 26 Tahoe 를 "새 APFS 볼륨"에 설치 시도 — 인수인계 프롬프트]

# 0. 작업 전에 반드시 읽을 것 (이 폴더 = /Users/deniallee/Desktop/apple-t2-research/t2-success-1101)
- START_HERE.md · OPTION_BOOT_SUCCESS_RECIPE.md · CAUTIONS_AFTER_SUCCESS.md
- TAHOE_NEW_VOLUME_HANDOFF.md (이 작업의 위험·체크)
- APPLICATION: APPLICABILITY_OTHER_MACS.md · OPTION_BOOT_OTHER_MACS.md (offset 자가진단)
- 덤프: dumps/ (성공 상태 원문)

# 1. 기기 / 현재 상태 (2026-12-27 17:43:51 KST 성공 직후, 아직 정상 동작 중)
- MacBookPro16,1 (A2141 1TB) · iBridge2,14 J152fAP · bridgeOS **11.0.1 (24P6010)** · macOS **15.7.4 (24G517)**
- Serial C02CF0NRMD6W · T2 UDID 00008012-0001293234028026 · ECID 0x0001293234028026
- data_ark **Activated** · mobileactivationd **enabled** · 패치 스냅샷(Sealed) — `0x77d4`/`0x4e80`=20008052c0035fd6 · `0x43934`=60020000
- Boot0080 (284B, 503E75A5-27AF-4B00-A774-655278EBD743 / 13A0423D-5B2C-459D-9D97-8523E8987593 경로) ·
  BootOrder 8000 · efi-boot-device · StartupManagerPolicy %03 · StartupManagerManagedPolicy %00 · AppleSecureBootPolicy %01
- boot-args(bridgeOS nvram) = amfi 3종 · Activation Lock Status Disabled · SIP enabled · Authenticated Root enabled
- 그리고 지금은 **Option(⌥) 시동 관리자 OK · T 키 TDM OK · macOS 로그인 OK · 재부팅/전원 on-off OK**
- ⚠ 이 성공의 공통 핵심: **부팅 시 "비프음" = 활성화 검증 통과**. 비프음 없는 부팅은 실패다.

# 2. 목표
지금의 15.7.4 볼륨을 지우지 않고, **같은 APFS container 안에 새 APFS 볼륨**을 만들어
macOS 26 Tahoe 를 설치해 그 볼륨으로 부팅해 보고, 잘 되면 나중에 옛 볼륨을 지우는 방향으로 검토·시도.
(파티션 재분할 아님 — APFS 볼륨 추가)

# 3. 절대 하지 말 것
- Software Update(자동 업데이트 포함)로 "업데이트" 하지 말 것. 현재 OS 에서 시도하면 **"T2 칩 상태값이 안 맞다(1)"** 메시지가 났다고 함 → 그 메시지 원문을 먼저 기록.
- 15.7.4 볼륨 삭제/Erase/Revive 금지.
- 새 bridgeOS 에 11.0.1 용 offset 을 그대로 적용 금지.
- 절전/재부팅 전 상태 덤프 없이 진행 금지.

# 4. 가장 큰 위험 (이걸 항상 먼저 생각)
macOS 26 설치/업데이트는 **bridgeOS(T2 펌웨어)도 올린다**. 우리 '성공'은 bridgeOS 11.0.1 의 특정 offset 5패치
(ret1_110.dylib)로 verify 를 통과시킨 상태다. 새 bridgeOS 가 깔리면
→ offset 무효 → verify_ucrt 실패 → data_ark Unactivated → 시동디스크 부팅 불가(이번 사건과 같은 상태).
=> 새 버전에서 부팅이 안 되면: 새 `/usr/libexec/mobileactivationd` 를 DD/hex 로 뽑아
   - `xxd -p -s 30676 -l 8` / `-s 20096 -l 8` / `-s 276788 -l 4` 가 **패치 전** 값(ff4301d1f85f01a9 / ff8305d1fc6f10a9 / e1020000) 인지 확인
   - 다르면 멈추고 새 offset 재분석 대상 (APPLICABILITY 문서의 자가진단).
- bridgeOS 업그레이드는 볼륨 무관, 기기 전체에 영향을 준다 → "옛 볼륨 보존"이 안전장치로 완전하지 않을 수 있음.
- 이전 Tahoe 시도가 이번 사건의 시작 (RETROSPECTIVE_WHY_FAILED.md §2.5).

# 5. 하기 전 체크(/백업)
- [ ] `nvram -p` · `sudo ioreg -l -w0`(EFI vars) · `bless --info /` · `diskutil apfs list` 새로 저장(백업)
- [ ] diskutil apfs list 에서 APFS container 여유공간 확인 (Tahoe 설치 ~30GB+ 필요)
- [ ] "Install macOS Tahoe" **전체 installer** 확보 (Software Update 아님)
- [ ] 같은 container 에 APFS 볼륨 추가 (Disk Utility → 볼륨 추가, 예 "Tahoe") — 옛 볼륨은 그대로
- [ ] Option 시동 관리자에 두 볼륨이 보이는지 확인
- [ ] 설치 후 **bridgeOS 버전부터 확인**: `system_profiler SPiBridgeDataType | grep -i firmware` (24P6010 이 아니면 패치 무효)

# 6. 하려는 순서
1) 현재 상태 백업·기록 (위)
2) 새 APFS 볼륨 추가 ("Tahoe")
3) Tahoe installer 로 그 볼륨에 설치 (옛 볼륨 대상 아님)
4) 재시동 → Option → "Tahoe" 선택 → 부팅 → **비프음/부팅/로그인** 확인
5) bridgeOS 버전·data_ark·정책·스냅샷 확인 (성공 조건 세트가 그대로인지)
6) 성공이면 옛 볼륨 삭제는 마지막 (확인 후)
7) 실패 시: 무엇이 바뀌었는지(특히 bridgeOS/offset) 기록하고 여기서 멈춤; DFU 로 들어가 자가진단

# 7. 보고에 꼭 포함할 것
- 실행한 명령과 그 출력 (요약 출력 + 원문 파일 경로)
- "T2 칩 상태값" 메시지 원문
- bridgeOS 버전 (전/후) · macOS 버전
- 부팅시 비프음 유무 · Option 표시 볼륨 · 실패시 화면 문구
- 성공 상태 조건(위 #1) 어느 것이 유지/변했는지 체크리스트
- 위험 때문에 중단한 경우 그 이유

# 8. 참고 경로
- 성공 폴더: /Users/deniallee/Desktop/apple-t2-research/t2-success-1101/
- DFU 도구: /Users/deniallee/Desktop/apple-t2-research/checkm9/.venv/bin/python + ../gaster-build/run_gaster.py
  + ../bin/palera1n-macos-x86_64 + ../t2-analysis/ramdisk/ramdisk_patched.dmg (EXECUTION_SHEET §1)
- t2ssh: tmp_archive/t2ssh.exp, iproxy 2222 44

**요지: 성공 상태(비프음 나는 부팅)를 잃지 않도록 조심하며, "새 APFS 볼륨에 Tahoe 전체 설치"만 시도하고,
bridgeOS 가 바뀌면 즉시 멈추고 보고하라.**
