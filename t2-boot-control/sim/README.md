# sim/ — T2 activation 흐름 로컬 시뮬레이터 (2026-12-25)

하드웨어 리부트 없이 상태 전이를 미리 돌려보기 위한 오프라인 모델.

## 파일

- `t2act_sim.py` — 시뮬레이터 (Python 3, `cryptography` 필요 → checkm9 venv 사용)
- `snapshots/20261225_2052/` — 마지막 상태 스냅샷 (`data_ark.plist`, `ucrt.pem`, `disabled.plist`)

```
cd t2-boot-control/sim
/Users/deniallee/Desktop/apple-t2-research/checkm9/.venv/bin/python t2act_sim.py
```

## 모델이 하는 일

decompiled bridgeOS 11.0.1 `mobileactivationd` / macOS 14-15 `KeyRecoveryAssistant`
의 로직을 그대로 옮긴 상태 전이:

| 단계 | 함수 | 주소 |
|---|---|---|
| 시작시 검증 | `dealwith_activation` | 0x100017864 |
| 실패시 리셋 | `handle_deactivate` | 0x100018b5c |
| 활성 상태 질의 | `getActivationStateWithCompletionBlock` | 0x100026590 |
| UCRT 락 상태 질의 | `copyUCRTActivationLockStateMacOS` | 0x100028df4 |
| UI: deviceIsActivated | `-[KRADefaultActivationProvider deviceIsActivatedWithError:]` | 0x10002b9d1 |
| UI: deviceIsActivationLocked | `...deviceIsActivationLockedWithError:` | 0x10002ba1a |

핵심 사실 (디컴파일 확인):
- `copyUCRTActivationLockStateMacOS`: ActivationState != Activated → `"UCRTUnavailable"`.
  Activated 이면 UCRT 의 확장 OID **1.2.840.113635.100.10.2** 를 읽어
  0 → `kMAUCRTActivationUnlocked`, !=0 → `kMAUCRTActivationLocked`.
  우리 ucrt.pem 은 `30 03 02 01 00` (INTEGER 0) → **Unlocked**.
- `deviceIsActivatedWithError` = (`MAEGetActivationStateMacOSWithError` == "Activated").
- `deviceIsActivationLockedWithError` = (`MAEGetUCRTActivationLockStateMacOSWithError` == Locked).
- `handle_deactivate` 는 in-memory data_ark store 를 **먼저** Unactivated 로 바꾸고 디스크에도 쓴다.
  → `uchg` 로 디스크 쓰기를 막아도 **같은 부팅의 질의는 in-memory 값을 본다** (= Unactivated).

## 시나리오 결과 (요약)

- S1 11:19 — 패치된 daemon (anchors patch + UIK match) → Activated + Unlocked → PASS
- S2 11:51 — 패치 없는 daemon (uchg 없음) → Unactivated/Unavailable 로 리셋
- S3 11:52 — uchg(data_ark) + ucrt 삭제 → 질의는 Unactivated
- **S4 21:24 — ucrt 복원 + ucrt/디렉토리 uchg + data_ark uchg**
  → 검증 실패(UIK mismatch) → in-memory Unactivated → `deviceIsActivated=False` → 여전히 막힘
- S6 — daemon disabled + Activated → createActivationInfo XPC 실패 ("Failed to create activation request")
- S7 — verify OK 인 경우만 PASS

## 결론 (모델 기준)

Activation UI 를 건너뛰려면 **질의 시점의 ActivationState 가 Activated** 여야 한다.
우리가 uchg 로 지킨 것은 *디스크* 값인데, daemon 은 시작시 검증 실패 후
**메모리 store 를 Unactivated 로 되돌린다**. 그래서 ucrt 복원만으로는 부족하다.

Activated 로 질의되게 하는 방법 후보 (미검증):
1. `verify_ucrt` 를 실제 통과: anchors 패치(램디스크 dylib) + UIK pubkey 일치 필요.
   UIK 는 11:51 `handle_deactivate` 에서 bump 되었으므로 그 UIK 에 맞는 UCRT 가 필요
   (UCRT 재서명 = anchor 개인키 필요 → 램디스크 부팅에서 가능).
2. hactivation (`_use_hactivation()` → should_hactivate): internal_build/os_variant 필요.
3. daemon 시작 검증을 건너뛰게 하는 상태 (예: DataMigrationCompleted 조작? 미확인).
4. macOS 측 프로세스를 패치해 ActivationState 질의 결과를 무시하게.
