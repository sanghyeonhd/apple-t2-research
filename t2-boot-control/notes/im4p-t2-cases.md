# IM4P 서명/패치 — T2(iBridge / MacBookPro16,1) 동일 기종 사례 조사 (2026-12-25)

## 1. HoolockLinux docs — T2 Linux/m1n1 부팅 (iBoot method / pongoOS method)

* https://github.com/HoolockLinux/docs (tutorials/SETUP_pongoOS.md, tutorials/SETUP_iBoot.md)
* 핵심: "iBEC is unused on A10, A10X, **T2** and A11" — T2 는 iBEC 없음, **iBSS 만 패치**.
* 절차 (iBoot method):
  1. DFU (05ac:1227) → checkm8 (gaster) pwn → "Now you can boot untrusted images".
  2. IPSW 에서 iBSS.j152f.RELEASE.im4p + DeviceTree.j152fap.im4p 받음.
  3. (암호화면 gaster decrypt_kbag 로 IV/key → img4 -k 로 decrypt; **우리 iBSS 는 비암호화**)
  4. `iBoot64Patcher iBSS.bin iBSS_patched.bin` — **sigcheck / image4 validate callback 패치**.
     (별도 fork: hBootPatcher — patch_sigcheck, patch_ret0 등)
  5. IMG4 로 wrap (IM4M 은 TSS 개인화; T2 는 모델별 sign) → irecovery -f 로 DFU 업로드
  6. RestoreKernelCache / m1n1 Mach-O (fake restore kernelcache) → bootx.
* iBoot method: m1n1 을 "fake restore kernel cache" 로 넣어 restore 처럼 부팅 (인터넷 필요).
* pongoOS method: pongoOS + m1n1 payload (Pongo.bin), `palera1n -lp -k Pongo.bin`.
* T2 kernelcache: (AsahiLinux/m1n1 PR #425 "Add support for booting on T8012 (T2) SoC").
* palera1n: T2 bridgeOS 5.0+ 지원, "SSH root volume access" 만 — normal boot 시 원래 OS 부팅은
  아님(우리 실험도 동일). 체크m8 T2 fork = h0m3us3r (theapplewiki T8012).

## 2. iPhone 사례 (A11+) — badapple boot.md / h4ck.kr vphone

* badapple https://forgejo.toe.quest/kiki/badapple `docs/boot.md`:
  - `image4_validate_property_callback` (0x2bf20) 을 찾아 `pacibsp` 로 walk back →
    `mov w0,#0; ret` 로 패치 (iBoot 는 `retab` 사용: `ret` 아님 주의).
  - **manifest 는 여전히 필요**: A11+ 는 ECID 개인화 → 개인화 IM4M. `0x8015.im4m` 은 filler.
  - 실험표: verdict branch 만 패치 → crash / callback 패치 + borrowed IM4M → "image not valid" /
    callback 패치 + borrowed + fix → 부팅.
  - `pacibsp` … `autibsp` (ARM64e PAC). 코드패치 시 그대로 둬야.
* h4ck.kr (vphone, iPhone17,3): IM4P → RAW 패치 → pyimg4 로 다시 IM4P (PAYP tail 보존) +
  `pyimg4 img4 create -p x.im4p -o x.img4 -m dev.im4m` (dev IM4M from TSS shsh).
  iBSS/iBEC/LLB: `image4_validate_property_callback` nop+mov x0,#0.
  TXM: trustcache 검증 패치. kernelcache: SSV 검증 함수들 nop (`_apfs_vfsop_mount`,
  `_authapfs_seal_is_broken`, `_bsd_init` …). 이미지 다시 IM4P → IMG4 → irecovery -f → bootx.
* vma2pwn (nick-botticelli) — VM 기반 실험.

## 3. 우리 기종에 대응하는 사실들

* iBSS.j152f.RELEASE.im4p: 1,240,244 B, desc iBoot-13822.120.5, LZFSE(comp 2), **비암호화** (keybag 0).
  → 복호화 필요 없음. `pyimg4 im4p` 로 풀어 바로 패치 가능.
* iBoot.j152f.RELEASE.im4p (all_flash) 1,518,712B decompressed — 같은 iBoot-13822.120.5 계열 설명.
* TSS 개인화 manifest 는 우리 ECID 0001293234028026 에 대해 가능 (idevicerestore 로 11.0.1 signed 복원 성공).
* T2 부트 방식: DFU → checkm8 → (PongoOS or our palera1n ramdisk) → …
  * 우리는 palera1n/ramdisk(SSH) 를 띄우는데 성공함.
  * "보통 부팅"(x86 macOS) 으로 넘어가는 것이 계속 지구본으로 떨어짐.

## 4. 그래서 다음 실험 (T2 IM4P patch)

1. iBSS.j152f (비암호화) → pyimg4 로 extract → iBoot64Patcher (또는 Ghidra 로 locate)
   image4_validate_property_callback 패치 → IM4P 재포장 → IM4M(shsh) 와 IMG4 → DFU 업로드
   (irecovery). 성공하면 pwned DFU 이후 무서명 iBoot 로드 가능.
2. kernelcache (ibridge2p) 패치본을 개인화 IM4M(같은 ECID) 로 감싸 부팅 (fake restore kernelcache).
   SSV/정책/검증 관련 함수를 nop 또는 return 0.
3. patched kernelcache 로 부팅하면서 (a) boot target 결정 완화 / (b) AppleSecureBootPolicy 처리...
   → 글 목표: "외부 부팅을 막는 요소"를 펌웨어 단계에서 제거.
4. T2 는 PR #1158: OpenCore 를 부팅할 때는 EFI 옆에 BridgeVersion.bin 필요 (SEP keystore gating).
