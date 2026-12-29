# Activation flow + Image4 (IM4P) signing — analysis targets (2026-12-25)

User request: "Apple 통신이 중간에 막혀 'Failed to …' 활성화 화면을 못 넘겼다.
IM4P 형식 서명 방법도 디컴파일로 분석해, Apple 과 통신한 것처럼 만들어 서명 후
단계를 넘어가는 방법을 확인하라."

## What we know about the activation screen

* Message observed on the macOS Setup Assistant screen (macOS volume era):
  **"Failed to create activation request"** (400 hits in the transcript),
  sometimes "Failed to create activation certificate".
  Sources: macOS UI (Setup Assistant / "Mac 활성화"), not a bridgeOS log line.
* Apple's flow: the OS asks Apple's activation server for an activation record/certificate.
  If that check-in cannot complete -> the message above and the setup pauses.
* What already worked once (successful period, before the erase):
  - We patched mobileactivationd (bridgeOS, **userland**) so that UCRT validation
    returns success:
      * ret1_110.dylib (50728 B) — patches at 0x1000077d4 (valid_ucrt_and_uik)
        and 0x100004e80 (verify_ucrt) to `mov w0,#1; ret`
      * anchor patches (anchor6/anchor7/length) — 0x100042e08 fdrcert0.pem,
        0x100043650 anchor_root.pem, 0x100043934 len 608
      * the 1613-byte ucrt.pem (leaf; UDID 00000001-... in the reference file) was
        placed in <container>/Library/activation_records/ucrt.pem
    -> log: "dealwith_activation: Successfully validated production UCRT." ->
       data_ark -ActivationState = Activated
    -> launchctl disable system/com.apple.mobileactivationd -> reboot
    -> macOS booted (2026-12-24 11:48) and later (12/23 02:39, bridgeOS 8.4)
       using the "final patch" dylib + bridgeprobe trigger instead of kickstart.
  - After the erase (11.0.1) the same recipe again gives Activated but boot falls to
    the globe — so the UCRT/activation state is NOT the missing factor now.
* UCRT leaf builder: `t2-analysis/scripts/build_leaf_d1fix.py` (ASN.1/OID, SHA384,
  uik_pub_v3.pem signing); decompiled mobileactivationd: `t2-analysis/decomp/mobileactivationd_110.c`
  (1.8 MB) / `.json`.
* Activation-lock account: iCloud Find My record (other Apple ID, masked on screen).
  Not the same as UCRT.

## Image4 (IM4P) signing — what to look at

* Firmware containers: IM4P (payload) → IMG4 (with manifest) ; verified by iBoot
  ("Image4" / `img4_verify`). Signature is Apple's — no private key available.
* Prior attempts to fake the Apple recovery chunklist (CNKL) were rejected
  (-3002F) even with AppleSecureBootPolicy=00 -> chunklist verification is separate.
* Interesting strings found in `kernelcache.release.ibridge2p.dec`:
  - "AppleSecureBoot 'dmsb' tag found in MacEFI.img4"
  - "efi-boot-args" / "%s - boot-args does not contain efi-boot-args"
* To analyse (Ghidra):
  1. the Apple Secure Boot / Image4 verification path in the ibridge2p kernelcache
     (whatever function references AppleSecureBootPolicy, "dmsb", img4 tags),
  2. whether there is a "no security" branch where a signed/unsigned image can pass
     with AppleSecureBootPolicy=0 (like the chunklist test showed NOT to hold),
  3. the activation request path: where mobileactivationd builds/sends the request
     (search strings in mobileactivationd_110.c for "activation" "request" "certificate"),
  4. the UCRT validation code (`verify_ucrt`, `valid_ucrt_and_uik`) to see whether
     one can create a valid signature without an Apple signature.

## Notes

* "Apple 처럼 통신" would require the private keys / TLS session — normally impossible.
  The realistic route remains the in-process patch (dylib injection via /cores/a is
  known to work in the palera1n ramdisk boot), not forging Apple signatures.
* The IM4P / Image4 signature is checked by iBoot BEFORE the kernel runs. Patching the
  verifier in iBoot is a firmware modification task (PongoOS/checkm8 level).
  On this device checkm8 (DFU) is available (palera1n ramdisk boots).

## 19:5x KST 추가

* mobileactivationd_110.c (bridgeOS decomp) 에 "activation request" 문자열 없음.
* macOS XPC request names visible: CreateActivationInfoRequest,
  HandleActivationInfoWithSessionRequest, DeactivateRequest, GetActivationStateRequest,
  ... and handler objc_stub::createActivationInfoMacOS_withCompletionBlock_.
  ("Failed to create activation request" itself is a localized string -> not found in binary.)
* "StartupManager" string in dyld_shared_cache_arm64.03 context: it is a nvram *domain* name list
  (AppleOS / Apple / MemoryConfig / SecureBoot / StartupManager / TRBSecure / EFIISD) — part of an
  NVRAM variable utility, NOT the Startup Manager UI.
* SlingShot strings (FvAppSlingShot / recovery-boot-mode) xrefs are data pointers only.
* iBoot.j152f.dec / MacEFI payload have no "startup" strings.
