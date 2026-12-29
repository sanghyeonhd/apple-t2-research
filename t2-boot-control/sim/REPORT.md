# 시뮬레이션 테스트 결과 — "지금 설정한 성공 방식" (2026-12-25 23:0x KST)

## 대상: 21:24 에 실기에 적용한 상태
- data_ark.plist: Activated / BrickState=false, chflags uchg
- activation_records/ucrt.pem (1613B, OID .10.2 = 0 → Unlocked), ucrt+dir chflags uchg
- mobileactivationd: enabled, /cores/a 없음 (normal boot)
- UIK: 11:51 handle_deactivate 로 bump 된 상태 (UCRT 와 mismatch)

## 결과 (t2act_sim.py)

| 케이스 | getActivationState | UCRTActivationLockState | deviceIsActivated | deviceIsActivationLocked | 판정 |
|---|---|---|---|---|---|
| **현재 설정** | Unactivated | UCRTUnavailable | False | False | **NOT ACTIVATED → "Mac 활성화"** |
| daemon disabled (12/24 레시피) | XPC 에러 | n/a | None | None | Failed to create activation request |
| uchg 없이 | Unactivated | UCRTUnavailable | False | False | 실패 |
| ucrt 없음 (11:52) | Unactivated | UCRTUnavailable | False | False | 실패 |
| verify_ucrt OK (anchors+UIK) | Activated | Unlocked | True | False | **PASS** |

## 왜 현재 설정은 실패하는가

1. mobileactivationd 가 시작하면 `performMigration` → `dealwith_activation` 이
   UCRT 검증을 시도한다. normal boot 에서는 (a) anchor patch dylib (/cores/a) 없음,
   (b) UIK 가 11:51 에 bump 되어 UCRT 의 UIK pubkey 와 mismatch → `verify_ucrt` 실패.
2. 실패 → `handle_deactivate(param,1)` → **in-memory data_ark store 를 먼저 Unactivated 로 설정**.
   `uchg` 는 disk write 만 막을 뿐 in-memory 값은 그대로 Unactivated.
3. `getActivationStateWithCompletionBlock` 은 in-memory store 를 읽어 "Unactivated" 반환.
4. KeyRecoveryAssistant 의 `deviceIsActivatedWithError` = (state == Activated) → **false**.
   `deviceIsActivationLockedWithError` = (UCRT state == Locked) → false (UCRTUnavailable).
   → "Activate Mac" flow.
5. `copyUCRTActivationLockStateMacOS` 는 state != Activated 이면 UCRT 를 읽지도 않고
   "UCRTUnavailable" 을 반환 → 우리 ucrt 복원/uchg 는 이 단계에서 의미 없음.

## PASS 로 가는 유일한 길 (모델 기준)

- **verify_ucrt 가 성공**해야 한다: anchors patched + UIK 와 UCRT pubkey 일치.
  - 현재 UIK 는 bump 되었으므로, 그 UIK 에 맞는 새 UCRT 를 만들어야 함
    (anchor 개인키로 서명 = 램디스크 부팅에서 가능).
  - 또는 hactivation (should_hactivate=1) 경로.
- 또는 daemon 의 `dealwith_activation` 실패 후 in-memory state 를 Activated 로 남기는
  별도 방법이 필요 (현재 발견되지 않음).

## VM 실험 (별도)

- macOS 15.8.5 Sequoia BaseSystem VM (QEMU/HVF 10.0.12, OpenCore 1.0.8)
- /tmp/probe: MAEGetActivationStateMacOSWithError → nil, err -3 "Not supported on this device."
  (hasBridgeOS=false because VM has no T2).
  MAEActivationIsSupportedMacOS → true.
- hasBridgeOS (x86 mobileactivationd 0x100034cbd) = multiverse_platform_get_type()==0x20000.
  다음: 이 함수/브리지 응답을 패치해 실기 상태(Activated+Unlocked 등)를 VM 에서 재현.
- VM root 는 `mount -uw /` 로 rw 가능(확인). 저용량 경고(85MB 여유) 발생함.
