# Ghidra 완료 후 조사 체크리스트 (kernelcache.release.ibridge2p.dec — iBridge2,14)

대상: `/Users/deniallee/Desktop/apple-t2-research/macefi/kernelcache.release.ibridge2p.dec`
(모델 iBridge2,14 / j152f — BuildManifest Identity ApBoardID 0x3A 기준)

Ghidra 완료 후 실행: 
```
~/Applications/ghidra_12.2_PUBLIC/support/analyzeHeadless \
  <项目>/T2Boot -process kernelcache... -noanalysis \
  -scriptPath .../ghidra-scripts -postScript FindPolicyRefs.java
```

## A. Boot policy (왜 외부부팅/TDM/Option 이 안되는가)

1. **StartupManagerPolicy** 를 참조하는 함수 → 디컴파일.
   - 이 값 00/01/02/03 의 의미를 코드에서 확인.
   - Option (Startup Manager) UI 를 여는 조건? StartupManagerManagedPolicy 와의 관계?
   - "Startup Manager" UI 가 보이는 조건은 '유효한 부팅 볼륨이 있어야 한다' 인지?
2. **AppleSecureBootPolicy / AppleSecureBootUefiPolicy / ...ManagedPolicy** 를 읽는 함수.
   - "dmsb" tag ("AppleSecureBoot 'dmsb' tag found in MacEFI.img4") 가 무엇인지.
   - AppleSecureBootPolicy=00 에서 무엇이 허용되는지 (코드에서 실제 분기).
3. **efi-boot-args** (3회) — "%s - boot-args does not contain efi-boot-args" 문맥.
   boot-args 와 efi-boot-args 의 상관.
4. **boot target 결정 로직**: "BootOrder"/"BootNext"/"Boot0080" 문자열은 kernelcache 에 없었음.
   → UEFI boot manager 는 어디에 있나 (iBoot? MacEFI?). kernelcache 에서 boot target 을 고르는
   변수/함수 탐색: "boot-device", "boot-path", "chosen", "boot device" 등.
5. **SlingShot / 인터넷 복구** 로 넘어가는 조건: "SlingShot", "osrecovery", "recovery-boot-mode",
   "-3002F", "2003F" 등의 문자열 xref → globe 로 떨어지는 분기.
6. **MacEFIManager / X86BootState** 관련: "X86BootState", "X86OSBooted", "X86SecBootState" —
   T2 가 x86 부팅을 시작하는 시점과 그 상태값.
7. erase 이후 사라진 것: Boot0080/BootOrder (UEFI 변수) 는 kernelcache 가 아니라 EFI boot manager
   쪽. → Boot0080 를 `nvram -m` 로 만들어보는 실험 (ioreg Variables 에 반영되는 것은 확인됨).
   (값 형식은 erase 전 Boot0080 dump 284B 참고 — ACPI/PCI/NVMe/HD()/media file path.)

## B. 성공 사례와의 대조 (성공한 500GB / MacBookPro15,1 성공기)

성공 때(12/23 8.4, 12/24 11.0) 와 지금의 차이는 "macOS 볼륨/ Boot0080 이 있었다" 로 보이며,
성공기와 달리 erase 후에는 그 boot entry 가 없다.
- 성공기에는 BootOrder/Boot0080 (Preboot 의 boot.efi) 가 있었고, Option TDM 도 됨.
- 지금 있으면 좋을 것: 외장 EFI 의 OpenCore 를 Boot0080 로 올리기.
→ kernelcache 에서 "boot entry"/"bless" 관련 처리 (blessed volume?) 있는지.

## C. Activation / Apple 통신

1. "Failed to create activation request" / "activation certificate" 는 macOS UI (Setup Assistant).
   mobileactivationd (bridgeOS) 쪽의 실제 요청 경로:
   `t2-analysis/decomp/mobileactivationd_110.c` 에서 "activation request", "certificate",
   "apple", "server", "URL" 문자열/함수 찾기.
2. 우리가 성공했던 UCRT 확인 (verify_ucrt / valid_ucrt_and_uik) → `Activated` 까지는 갔지만
   macOS "활성화" 창은 통과 못 함 → 이 두 개는 별개 상태.
   성공 시의 UCRT leaf (1613 B) 은 "we forged" — 그럼에도 macOS 부팅 성공했었음.
   ⇒ 왜 지금은 그 상태로도 활성화 화면을 못 넘는가: macOS 쪽 활성화(계정 lock) 와
   bridgeOS data_ark ActivationState 의 관계를 코드로 확인.
3. Apple 통신을 "흉내" 낼 수 있는가: TLS 서버 인증서가 필요 (fingerprint pinning?). 확인.
   → 실질적으로는 불가능할 가능성이 큼. 대신 in-process patch (dylib) 가 성공했음.

## D. Image4 검증 (IM4P / IMG4)

1. kernelcache 안에서 Image4/IMG4 검증 코드 찾기: "IMG4", "IM4P", "im4m", "IM4M",
   "img4_verify", "verify_image4", "ESEC", "EPRO", "ApSecurityMode".
2. "AppleSecureBootFailureReason"/"KernelFailureReason" 설정하는 곳.
3. AppleSecureBootPolicy=0 에서 검증이 실제로 생략되는지.
4. IM4M(shsh) 로 재서명(pyimg4 img4 create) + `image4_validate_property_callback` 패치 가능성
   (h4ck.kr 글 방법 — notes/image4-signing-h4ckkr.md).
5. BridgeVersion.bin / MacBoot dmsb tag (BridgePatcher PR #1158) — OpenCore 부팅 시 SEP keystore
   gate.

## E. 이전 checkm8 앱 디컴파일(full-decomp) 에서

* `c/MAIN.c` 에 `apiRequestActivation:` / `apiRequestActivation:post:` (ObjC thunk) — checkm8.info
  서버 라이선스 활성화로 보임 (Apple 활성화 서버 아님).
* 디컴파일 문자열에 Apple activation 서버 URL 없음 (apple.com DTD, openssl/curl 홈페이지뿐).
* 즉 Apple 통신 코드는 이 앱에 없음 → mobileactivationd / bridgeOS 쪽 (t2-analysis/decomp) 에서 찾아야.
