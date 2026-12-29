# 2026-12-25 21:20 KST — "Mac 활성화" 의 정체: UCRT 확장 OID 1.2.840.113635.100.10.2 (ActivationLockState)

## 새로 디컴파일한 것 (MobileActivationMacOS, ghidra-mam, logs/ghidra-mam-decomp-lock.log)
- KeyRecoveryAssistant.app (BaseSystem CDIS) imports:
  MAEGetActivationStateMacOSWithError, MAEGetUCRTActivationLockStateMacOSWithError,
  kMAActivationStateActivated, kMAUCRTActivationLocked
- macOS MobileActivationMacOS:
  getUCRTActivationLockState: → block_invoke_2: response dict key kMAActivationLockState (NSString).
- bridgeOS mobileactivationd `copyUCRTActivationLockStateMacOS` (0x100028df4):
  * data_ark ActivationState != Activated → {ActivationLockState = "UCRTUnavailable"}
  * Activated → _copyUCRT() → _lockcrypto_query_certificate_properties(cert, OID 1.2.840.113635.100.10.2)
      → 1개 값 NSNumber bool:
         0 → kMAUCRTActivationUnlocked ; !=0 → kMAUCRTActivationLocked
  * 따라서 UCRT cert 의 OID ...10.2 값이 ActivationLock 상태를 결정.
- 우리 ucrt.pem (1613B, 20:51 백업) 의 확장: 
    1.2.840.113635.100.10.2 = OCTET STRING : 30 03 02 01 00 = SEQUENCE { INTEGER 0 }
    → **unlocked (0)** 이다!
- 그런데 11:51 unpatched daemon kickstart 때 handle_deactivate 가 `Library/activation_records` 를
  삭제했고 (11:58 `ls $CC/Library` 에 activation_records 없음), 그 뒤 ucrt.pem 을 **복원하지 않았다**.
  → 그 뒤 부팅에서 ActivationState=Activated 라도 _copyUCRT 가 실패(파일 없음) →
    ActivationLockState=UCRTUnavailable → "Mac 활성화" 화면(활성화 잠금) 이 뜬 것.

## 다음 실험 (DFU → gaster → SSH)
1. `$CC/Library/activation_records/ucrt.pem` 복원 (호스트 /tmp/t2_state_20261225_2052/ucrt.pem, 1613B)
2. `chflags uchg` on ucrt.pem **그리고 activation_records 디렉토리** (dir 을 uchg 로 하면 delete_an_item 실패)
   - 그래야 daemon 의 dealwith_activation 실패 → handle_deactivate 가 ucrt 를 못 지움.
3. (data_ark.plist 는 이미 uchg, Activated 유지)
4. reboot → internet recovery → "Mac 활성화" 가 다시 나오는지 / 통과하는지 확인.
   기대: Activated + UCRT(unlocked) → ActivationLockState=Unlocked → "activate locked" 아님
        → 남은 건 deviceIsActivated (MAEGetActivationStateMacOS) = Activated 여야 함.
