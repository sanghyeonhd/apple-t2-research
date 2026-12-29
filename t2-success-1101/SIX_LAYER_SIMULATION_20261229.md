# 6층 방어 시뮬레이션 (2026-12-29 · T2 완화 포함)

기반: Layer1(업데이트 차단)·Layer2(bootguard) 완료 → L3 OpenCore NVRAM write + BootProtect → L4 RefindPlus sync_trust → L5 미디어 → L6 DFU.

## A. 재확인한 것 (desk-sim, host 15인치)
- bootguard 시뮬레이션: 성공상태 → check OK / Tahoe 값 → MISMATCH → 복구 → OK (이전 결과 유지)
- golden 디코드: efi-boot-device 446문자 → **444B**, efi-boot-device-data 622문자 → **276B**, Boot0080 → **284B**
  — 파일들과 전부 일치 ✓
- **OpenCore `NVRAM → Add` 용 plist 생성** (`/tmp/sim_opencore_nvram_add.plist`, 2,664B, **plutil OK**):
  - 7C436110…: efi-boot-device (data 444B) · efi-boot-device-data (data 276B)
  - 8BE4DF61…: Boot0080 (284B) · BootOrder (2B 0x8000)
  - A5CE328C…: Boot0080 (284B)
  - roundtrip: base64 decode → **canonical %-escape == golden 문자열** (dev/data/b80 모두 True) ✓
  → i.e. OC가 이 data 를 쓰면 `nvram -p` 는 golden 문자열과 같아진다 (시뮬레이션).

## B. 시나리오 시뮬레이션 (상태 기계; 실기 검증 아님)

| 단계 | 상태 | 다음 부팅 동작 | 기대 |
|---|---|---|---|
| S0 | 성공 상태 (golden) | BootProtect → OC → (Add 씀: 동일값) → Sequoia | OS 정상 |
| S1 | Tahoe 시도 (Option→EFI Boot→OC→Macintosh Tahoe) | Tahoe 부팅 실패(→복구/꺼짐) | — |
| S2 | nvram boot entry 가 Tahoe/깨짐 | 재부팅 → BootProtect(9696) → OC → NVRAM Add 로 golden 복원 → Sequoia | ✅ 자동 복귀 |
| S3 | S2에서 OC 자체가 안 뜸(OC 깨짐) | Option → EFI Boot → **RefindPlus** → macOS (sync_trust verify) → native reboot → Sequoia | ✅ (L4) |
| S4 | S2·S3 다 실패 | Option → USB Sequoia 설치/클론 | 재설치(Erase 아님) |
| S5 | 위 다 실패·USB 없음 | DFU → gaster → SSH → nvram 복원 | 성공값 복원 |

전제 조건: L3·L4 를 쓰려면 **AppleSecureBootPolicy 0x00 ("보안 없음")** + 외부 부팅 허용 (L3 에서 변경, 변경 전 %01/%03 기록).
- L3 가 매 부팅 OC 경유 → "3rd-party 로 인한 T2 Chain-of-Trust" 문제 가능 → L4 sync_trust 가 그 우회.
- *L3·L4·OpenCore 의 실제 거동은 시뮬레이션 불가 — 실기 시험 필요.*

## C. 아직 시뮬레이션으로 확정 못한 것
- OpenCore NVRAM Add 가 T2 펌웨어에서 실제로 eating 되는지, BootProtect(Boot9696) 가 Apple boot order 와 어떻게 상호작용하는지
- BootProtect 로 매 부팅 OC 경유할 때 성능/안정성
- RefindPlus sync_trust (native reboot 경로) 실제 동작
- "보안 없음" 으로 바꾼 뒤 bootguard 정책 검사가 없어도 되는지 (현재 bootguard 는 정책 검사 없음 → 무관)
