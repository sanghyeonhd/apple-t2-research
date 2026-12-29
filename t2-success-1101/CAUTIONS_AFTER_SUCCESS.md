# 성공 후 주의사항 · 유지보수 (다시 실패하지 않도록)

## 하지 말 것
- **Mac 지우기/재설치/Revive 를 다시 하지 말 것** — 지금의 성공 상태(패치 스냅샷·정책·Boot0080)가 날아간다.
  (한다면 성공 폴더 처음부터 다시: START_HERE A 또는 B)
- **`nvram -c`** 금지 — 정책·Boot0080·efi-boot-device 가 사라진다.
- **boot-args (bridgeOS nvram) 의 amfi 3종을 지우지 말 것** — 성공 상태 값: `amfi_get_out_of_my_way=1 amfi_allow_any_signature=1 cs_enforcement_disable=1`
- 시스템 업데이트 후에는 **스냅샷(패치본)이 새 것으로 바뀌어 패치가 사라질 수 있음** →
  업데이트하면 재확인. (패치 사라지면: DFU→SSH→패치 → 스냅샷 rename 재실행)
- macOS 업데이트로 부팅 실패 시 ERASE 로 가지 말고 **START_HERE B 경로** (Boot0080·정책 재확인) 를 먼저.

## 성공 상태 백업 (권장)
```bash
nvram -p > ~/backup_nvram_success.txt
sudo ioreg -l -w0 > ~/backup_ioreg_success.txt
bless --info / > ~/backup_bless_success.txt
diskutil apfs list > ~/backup_disk_success.txt
```
- 그 안의 값(현재 Preboot UUID = 503E75A5-…, 경로 13A0423D-…, Boot0080 hex, 정책값)은
  **그 기기의 그 시점 값** — 다른 기기/재 Revive 후엔 바뀐다.
- 현재 덤프는 `dumps/` 에 이미 있음.

## 성공 확인 체크 (1분)
1. 비프음 (부팅 시) — 활성화 검증 통과의 표시
2. `nvram -p | grep -E 'StartupManagerPolicy|AppleSecureBootPolicy|BootOrder'` → %03 / %01 / 8000
3. `bless --info /` → Preboot/13A0423D-…/boot.efi
4. `diskutil apfs list` → Snapshot Sealed: Yes
5. Option(⌥) → 시동 관리자 → Macintosh HD
6. `system_profiler SPHardwareDataType | grep -i activation` → Activation Lock Status: Disabled

---

## 자동 업데이트 (Software Update) — 지금은 끄세요

- **자동 업데이트(자동 확인/다운로드/설치)도 같은 Software Update 경로** → macOS 를 올리면 **bridgeOS(T2 펌웨어)도 함께 올라갈 수 있다**.
  → 우리 성공은 bridgeOS **11.0.1 (24P6010)** 의 특정 offset 5패치로 verify 를 통과시킨 상태 → bridgeOS 가 바뀌면 패치 무효 →
  data_ark Unactivated → 시동디스크 부팅 불가 (이번 사건과 같은 상태).
- 지금 OS 에서 이미 "**T2 칩 상태값이 안 맞다(1)**" 메시지가 떴음 → 자동 업데이트도 같은 T2 상태 검사에서 거부되거나,
  설치되면 bridgeOS 업그레이드로 상태를 잃을 수 있다. **성공해도 이득 없고, 실패하면 성공 상태를 잃는다.**
- 메이저(Tahoe 26)만이 아니라 **15.7.x 포인트 업데이트도** bridgeOS 동반 가능성 → 같은 위험.
- macOS 업데이트는 시스템 스냅샷(Sealed)도 건드린다.

**끄는 법**
- 시스템 설정 → 일반 → 소프트웨어 업데이트 → 자동 업데이트 → **모두 끄기**
- (터미널) `sudo softwareupdate --schedule off`  (자동 확인 끔)
- 필요하면: `defaults read com.apple.SoftwareUpdate` 로 상태 확인

**Tahoe 를 해보려면** 자동 업데이트로 하지 말고, 계획대로 **새 APFS 볼륨 + 전체 installer** 로만 (`TAHOE_NEW_VOLUME_HANDOFF.md`).
