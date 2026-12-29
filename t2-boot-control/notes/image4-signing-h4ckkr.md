# IM4P / Image4 서명 — h4ck.kr 글에서 얻은 방법론

출처: https://h4ck.kr/?p=4101 — "최근 공개된 PCC 펌웨어의 VPHONE600AP 컴포넌트를 이용하여 가상 아이폰 환경 구축해보기" (하얀정령, 2026-03-02)
참고 프로젝트: wh1te4ever/super-tart-vphone-writeup, nick-botticelli/vma2pwn, pyimg4, img4tool.

## 핵심: Apple 서명을 "위조"하지 않는다

1. **IM4M (개인화 manifest) 은 Apple TSS 에서 받는다** — `idevicerestore -t` 로 shsh blob 을 받고
   `pyimg4 im4m extract -i shsh/....shsh -o vphone.im4m`.
   IM4M 은 ECID 에 개인화된 Apple 서명이 들어있다 (우리도 TSS 로 11.0.1 복원 가능했음 → 이 경로 사용 가능).
2. **IM4P → RAW 로 풀고 원하는 곳을 패치** (pyimg4 / img4).
3. **다시 IM4P 로 포장** (`pyimg4 im4p create ... --lzfse`), PAYP 구조(있으면) 복원.
4. **IMG4 로 조립**: `pyimg4 img4 create -p patched.im4p -o out.img4 -m vphone.im4m`
   (M=개인화 manifest, T=component tag e.g. rkrn, rdsk, ibss, ibec, illb, trxm).
   주의: IM4M 의 digest 는 애초에 **패치 전 원본** 기준이라 patched 본문과 불일치 →
5. **검증기 패치가 필요**: `image4_validate_property_callback` 을 `nop; mov x0,#0`
   (iBSS 0x9D10: 0xd503201f nop, 0x9D14: 0xd2800000 mov x0,#0) — 이후 패치된 컴포넌트가 로드된다.
   같은 방식으로 iBEC / LLB / TXM(kernelcache 의 trustcache 검증) 도 패치.
6. 부팅 시 불필요한 검증도 커널에서 패치: SSV 검증 (`_apfs_vfsop_mount`, `_authapfs_seal_is_broken`,
   `_bsd_init` 의 "rootvp not authenticated"), AMFI/TXM 등.
7. 커스텀 이미지 로드: DFU 에서 irecovery 로 iBSS/iBEC/… 업로드/실행 → `bootx`.
   (`irecovery -f file.img4`, `irecovery -c bootx`)
8. SSH ramdisk 이후 rootfs 수정을 위해 snapshot 이름변경(snaputil) 등.

## 우리 상황에의 적용 가능성 (T2, iBridge2,14, bridgeOS 11.0.1)

* IM4P 컨테이너: bridgeOS IPSW 안의 iBoot/iBEC/iBSS/kernelcache 모두 IM4P (LZFSE).
  우리가 이미 pyimg4 로 추출/압축해제했다.
* T2 DFU 에는 `irecovery` 로 임의 IMG4 를 올리는 일반 T2 경로가 없다 (우리는 palera1n/checkm8
  부트로더로 RAM 디스크를 띄운다). checkm8 이므로 PongoOS 로 우회 여지가 있음.
* TSS 개인화 manifest: idevicerestore 로 11.0.1 이 signed (TSS 94 아님) — 받을 수 있음.
* 패치 대상 후보: iBoot (부팅 정책 / Image4 검증), kernelcache (정책 코드),
  MacEFI (x86 UEFI, x86 메모리에서 검증).
* 이 경로로 "외부 부팅 제한"을 푼다면: kernelcache 의 정책 코드를 패치해 특정 NVRAM 조건을
  무시하게 하거나, Image4 검증 함수를 무력화해 수정된 kernelcache 를 로드.

## 사용한 도구

```
pyimg4 im4p extract -i X.im4p -o raw
pyimg4 im4p create -i raw -o X.im4p -f krnl --lzfse      # PAYP tail 보존 필요
pyimg4 img4 create -p X.im4p -o X.img4 -m dev.im4m
pyimg4 im4m extract -i shsh.file -o dev.im4m
img4tool -c X.im4p -t ibss raw
```

## T2 관련 참고

* BridgePatcher PR #1158: T2 에서 OpenCore 같은 서드파티 EFI 를 부팅하려면 그 EFI 바이너리 옆에
  `BridgeVersion.bin` (15.16.0.0) 이 있어야 하고, Apple UEFI MacBoot (`#[MB:C]`) 가
  이를 commit 하지 않으면 SEP keystore 엔드포인트가 gated 상태로 남는다 (BridgeOSBootSessionUUID 새로
  생길 때 특히). — OpenCore 를 T2 에서 부팅할 때 필요한 추가 조치.
* 이전 조사: chunklist 서명 검증은 AppleSecureBootPolicy=00 에서도 거부됨 (-3002F).
