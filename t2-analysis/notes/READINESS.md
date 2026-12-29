# DFU 직전 READINESS CHECK (2026-12-22)

## 상태
- 타깃: iBridge2,14 J152fAP, bridgeOS 11.0 24P6005, ECID 0001293234028026, serial C02CF0NRMD6W
- 현재 0x8600. 사용자가 DFU 진입 예정.

## 검증된 산출물
| 파일 | 크기 | 확인 |
|---|---|---|
| ramdisk/ramdisk_patched.lzma | 57019 | lzma→2MB; JB_TWEAKLOADER_PATH=/cores/a; /a sha=b4db413c… |
| build/patch_anchor2.dylib | 8648 | 앵커6 0x100042e08 (2085) + 앵커7 0x100043650 (736) |
| certs/anchor_root.pem | 607 | 앵커7 슬롯에 들어감 (736) |
| certs/intermediate.pem | 615 | anchor_root 서명 |
| certs/ucrt_leaf.pem | 924 | OU=ucrt Leaf Certificate, KeyUsage, OID 10.1/8.7 |
| certs/ucrt.pem | 1539 | leaf+intermediate (placeholder UIK!) |

## DFU 세션 순서 (권장)
```
cd /Users/deniallee/Desktop/apple-t2-research/checkm9
GASTER_TIMEOUT=900 .venv/bin/python -u ../gaster-build/run_gaster.py \
  ../bin/palera1n-macos-x86_64 \
  -r ../t2-analysis/ramdisk/ramdisk_patched.lzma -f -v
```
※ **-k Pongo 는 넣지 말 것** (Method 1 Pongo 는 hactivation 용; 이전 기록상 그 부팅은 SSH 없음).
  default Pongo + -f → 이전에 SSH 성공(root/alpine via iproxy 2222→44).
※ 굳이 hactivation 이 필요하면 별도로 -k checkm8-oss/04-checkra1n-pongoos/hanakim3945__dtre_hax/build/Pongo.bin
  (iFPGA_XGSC0 / debug-enabled autopatch) 을 쓰지만, UCRT 경로는 hactivation 없이 성립하므로 불필요.

## 부팅 후
1. iproxy 2222:44; bash /tmp/t2ssh.exp (alpine)
2. patch_log 확인: /private/var/tmp/patch_log.txt ("PATCHED")
3. UIK: find / -name uik.pem → 그 파일을 scp 로
   (예: /private/var/containers/Shared/SystemGroup/<uuid>/Library/uik/uik.pem)
4. make_uik_pub.py uik.pem uik_pub.pem
5. build_leaf.py uik_pub.pem → ucrt_leaf.pem; cat leaf+intermediate > ucrt.pem
6. system container 72F873A0-2A10-4F1F-8993-EE9D56392B14 의 Library/activation_records/ucrt.pem 로 scp
7. mobileactivationd 재시작 (kill → launchd respawn) → 로그: "Successfully validated production UCRT"
8. 성공: ActivationState=Activated, BrickState=false
   실패: 로그 문자열에 맞춰 대응 (InvalidSerial → OID 10.1; UCRT public key → UIK mismatch 등)

## 확인한 흐름 (중요)
- dealwith_activation: UCRT 검증이 **먼저**; 실패 시에만 _use_hactivation() 폴백 (line 13313~13340)
- _verify_ucrt: leaf(cert[0]) + intermediate(cert[1] 또는 내장 9) → pubkey size 0x41 → _copyRootCertificate(7)
- _evaluateUCRTTrustWithCerts → leaf+intermediate+root concat → CTEvaluateUcrtTestRoot(rootKeyData=root pubkey)
- _storeUCRT: UCRT pubkey == UIK pubkey (AKS get_public(2,2))
