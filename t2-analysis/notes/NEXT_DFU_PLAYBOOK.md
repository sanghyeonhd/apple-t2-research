# NEXT DFU PLAYBOOK (2026-12-22)

## 0. 준비물
- `t2-analysis/ramdisk/ramdisk_patched.lzma` (57019B; dyld JB_TWEAKLOADER_PATH=/cores/a, /a=patch_anchor2.dylib)
- `t2-analysis/build/patch_anchor2.dylib` (앵커6 factory + 앵커7 UCRT root 패치, 8648B)
- Pongo: `checkm8-oss/04-checkra1n-pongoos/hanakim3945__dtre_hax/build/Pongo.bin` (Method1 autopatch)
- `checkm9/.venv/bin/python`, gaster runner `../gaster-build/run_gaster.py`

## 1. DFU 진입 (사용자) → 부팅
```
cd checkm9
GASTER_TIMEOUT=900 .venv/bin/python -u ../gaster-build/run_gaster.py \
   ../bin/palera1n-macos-x86_64 -k <Pongo.bin> -r ../t2-analysis/ramdisk/ramdisk_patched.lzma -f -v
```
(또는 `-P` Pongo shell 모드. `-r` override 로 커스텀 ramdisk 전달)

## 2. SSH 확인
```
bash /tmp/t2ssh.exp   (spawn ssh -p 2222 root@127.0.0.1, pw alpine)
```
- iproxy 2222:44
- 확인: `/private/var/tmp/patch_log.txt` 존재 → dylib 로드 확인
  (내용: "loaded progname=..." / "slide=... addr=... PATCHED")

## 3. UIK 공개키 획득 (핵심)
- `cat <system container>/Library/uik/uik.pem`  ← `_copy_uik_path` = group container systemgroup.com.apple.mobileactivationd + Library/uik
  → scp 로 가져오기
- 파일이 없으면: small tool로 `_libaks_system_key_get_public(2,2,&out)` 시도 (인자 (2,2)!)
- UIK pubkey = EC P-256 (65-byte uncompressed point, 0x41)

## 4. UIK 로 UCRT leaf 재발급
```
cd t2-analysis
../checkm9/.venv/bin/python - <<'PY'
from cryptography import x509
from cryptography.hazmat.primitives import serialization
c = x509.load_pem_x509_certificate(open('uik.pem','rb').read())
open('certs/uik_pub.pem','wb').write(c.public_key().public_bytes(
    serialization.Encoding.PEM, serialization.PublicFormat.SubjectPublicKeyInfo))
PY
# build_leaf.py 의 uik_pub_path 로 전달 (또는 __main__ 수정)
../checkm9/.venv/bin/python scripts/build_leaf.py   # uik_pub_path 인자 필요
cat certs/ucrt_leaf.pem certs/intermediate.pem > certs/ucrt.pem
```

## 5. 배치
```
<system container>/Library/activation_records/ucrt.pem   ← ucrt.pem (leaf+intermediate 2 cert)
```
- system container = `/private/var/containers/Data/System/72F873A0-2A10-4F1F-8993-EE9D56392B14`
  (확인: `ls /private/var/containers/Data/System/`)
- scp: `T2SRC=... T2DST=... bash /tmp/scp_t2_up.exp`

## 6. 재시작 + 검증
- mobileactivationd 재시작 (launchctl / kill)
- 로그에서 "Successfully validated production UCRT" 확인
- data_ark: ActivationState=Activated, BrickState=false, FactoryUCRTForbidden=true,
  SoftwareUpdateUCRTForbidden=true

## 7. 만약 실패하면
- 오류 문자열 확인: "Failed to verify UCRT" / "InvalidSerial" / "UCRT public key does not match UIK public key" 등
- OID 구조가 nested 형식이 아닐 경우 → flat (tag→value) 변형 시도
- anchor patch 주소 확인: 0x100042e08 (factory), 0x100043650 (UCRT root)
