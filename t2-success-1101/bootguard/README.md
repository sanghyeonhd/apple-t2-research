# t2bootguard — DFU 없이 부팅 항목 자동 복구 (macOS LaunchDaemon)

## 아이디어
Sequoia 15.7.4 로 **부팅이 되면** launchd(root) 가 매 부팅 + 5분마다 아래를 확인하고,
성공값이 아닐 경우에 성공값(15.7.4, Preboot 503E75A5 / 13A0423D)으로 되돌린다.
→ Tahoe 시도 등으로 efi-boot-device/Boot0080 이 바뀌어도 다음 Sequoia 부팅에서 자동 원복.

## 설치 (Sequoia 에서)
```bash
sudo bash install.sh
sudo bash /usr/local/etc/t2bootguard/bootguard.sh --check   # 지금 상태 검사 (고치지 않음)
sudo cat /var/log/t2bootguard.log
```

## 파일
- bootguard.sh — 검사/복구 (--check 로 검사만)
- efi_boot_device.txt (446B) · efi_boot_device_data.txt (622B %-문자열) · boot0080.esc (852 %-문자열)
- com.t2.bootguard.plist — LaunchDaemon (RunAtLoad + StartInterval 300)
- install.sh

## 한계
- **macOS 가 부팅조차 못 하고 복구모드로 가면 이 daemon 은 안 돈다** → 그 경우는 아직 DFU 필요.
- macOS `nvram` 이 `GUID:Boot0080` 접두 이름을 받는지는 미검증 → 로그에 FAILED 로 남으면 그 사본은 못 고침.
  (그때는 `bless --setBoot --volume /` 로 재시도 / DFU 로 A5CE…:Boot0080 복원)
- **Revive/재설치 후에는 UUID 가 바뀔 수 있음** → golden 값 재생성 필요 (이 파일은 이번 15.7.4 상태 전용).
- boot-args (bridgeOS store, amfi 3종) 는 macOS 쪽에서 안 보이는 store → 이 스크립트로는 복구 대상 아님 (Revive 후 수동 설정했음).

## ⚠ Astra(2026-12-29) 권고: 이 단계에서 설치 비권장
- Boot0080 검사가 %-escape 때문에 항상 불일치로 오판하던 버그 → `%10%5b%12%0e` 로 수정함.
- 보안 설정(StartupManagerPolicy/AppleSecureBootPolicy) 쓰기 제거.
- 그래도 macOS 부팅 실패(복구모드) 시 작동 불가. 설치 전`--check`로 먼저 확인.
