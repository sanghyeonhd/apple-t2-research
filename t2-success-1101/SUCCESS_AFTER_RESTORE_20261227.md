# 2차 성공 — 대상디스크 복원 후 "시동디스크 부팅" 성공 (2026-12-27 17:49 KST)

1차 성공(TDM, 14:21)→ TDM 으로 대상디스크 복원 → 이후 시동디스크 부팅이 막혔던 것을 뚫은 기록.

## 성공 순간
- DFU 들어가려고 전원 ON → **비프음** → **시동디스크 부팅 성공** (macOS 15.7.4, deniallee@Denialui-MacBookPro-2)
- 직전까지: 복구모드 / "Mac 활성화" / "Failed to create activation request" / kernel panic / mobileactivationd CODESIGNING 크래시

## 성공 시점 설정 (macOS 에서 dump)

### nvram (macOS `nvram -p` 요약)
- `StartupManagerPolicy %03`  · `StartupManagerManagedPolicy %00` · `AppleSecureBootPolicy %01`
  (bridgeOS 에서 `nvram -m` 으로 GUID-접두 이름으로 설정: `5eeb160f-45fb-4ce9-b4e3-610359abf6f8:` / `94b73556-2197-4702-82a8-3e1337dafbfb:`)
- `BootOrder 8000`
- `Boot0080` (284B): EFI_LOAD_OPTION — `01000000 14010000 …`  경로 `\13A0423D-5B2C-459D-9D97-8523E8987593\System\Library\CoreServices\boot.efi`
  (옛 성공기 hex 의 Preboot GUID 078FD16F→503E75A5, 경로 BD729B74→13A0423D 로 치환한 것)
- `efi-boot-device` / `efi-boot-device-data`:
  IOMatch IOMedia UUID `503E75A5-27AF-4B00-A774-655278EBD743`, BLLastBSDName `disk3s3`,
  Path `\13A0423D-5B2C-459D-9D97-8523E8987593\System\Library\CoreServices\boot.efi`
- `boot-args` = **bridgeOS nvram 에 amfi 3종** (`amfi_get_out_of_my_way=1 amfi_allow_any_signature=1 cs_enforcement_disable=1`) — macOS `nvram -p` 엔 안 보임 (store 차이)
- `SystemStartupMute %00`  (음소거 아님)
- 기타: prev-lang:kbd ko:252, gpu-policy %01, bluetooth…, HW_BOOT_DATA 등

### 상태
- data_ark **Activated** · mobileactivationd **enabled** · 패치 스냅샷 (영구화) · ucrt 1613
- `bless --info /`: Blessed System File =
  `/System/Volumes/Preboot/13A0423D-5B2C-459D-9D97-8523E8987593/System/Library/CoreServices/boot.efi`
  (blessed volume /dev/disk1s1 = APFS System(sealed) snapshot)

## 성공 직전까지의 핵심 이벤트
- "대상디스크 복원" 이후, mobileactivationd 가 `SIGKILL CODESIGNING Invalid Page`
  (`/private/var/mobile/Library/Logs/CrashReporter/mobileactivationd-2026-12-27-*.ips`)
  → "Failed to create activation request"
- UEFI Variables 에 Boot0080(284B·300B) + BootOrder=8000 존재 확인(ioreg),
  Boot0080 을 **현재 Preboot UUID** (503E75A5… / 13A0423D…) 로 치환해 `nvram -m` 으로 기록
- AMFI boot-args 3종 설정 (`amfi_get_out_of_my_way=1 amfi_allow_any_signature=1 cs_enforcement_disable=1`) — **성공 상태에도 있음 (bridgeOS nvram)**
  → 그 부팅에서 재차 crash(08:41) → 이어서 DFU 램디스크 SSH(검사만) → 전원 ON → **비프음 + 시동디스크 부팅 성공**

## 성공 확정 후 dump (사용자 전달, 17:50 KST)
- `nvram -p` 전체 덤프: 사용자 전달 원문 (17:50 KST) — 주요 값은 위에 정리.
- `bless --info` : blessed system file 확인(위)
