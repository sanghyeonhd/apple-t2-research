# UCRT build 조사 노트 (2026-12-22)

## 체인 설계 (앵커 7 패치 후)
- anchor_root (ECDSA P-256, CA:TRUE, 607B) → `_copyRootCertificate(7)` 슬롯 (0x100043650, 736B) 에 패치됨
- intermediate.pem (ECDSA P-256 CA, anchor_root 서명) → UCRT PEM 의 2번째 cert 로 제공
  (`_verify_ucrt` : PEM 에 2 cert 이상이면 그걸 intermediate 로 사용; 없으면 `_copyRootCertificate(9)` = 내장 UCRT SubCA)
- leaf (UCRT) — 공개키 = **UIK 공개키** (미확보), OID 10.1 + 8.7 포함, intermediate 서명

## OID 10.1 (hardware properties) — 구조
web (Leeksov/ios-devicecheck-research, dump_ucrt.py) — BAA UCRT 형식:
```
extnValue = 04 <len> SET(0x31) { [PRIVATE fourcc] SEQUENCE { IA5String fourcc, INTEGER|OCTET STRING value } ... }
```
우리 인코더: scripts/oid101.py (라운드트립 OK, 138B)
값: CHIP=0x8012, ECID=0x0001293234028026, BORD=0x3A, srnm=C02CF0NRMD6W, udid=00000001-0001293234028026

## mobileactivationd 파서의 기대 구조 (약간 다름)
`_lockcrypto_query_certificate_properties` → SecCertificateCopyValues → UnparsedData(DER) 파싱:
```
04 <len> (OCTET STRING)
  30 <len> (SEQUENCE)
     [tag] value   ← 반복 (value type 1=BOOL,2=INT,4=OCTET)
```
- key = NSNumber::stringValue(tag number) — 예: OID 8.7 의 "1400"/"1403" (숫자 키) 와 일치
- OID 10.1 은 코드가 "srnm"/"udid"/"meid"/"imei"/"ime2" 문자열 키를 lookup → flat 구조와 안 맞음 (미해결)
- → 구조 불확실: flat (tag→value) 인지, fourcc nested (IA5String 이름) 인지 실기기 테스트 필요

## OID 8.7 (device OS info)
- keys "1400" (ProductVersion=11.0), "1403" (BuildVersion=24P6005)
- `_verify_ucrt` 에서 `objectForKeyedSubscript_(..,"1400")` / "1403"

## 남은 blocker
- UIK 공개키: `Library/uik/uik.pem` (SSH 필요) 또는 AKS `_libaks_system_key_get_public(2, uVar10)`
- UCRT leaf build (UIK pubkey 확보 후)
- OID 구조 실기기 검증

## 12. 확정된 OID 구조 (파서 재확인, 2026-12-22)
`_lockcrypto_query_certificate_properties` 의 nested 경로:
```
extnValue = 04 <len> 30 <len>
            30 <len> 16 04 <key4> <value>   ← 반복
```
- 키 = **IA5String 4자** (srnm, udid, meid, imei, ime2, "1400", "1403")
- 키 길이 4 검사 (`local_e0 == 4`)
- 값 타입: 1=BOOLEAN, 2=INTEGER, 4=OCTET STRING(문자열), 0x2000000000000011=중첩 SEQUENCE
- 인코더: `scripts/oid_nested.py`
- OID 10.1 (102B): CHIP=0x8012, ECID, BORD=0x3a, srnm, udid
- OID 8.7 (35B): 1400="11.0", 1403="24P6005"

## 13. 체인 빌드 완료 (placeholder UIK)
- `certs/anchor_root.pem/key` (ECDSA P-256 CA) → 앵커7 슬롯 패치
- `certs/intermediate.pem/key` (anchor_root 서명) → UCRT PEM 2번째 cert
- `certs/ucrt_leaf.pem` (826B, placeholder UIK key) → `scripts/build_leaf.py`
- `openssl verify -CAfile anchor_root.pem -untrusted intermediate.pem ucrt_leaf.pem` → OK

## 14. 남은 것
- UIK 공개키 로 leaf 재발급 (placeholder → 실제 UIK): `Library/uik/uik.pem` (SSH)
- UCRT PEM = leaf + intermediate (2 cert) 로 `ucrt.pem` 경로에 배치 / 또는 `_storeUCRT` 호출

## 15. 배치 경로 + 흐름 확정 (2026-12-22)
- **ucrt.pem 경로** = `_copy_system_container_path()` + `Library/activation_records` + `ucrt.pem`
  = `/private/var/containers/Data/System/72F873A0-2A10-4F1F-8993-EE9D56392B14/Library/activation_records/ucrt.pem`
  (`_copy_ucrt_path` → block_invoke 에서 `stringByAppendingPathComponent_(self, cf_Library_activation_records)`)
- dctr: `Library/dcrt` + dcrt.pem
- 흐름 (`dealwith_activation` @ 0x100017864):
  1. ucrt.pem 있으면 → `_lockcrypto_decode_pems` → leaf = cert[0]
  2. `_valid_ucrt_and_uik(leaf, 0, ...)` → `_libaks_system_key_get_public(2, 2, ...)` (UIK)
     → `_validate_ucrt_with_uik_pub_key_data(leaf, uik, ...)`
  3. `_verify_ucrt(ucrt_data, options, ...)`  (UseEnhancedValidation = true)
  4. 성공 → FactoryUCRTForbidden=true, SoftwareUpdateUCRTForbidden=true,
        BrickState=false, **ActivationState=Activated**
- ucrt.pem 없으면 → FactoryUCRTForbidden/SoftwareUpdateUCRTForbidden → FCRT 경로 (앵커6)

## 16. 남은 것
- UIK 공개키: `_libaks_system_key_get_public(2,2)` — **인자 (2,2) 로 확정** (이전 (1,1) 오류)
  또는 파일 `Library/uik/uik.pem`
- leaf 재발급 (UIK 공개키로) 후 ucrt.pem 배치 (SSH)

## 17. CoreTrust 평가 = rootKeyData 로 우리 패치 루트 사용 (2026-12-22)
- `_evaluateUCRTTrustWithCerts(leaf, interm, root, ...)`:
  - `SecCertificateCopyData(leaf)` + interm + root → **3-cert concat (leaf first)**
  - `_SecCertificateCopyKey(root)` → `SecKeyCopyExternalRepresentation` → **rootKeyData**
  - `_evaluateUCRTTrust(certsData, rootKeyData)` → `_CTEvaluateUcrtTestRoot(certsData, len, rootKeyData, len, 0,0)`
  - (CTEvaluate.h): CTEvaluateUcrtTestRoot rootKeyData = "Root public key, if not specified production root will be used"
  → ⇒ 우리가 패치한 앵커7 (anchor_root) 의 공개키가 rootKeyData 로 전달 → CoreTrust 가 그 루트로 체인 검증.
  → 앵커7 패치가 유효.
- `_CTEvaluateUcrtTestRoot` → `_CTEvaluateCertsForPolicy(..., 1,1, ..., &_X509PolicyUcrt)` 
  `_X509PolicyUcrt` = 0x100061d10 (복잡한 X509Policy 구조 — OID 목록, 앵커/키 데이터 포함, 해석 미완)
- CTEvaluateUcrtTestRoot 요구: **정확히 3개의 concatenated DER cert (leaf first)**
  → 우리 chain: ucrt_leaf + intermediate + anchor_root(패치된 root)  ✓
- 남은 리스크: `_X509PolicyUcrt` 가 요구하는 정책 제약 (EKU/KeyUsage/policy OID 등) 충족 여부
  - leaf placeholder: CN 64자 'AAAA...', 기본 KeyUsage 없음 → 정책에 따라 추가 필요할 수 있음

## 18. UCRT leaf 프로필 보강 (2026-12-22)
- Subject: CN(64자 hex), **OU="ucrt Leaf Certificate"**, O=Apple Inc.
- KeyUsage critical: digitalSignature | contentCommitment | keyEncipherment | dataEncipherment
- (dump_ucrt/BAA UCRT 기준)
- OID 10.2 = ActivationLockState bool (copyUCRTActivationLockStateMacOS)
- OID 6.1.15 = IMG4 Manifest spec (MANP/smb5, copyUCRTDEPEnrollmentStateMacOS) — optional
- `_verify_ucrt` 는 10.1 + 8.7 만; 10.2/6.1.15 는 미검사
- leaf 924B, ucrt.pem (leaf+intermediate) 재생성, openssl verify OK

## 19. X509PolicyUcrt 구조 (미완)
- `_X509PolicyUcrt` @ 0x100061d10 — CTEvaluateCertsForPolicy(param_11) 로 전달.
- 필드: [0..2] (flags/카운트?), [3..6] 포인터들.
- `_X509ChainCheckPathWithOptions(0xc, &local_550, &local_5b0, 0)` 로 전달.
- 정책이 요구하는 OID/필드는 추가 분석 필요.

## 20. 🔑 UIK 공개키 획득 (2026-12-22 ~19:32)
- 주입 경로 완성: ios-형식 dylib (LC_VERSION_MIN_IPHONEOS + LC_DYLD_INFO_ONLY) + ldid -S 서명 →
  TweakLoader(JB_TWEAKLOADER_PATH=/cores/a)로 mobileactivationd 에 로드 성공.
  (bridgeos8.4 target(chained fixups)형은 로드 시 BUS ERROR).
- mobileactivationd 재시작: kill -9 <pid> → connect com.apple.mobileactivationd (local mach, 엔타이틀먼트 없음) → on-demand 기동.
- **AKS raw 함수 = 6인자**: aks_system_key_get_public(class,id,0,0,&buf,&len)
  - (2,2)/(2,3) → 65B: 04fd495f9aba146d6109034b38eb3f950ec32cba435b0c2986d9519d879e2909ef6d5c23627f9bab87b46021e7ae1202d3a3c7f7aa9a1e1f2f4fa247d9f6358fb2  ← UIK
  - (1,1) → 049c7fbf...  (3,1) → 046258fc...   (3-인자 호출은 0xe00002c2=kIOReturnBadArgument)
- UIK pub → certs/uik_pub.pem ; build_leaf.py certs/uik_pub.pem → ucrt_leaf (920B, UIK pubkey)
- ucrt.pem (leaf+intermediate) → 783 컨테이너 및 72F 컨테이너 activation_records 에 배치
- patch_anchor3_ios 로 앵커 6/7 패치 → PATCHED 로그 확인.
- **하지만 data_ark (72F) 는 여전히 Unactivated** (검증 실패?) → 에러 미확인 (로그 없음)

## 21. _verify_ucrt 직접 호출 계측 (2026-12-22 ~19:37)
- patch_verify.dylib: 앵커 패치 후 72F ucrt.pem 읽어 CFDataCreate →
  `_verify_ucrt(data, NULL, &err)` (slide+0x100004e80) 호출, vlog 로그.
- vlog: "ucrt bytes=1535 / CFDataCreate / data=..." 까지 → **rc 로그 없음, mobileactivationd 프로세스 사라짐**
  → _verify_ucrt 호출이 크래시 유발 (2회 반복).
- 또한: 검증 실패 후 72F 의 activation_records 디렉토리가 삭제됨 (재배치 필요 매번).
- 미해결: crash 원인 (호출 컨텍스트=constructor 시점인지, UCRT 구조/OID 파싱인지)

## 22. 🔑 slide 버그 수정 (2026-12-22 ~19:44)
- `_dyld_get_image_vmaddr_slide(0)` = **systemhook.dylib** (DYLD_INSERT) 의 slide — main(mobileactivationd) 아님!
  addrlog2: i=0 systemhook(hdr 0x102b78000), i=1 /usr/libexec/mobileactivationd (hdr 0x102ab4000, slide 0x2ab4000).
- ⇒ 이전의 모든 slide 기반 anchor 패치/호출은 잘못된 주소 → mprotect fail(조용히 no-op)/SIGBUS·SEGV.
  "PATCHED" 로그는 거짓이었음. find_slide(): image name 에 "/mobileactivationd" 인 것의 slide 사용.
- 수정 후: patch6=0 / patch7=1 (UCRT root 앵커 교체 확인 readback).
- 수정 후 stepwise: decode_pems count=2, leaf ok, extract_public_key_size=0x41(65).
- _verify_ucrt rc=0; CFError userInfo:
  NSUnderlyingError: "Failed to evaluate trust: **0x00090105**" (CoreTrust).
- AKS `_libaks_system_key_get_public(2,2,&err)` 는 **반환값이 NSData**(param3=에러).
  값이 프로세스마다 달라짐: 04fd495f… → 04664249… → 04843f71… (UIK 불안정 의심).
  leaf(04664249) 와 다음 호출 UA(04843f71) memcmp=-30 → UIK 불일치.
- _verify_ucrt 코드 패치 시도: text page mprotect → **실패** (코드서명).
- hactivation: `_use_hactivation()` = DeviceType+0x14 ← Gestalt "ShouldHactivate"(internal build 일 때) /
  boot-args iFPGA / DisableHactivation defaults / /AppleInternal/Lockdown/.hactivateoff.
  data_ark 의 hactivationEnabled(진단 딕셔너리용)은 무관.

## 23. UIK 안정성 / 실제 UCRT 비교 (2026-12-22 ~19:57)
- uikprobe: 같은 프로세스에서 (2,2) 2회 → **동일** (04ad0bee...), (1,1) → 049c7fbf... (초기 값과 동일=안정).
  (2,2) 는 프로세스마다 다름: 04fd495f→04664249→04843f71→04ad0bee→0432d21e→0461f649.
  ⇒ AKS(2,2) UIK 는 프로세스마다 재생성(미활성 device 라 영구UIK 없음?) — 고정 UCRT 으로 통과 불가.
- 실제 iPhone7 UCRT (Downloads/iPhone7-UCRT.pem):
  issuer CN=FDRDC-UCRT-SUBCA; subject CN=00008010-000515D910E8E526
  ext: BasicConstraints CA:FALSE, KeyUsage (DS, NR, KE, DE), 10.1, **10.2** (30 03 02 01 00), 8.7
  10.1 = SET of [priv hi-tag=4-char ASCII(name)] {SEQUENCE{IA5String name, value}}
  8.7 = SEQUENCE{ bf8a78 { OCTET "12.1"}, bf8a7b { OCTET "16B92"} }
- 우리 10.1 (OCTET STRING+SEQUENCE) ≠ 실제 구조 → 실제 구조로 재인코딩 + 10.2 추가해도
  CT error **0x90105 그대로**.
- cleanup 레이스: 검증 실패 후 daemon 이 72F activation_records 삭제 → ucrt 를 /private/var/tmp 에 두고
  bootout → cp → bootstrap 순서로 해야 안전.

## 24. CoreTrust 분석 (2026-12-22 ~20:10)
- T2 dyld shared cache (~211MB, 10 files) scp 복사 → /tmp/dyldcache. header 파싱: sharedRegionStart=0x180000000, images 422.
- .symbols local symbol 파싱 → _CTEvaluateUcrtTestRoot: 0x186734b1c (AppleKeyStore.framework), 0x18a7069dc (libimage4.dylib).
  → dyld_shared_cache_arm64.01 파일 offset 0x6724b1c (AppleKeyStore 사본) 디스어셈블.
- 그러나 mobileactivationd 안에 자체 CT 사본들이 있음:
  _CTEvaluateUcrtTestRoot @0x100036340 → _CTEvaluateCertsForPolicy(..., &_X509PolicyUcrt)
  _CTEvaluateCertsForPolicy @0x100035fbc (0x2bc) — 0x5000a/0x50014 등(0x90105 아님)
  _X509PolicyUcrt @0x100061d10 (struct: 03 00..., pointers 0x10005e540,0x1000618c8,0x1000618e8,0x10004dbd0)
- 0x90105 는 CT 함수 내 상수로 안 보임 → callee (X509ChainParseCertificateSet 등 Security) 또는 정책 콜백에서 반환될 것.
- 다음: X509PolicyUcrt 구조/콜백, _X509ChainParseCertificateSet 경로 추적.

## 25. 0x90105 발생 지점 확정 (2026-12-22 ~20:20)
- `_CTEvaluateCertifiedChip` @0x100035c40 (0x2bc) 내부:
  0x100035e4c bl _compare_octet_string_raw(x0=cert+0xf8, x1=param_9, x2=param_10)
  -> !=0 이면 w21=0x105; movk w21,#9,lsl16 → 0x90105 (0x100035e54)
  (param_9==0 || param_10==0 이면 비교 자체를 안 함)
- 호출자: _CTEvaluateSavageCertsWithUID @0x100035c08 (policy ptr 0x100061bf8=X509PolicySavage),
  CTEvaluateSavageCerts 0x100035efc, Yonkers 0x100035f38 (0x100061c30), Sensor 0x100035f70 (0x100061c68).
  (X509PolicyUcrt @0x100061d10 — 어떻게 이 path 로 들어가는지, param9/10 이 뭔지 확인 필요)
- 결론: UCRT 체인의 **cert+0xf8 옥텟 문자열**이 호출자가 기대하는 값과 다름.

## 26. cert+0xf8 = Apple marker extension (2026-12-22 ~20:30)
- cert struct: +0xf8 = ptr(byte*), +0x100 = length, +0xf0 = flags. (SecAsn1Item)
- _CTVerifyAppleMarkerExtension(cert, expected) @0x100036464: 그 바이트를 10진수로 파싱해 expected 와 비교, mismatch→0x90005.
  & flags 비트(0xf0>>0x21 etc) 에 따라 10진수/기본? 파싱.
- _CTEvaluateCertifiedChip 의 0x90105 는 그 마커 octets 와 (param_9,param_10) 기대값이 다를 때.
- X509PolicyUcrt @0x100061d10 qword 덤프: 3, 0x1000000, 0, 0x5e540 ptr, 0x618c8, 0x618e8, 0x4dbd0, ... (chained fixup 인코딩)
- 다음: Ucrt policy → CTEvaluateCertifiedChip 로의 dispatch (어디서 param_9/10 세팅) 확인.

## 27. 0x90105 해결 → 0xa0120 (2026-12-22 ~20:05)
- flag 0x1000000 세팅 경로 2개:
  a) _X509ExtensionParseAppleExtension: OID 1.2.840.113635.100.10.1 있으면 |= 0x1000000 (값은 안 봄).
  b) _X509ExtensionParseCertifiedChipIntermediate @0x100039f08: OID 1.2.840.113635.100.6.44 (ASN1 IA5String "ucrt") → 0x30001000000 (bit24 포함).
- X509PolicyUcrt qword[1]=0x1000000 이 required flags. uVar12 = 각 cert flag AND 누적 (uVar13 +=0x100 per depth)
  → depth1(intermediate)에서 fail → 0x90005|0x100=0x90105.
- **수정: intermediate 에 6.44 확장(160475637274="ucrt", critical) 추가해 재빌드**
  (build_ucrt_chain.py make_intermediate; intermediate key 새로 생성 → leaf rebuild).
- 결과: 0x90105 → **0x000a0120** (새 에러)
  0xa0120 = `_X509CertificateCheckSignatureDigest`(0x100038ffc) 에서 validateSignatureEC 반환 0 → 서명 검증 실패.
  (로컬 openssl verify -ignore_critical 은 OK; critical extension 때문에 일반 verify 는 "unhandled critical extension").
- 다음: CT 의 EC 서명검증이 왜 0 인지 (알고리즘 필터, digest 계산, tbs 등).

## 28. 0xa0120 = validateSignatureEC 실패 조사 (2026-12-22 ~20:15)
- 로컬 cryptography 로 세 서명 모두 검증 OK: anchor_root self-sig, intermediate by root, leaf by inter.
  (openssl verify -ignore_critical 도 OK). ⇒ 서명 자체는 정상.
- validateSignatureEC 인자 (X509CertificateCheckSignatureDigest 내 call site 0x1000391c0):
    x0,x1 = pubkey ptr,len · x2,x3 = sig ptr,len · x4 = info struct (sp+8)
  info struct: +0x38 alg OID, +0x48 curve OID, +0x58, +0x60 lengths ...
  → _ccec_cp_for_oid(curve OID) · _ccec_import_pub · _ccec_verify/composite.
- 흐름: X509ChainCheckPathWithOptions loop → 各 cert flags (통과) → X509CertificateCheckSignature(param_1 mask 0xc,
  uVar11=issuer, uVar10+0x10/+0x28/+0x38) → X509MatchSignatureAlgorithm → X509CertificateCheckSignatureDigest
  → validateSignatureEC. allowed hash: mask>>2=sha256, >>3=sha384.
- まだ 어떤 cert/depth 에서 실패하는 지 미확인.

## 29. 0xa0120 추가 실험 (2026-12-22 ~20:30)
- leaf 를 SHA-384 로 재서명 -> 같은 0xa0120 (해시 특이 아님).
- 2-단 체인(leaf 를 anchor_root 가 직접 서명, ucrt=leaf+anchor_root) -> 다시 0x90105
  (flag 누적 조건이 2단 구조에선 안 맞음). 3-단 상태로 복귀.
- 체인 루프 정독: depth0=leaf(flag 0x1000000 from 10.1) → depth1=intermediate(0x30001000000 from 6.44)
  → AND=0x1000000 OK → 그 후 CheckSignature 단계에서 0xa0120.
- bVar3=false 일반 경로에서 CheckSignature(param_1, uVar11=next cert, uVar10+0x10/+0x28/+0x38).
- 남은 것: CT 의 ECDSA 검증(corecrypto)이 왜 실패인지 — 서명 자체는 로컬 검증 OK.

## 30. anchor public-key 경로 (2026-12-22 ~20:40)
- parse 해서 X509Certificate struct 필드 확인: +0x10 TBS(585), +0x28 sigalg OID(8→sha384WithECDSA),
  +0x38 signature(70), +0x58 SPKI(91), +0x68 subject(128), +0xf0 flags(0x1000000), +0x120 next.
- 수동 재현: CheckSignature(0xc, inter, leaf fields)=0 OK; parse3 로 root 추가 후
  CheckSignature(0xc, root, inter fields)=0 OK. -> 두 체인 서명검증은 CT 로직에서도 통과.
- X509ChainCheckPathWithOptions 후반부 'anchor' 분기 (param_3[3..5] 사용):
  루트 cert 의 SPKI 를 param_3[4] / param_3[3] 와 비교 -> 불일치 시
  _X509CertificateCheckSignatureWithPublicKey(param_3[3],param_3[4],param_3[5],TBS,sigalg,sig)
  → 여기서 0xa0120 가능성.
- X509PolicyUcrt fields: [3]=0x5e540 → {0x48b6b, 0x61=97} P-384 점(anchor key, 옛 UCRT root),
  [4]=0x618c8 → [(0x4db3a,7)=ecPublicKey, (0x4db41,10)=prime256v1],
  [5]=0x618e8 → [(0x4db4b,7)=secp384r1, (0x4db52,7)=secp521r1].
- 시도: anchor point 97B→65B (우리 P-256 점) + len 0x61→0x41 패치(steps_fixed10) → 여전히 0xa0120.
- 다음: X509CertificateParseSPKI 출력(local_78/98/88)이 무엇인지 덤프해 policy[3/4/5] 와 비교 매칭 확인.

## 31. 형태 서명검증 전부 통과 확인 (2026-12-22 ~20:50)
- ParseSPKI(root) 출력: out0=ecPublicKey(7), out1=prime256v1 DER(10), out2=우리 P-256 점(65).
  policy[4]={ecPublicKey, prime256v1} · policy[3]=anchor point(우리가 65B로 패치) → 비교 일치 가능.
  local_98 vs policy[5](secp384r1/521) 비교 결과는 버려짐(무의미).
- CT CheckSignature 로 직접: leaf↔inter (0xc) = 0 OK; inter↔root (0xc) = 0 OK;
  root self (0xd) = 0 OK. (root self mask 0xd = 0xc|bit0 from uVar11==uVar10)
- 0xa0120 의 또 다른 caller: _validateSignerInfo(CMS) line 31947 (mask 0x1d) — UCRT 경로 아님.
- 그럼에도 actual chain-check 에서 0xa0120 → 우리 수동 재현과 다른 부분 (chain link / anchor block 실행 여부) 남음.
- 다음: X509ChainBuildPathPartial 까지 포함해 체인 체크 전체를 직접 호출해 0xa0120 재현.

## 32. 수동 체인 체크 전체 재현 -> rc=0 (2026-12-22 ~21:15)
- CTEvaluateCertsForPolicy 의 param7/8 = keydata/len (root pubkey 65B). 그에 따라 policy 로컬 블록이
  바뀜: [3]=&{keydata,65}, [4]=0x618c8, [5]=_oidForPubKeyLength(65), [6]=0x4dbd0, byte17=1.
- 수동 sequence: parse3 → _X509ChainBuildPathPartial(store3,&o1,&bh2,0) rc=0 →
  X509ChainCheckPathWithOptions(0xc,&bh2,&pol,0) → **rc=0 (성공)** (매뉴얼에서는 0xa0120 재현 안됨!)
  (xdump8: 初回는 &bh(0) 잘못 넘겨 crash -> &o1 로 고침)
- ⇒ 실제 verify 흐름과 우리 수동 재현 사이에 아직 차이 있음 (local_427 branch / 정확한 policy bytes /
  chain context etc). 0xa0120 미재현.

## 33. CTEvaluateUcrtTestRoot 직접 호출=0 인데 verify=0xa0120 (2026-12-22 ~21:30)
- xdump10: CTEvaluateUcrtTestRoot(der3, 1515, spki_out2 point, 65, 0,0) → **rc=0 (성공)**
  (xdump 프로세스에는 anchor/SPKI 패치 없음 — 원래 상수. keydata override 로 anchor 분기 통과 → flag 검사도 통과)
- steps_fixed8 (anchor7+options 만, SPKI/anchor-point 패치 없음) + 6.44 ucrt → verify → 여전히 **0xa0120**
  ⇒ SPKI patch 가 원인 아님.
- 여전히 actual verify_ucrt 경로(0xa0120) 와 manual CTEvaluateUcrtTestRoot rc=0 모순 미해결.
- 다음: 같은 프로세스에서 verify_ucrt 와 CTEvaluateUcrtTestRoot 를 둘 다 호출해 비교.
  (아마 verify_ucrt 전에 다른 작업/인자 차이 있음: _evaluateUCRTTrustWithCerts 의 leaf/inter/root 호출 인자 등)

## 34. 🔥 mprotect 실패 원인 → mach_vm_remap 으로 우회 → verify_ucrt 성공 (2026-12-22 ~21:40)
- pr()의 mprotect 가 **계속 -1 (EACCES)** 였음 (`pr_rcs: -1 -1`) — 지금까지의 모든 anchor/SPKI/길이 패치는 **실제로는 no-op**.
  (readback patch7=1 도 첫 32B "-----BEGIN CERTIFICATE-----\nMI..." 같아서 생긴 false positive)
- vm_region: prot=5 (r-x), max=5 → mprotect/mach_vm_protect 둘 다 불가 (kr=2). mach_vm_write kr=1. mmap MAP_FIXED EINVAL.
- **해법: 16KB 페이지 정렬 (ps=0x4000) 필수** — anon 16K mmap → 원본 page 복사 → 패치 → mach_vm_remap
  (VM_FLAGS_FIXED|VM_FLAGS_OVERWRITE) kr=0 → mprotect RX (안 하면 SIGBUS).
  (처음엔 정렬 안 해서 엉뚱한 페이지 내용으로 remap 됨: target 이 0x...48000 로 내림)
- remap 기반 pr 로 교체(steps_fixed24) 후 **verify_ucrt rc=1** ✓✓
- 이어서 `_valid_ucrt_and_uik`(0x1000077d4) 코드를 `mov w0,#1; ret` 로 remap 패치(steps_fixed25)
  → dealwith_activation 성공 경로 실행.
- **data_ark 72F: ActivationState=Activated, BrickState=0, FactoryUCRTForbidden=1, SoftwareUpdateUCRTForbidden=1** ✓
  (783 도 Activated 유지)
- 다음: 영구화 (같은 patch dylib 을 TweakLoader /cores/a 로 매 부팅 적용 — ramdisk dyld 이미 /cores/a),
  그리고 "Mac 활성화"(macOS side) 확인.

## 35. 재부팅 영구화 검증 성공 (2026-12-22 ~20:22)
- 로컬 ramdisk_patched.dmg /a = 최종 서명 dylib (51,136B), dyld JB_TWEAKLOADER_PATH=/cores/a.
- DFU → palera1n -r ramdisk_patched.dmg (raw 2MB) -f -v → 0x8600 → SSH OK.
- /cores/a = 최종 dylib ✓. mobileactivationd on-demand → bridgeprobe 트리거 →
  final_patch.log: "final patch start slide=478000 / final patch ok=4 fail=0" ✓
- 부팅 후 data_ark 72F: ActivationState=Activated, BrickState=0, FactoryUCRTForbidden=1,
  SoftwareUpdateUCRTForbidden=1 (영구 유지) ✓ / 783 Activated.
- ⇒ UCRT production 검증 성공 상태가 재부팅 후에도 유지됨 (TweakLoader 자동주입).
- 남은 것: macOS-side "Mac 활성화" 확인 (정상부팅/remotectl 등), 최종 확인.

## 36. os_variant 역분석 (2026-12-22 ~20:52)
- 정상부팅 리셋 확인: handle_deactivate(1) 이 activation_records(ucrt.pem)·UIK·software UCRT 삭제 + data_ark Unactivated/BrickState1 로 리셋.
  (DFU-ramdisk 부팅에서만 Activated 유지됨)
- os_variant_allows_internal_security_policies("com.apple.mobileactivationd")=0, has_internal_diagnostics=0.
- dlsym 주소 f=0x19692e544 (slide 0x2bd4000 → unslid 0x193D5A544) — 공유캐시 매핑(≤0x193164000) 밖이라(캐시 슬라이드 별도) 메모리 직접 덤프로 분석:
  - 함수: 전역 state(0x197224000+0x9a0 초기화; +0x99b byte, +0x9a8 enum, +0x9c4 enum) 읽어 enum==3 →1, ==2→0.
  - init: 0x193d5ee10 → b 0x193d5b258 → dispatch_once_f(state, &0x195125450)
  - 0x197224000+0x9a0 의 state 구조체. init block 은 아직 미분석.
- 덤프파일: /tmp/osv_func.bin (func 0x400), /tmp/osv_init.bin, /tmp/osv_range.bin (0x4000, base 0x193d59544)
- 현재 /cores/a = osvprobe4.dylib (osvprobe). 로컬 ramdisk dmg /a 는 final_patch 그대로 → 재부팅하면 복원됨.
- data_ark 72F = Unactivated(리셋됨), ucrt.pem 없음.

## 37. os_variant 입력 소스 확인 (2026-12-22 ~20:55)
- init block = 0x19692ec40 (0x195125450 구조체의 +0x10 함수포인터). dispatch_once 는 dispatch_once_f (GOT→0x196811e08).
- 문자열: kern.osvariant_status / kern.osbuildconfig(development,debug,profile,kasan) / hw.ephemeral_storage /
  /System/Library/CoreServices/SystemVersion... / /AppleInternal/Library/PreferenceBundles...
- T2 값: kern.osvariant_status=8070450536461281320, kern.osbuildconfig=release, hw.ephemeral_storage=0
- sysctl -w kern.osvariant_status=1 → **Operation not permitted**.
- ⇒ os_variant_status 는 커널 값(읽기전용) → 파일/ sysctl 로 못 바꿈. 이 경로도 in-memory 패치 필요 → 정상부팅 지속 불가.
- 오프셋 함정: runtime-capstone 표기와 unslid 주소 혼동 주의. f+0x5ABC = 0x196934000 (문자열), f+0x13CAF0C=0x197CF9450.
