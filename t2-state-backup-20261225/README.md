# T2 (iBridge2,14 / J152fAP) 상태 백업 + 롤백 절차 — 2026-12-25 10:37 KST

시리얼 변경(T2 SN-Changer) 시도 **전** 현재 상태를 저장한 것.

## 기기 식별 (원래 값 — 시리얼 변경 후 되돌릴 값)

| 항목 | 값 |
|---|---|
| Model | iBridge2,14 / J152fAP (MacBookPro16,1) |
| ECID | 0x0001293234028026 (326770574393382) |
| UDID (UniqueDeviceID) | 00008012-0001293234028026 |
| Serial | **C02CF0NRMD6W** |
| BoardID | 0x3a (58) |
| ChipID | 0x8012 (32786) |
| bridgeOS | 11.0 (24P6005) · BridgeVersion 24.16.6005.0.0,0 |
| Host macOS | 15.7.4 (24G517) |

## 현재 상태 (백업 시점)

- data_ark: **Activated** / BrickState 0 / BuildVersion 24P6005 / ProductVersion 11.0 /
  uuidString **3C03A41E-5BF2-4619-BDCA-5796461B8842** (hactivationEnabled 키 없음)
  (container: `/private/var/containers/Data/System/B22417E8-F984-4FE8-9D51-F3E2A6F81177/Library/internal/data_ark.plist`)
- `activation_records/ucrt.pem`: **1617 B** (UDID 00008012-0001293234028026 로 재서명한 UCrt leaf)
- `mobileactivationd`: **disabled** (`/private/var/db/com.apple.xpc.launchd/disabled.plist`, 237 B)
- nvram: `target-mode=1` 포함 (nvram.txt 참조). auto-boot true, bootdelay 0, boot-args(빈값),
  obliteration, backlight-nits, battery-health, rtc-offset 등.

### 백업 파일
- `data_ark.plist` (361 B, bplist)
- `ucrt.pem` (1617 B) — 이게 UDID-fixed ucrt
- `disabled.plist` (237 B)
- `nvram.txt` — `nvram -p` 원문

⚠ 백업 파일들은 그대로 환원하는 용도가 아니라 **기록**. 실제 복원은 아래 절차로 한다.

## 롤백 절차 (검증됨: 2026-12-24 22:44 에 11.0 erase 복원 성공)

### A. bridgeOS 11.0 으로 되돌리기 (데이터 초기화)
1. DFU 진입 (USB 0x1227)
2. `cd /Users/deniallee/Desktop/apple-t2-research/t2-analysis-84/fw`
   `/tmp/idevicerestore/src/idevicerestore --variant "Customer Erase Install (IPSW)" iBridge_11.0_24P6005_Restore.ipsw`
   → "Restore Finished / DONE" (ECID 일치, 24P6005, signed)
   (참고: 11.0.1 IPSW 도 있음 `iBridge_11.0.1_24P6010_Restore.ipsw`. 10.6 이하 구버전은 전부 TSS 94 = 복원 불가.)

### B. erase 직후 상태 (재현 시작점)
- 새 컨테이너가 생김 · data_ark = Unactivated · activation_records 없음 · disabled 없음
- nvram: boot-args/auto-boot/bootdelay/obliteration/backlight-nits/battery-health/rtc-offset
- /cores/a = 51136 B final patch dylib (ramdisk_patched.dmg)

### C. 11.0 에서 Activated 상태 만들기 (우리 레시피)
1. DFU + `gaster` ramdisk 부팅:
   `cd /Users/deniallee/Desktop/apple-t2-research/checkm9 && GASTER_TIMEOUT=900 .venv/bin/python -u ../gaster-build/run_gaster.py ../bin/palera1n-macos-x86_64 -r ../t2-analysis/ramdisk/ramdisk_patched.dmg -f -v`
   → USB 0x8600 → SSH root@127.0.0.1:2222 (alpine) (iproxy 2222 44)
2. 컨테이너의 `Library/activation_records/ucrt.pem` 에 **이 백업의 ucrt.pem (1617)** 배치:
   `mkdir -p <컨테이너>/Library/activation_records` + hex 로 쓰기
3. `launchctl kickstart -k system/com.apple.mobileactivationd`
   → 로그 `/private/var/mobile/Library/Logs/mobileactivationd/mobileactivationd.log.0`
     에 "Successfully validated production UCRT" / "Activation State: Activated"
   (final patch dylib 이 /cores/a 로 로드되어 anchor 패치를 해 준 상태여야 함)
4. `launchctl disable system/com.apple.mobileactivationd`  → disabled
5. `reboot` (SSH)
→ 이 상태(Activated + disabled)가 재부팅/인터넷복구를 거쳐도 유지됨 (2026-12-25 확인)

### D. 시리얼 원복
- 시리얼 변경 도구로 **C02CF0NRMD6W** 를 다시 써넣는다 (`setsn C02CF0NRMD6W`).
- 그 후 위 A–C 절차로 상태 복원.

## 자산 위치
- IPSW: `/Users/deniallee/Desktop/apple-t2-research/t2-analysis-84/fw/`
  - iBridge_11.0_24P6005_Restore.ipsw (742,648,126 B)
  - iBridge_11.0.1_24P6010_Restore.ipsw (742,591,465 B)
- ucrt_fix.pem: `/tmp/ucrt_fix.pem` (백업 폴더 ucrt.pem 과 동일 1617 B)
- final patch dylib: ramdisk_patched.dmg 안의 `/a` (51136 B) — `/tmp/final_patch_dmg.dylib` 사본
- ret1 dylib: `/Users/deniallee/Desktop/apple-t2-research/t2-analysis-84/ret1_110.dylib` (50728 B)
- gaster 빌드: `../gaster-build/run_gaster.py`, palera1n `../bin/palera1n-macos-x86_64`
- SSH expect: `/tmp/t2ssh.exp` (root@127.0.0.1:2222, pw alpine)
