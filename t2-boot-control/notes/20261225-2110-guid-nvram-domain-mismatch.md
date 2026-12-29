# 2026-12-25 21:05 KST — efi-boot-device 실패 → 원인 후보: StartupManagerPolicy 가 다른 NVRAM 도메인에 있었음

## 사실
- t2_ioreg.txt (20:47 현재값) 의 EFI Variables dict:
  - `5EEB160F-45FB-4CE9-B4E3-610359ABF6F8:StartupManagerPolicy` Data=<00>  ← Mac NVRAM (firmware 가 읽는 값)
  - `94B73556-2197-4702-82A8-3E1337DAFBFB:AppleSecureBootPolicy` Data=<02>
  - `94B73556-...:AppleSecureBootUefiPolicy` Data=<02>
- 반면 `nvram -p` (bridgeOS 자체 NVRAM) 의 `StartupManagerPolicy` = %03 (다른 저장소!)
- ⇒ 지금까지 `nvram StartupManagerPolicy=%03` 로 설정한 것은 bridgeOS-own NVRAM (firmware 가 안 읽음).
  Mac NVRAM (nvram -m) 에는 GUID-qualified 로 써야 함:
    nvram -m "5EEB160F-45FB-4CE9-B4E3-610359ABF6F8:StartupManagerPolicy=%03"
    nvram -m "94B73556-2197-4702-82A8-3E1337DAFBFB:AppleSecureBootPolicy=%00"
  → 참고 repo cnwc/t2-macos-recovery docs/03-nvram-boot-policy.md (같은 증상/같은 실수).
- efi-boot-device / efi-boot-device-data 는 nvram -m (unqualified) 로 넣음 → 7C436110 GUID 로 저장 (repo 도 같음).
  지금 20:5x 에 넣은 값은 reboot 후에도 남아있을 것 (확인 필요).
- 부팅 결과: 지구본 (Sequoia installer 로 안 감). StartupManagerPolicy 가 00 이었으니 당연히 외부부팅 불가.

## 다음 (DFU 재진입 후)
1. ioreg 로 현 GUID-qualified 정책값 재확인.
2. nvram -m "5EEB160F-...:StartupManagerPolicy=%03"; nvram -m "94B73556-...:AppleSecureBootPolicy=%00"
   (+ `-s` sync). AppleSecureBootUefiPolicy 는 %02 유지.
3. ioreg 로 반영 확인 (Data=<03>, <00>).
4. efi-boot-device/-data 여전히 존재하는지 확인; 없으면 다시 set (Sequoia volume).
5. reboot → Install macOS Sequoia 로 부팅되는지.
