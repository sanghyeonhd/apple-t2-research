# 코드 조사 결과 (INVESTIGATION RESULT) — 2026-12-22

## 1. BPR — T2 는 BPR 체크 자체가 없음
`checkm8-oss/04-checkra1n-pongoos/checkra1n__pongoOS/src/drivers/sep/sep.c:440-458`
```c
switch(socnum) {
  case 0x8010: case 0x8011: bpr = 0x2102d0030; break;
  // TODO: T2 BPR?
  case 0x8015: bpr = 0x2352d0030; break;
}
if (bpr && (*(volatile uint32_t*)bpr & 0x1)) panic("SEPOS patch failed - BPR is set :(");
```
→ T2(0x8012) 는 case 없음 → bpr=0 → 체크 스킵. **SEP pwn 실패는 BPR 때문이 아님** (레이스 자체 실패).

## 2. UCRT 요구사항 (`_storeUCRT` @ 0x1000045fc, `_verify_ucrt` @ 0x100004e80)
`_storeUCRT`:
- 선행: `_certificatePublicKeyMatchesSystemPublicKey(...)` — **UCRT 공개키 == UIK(시스템) 공개키** 여야 함
  (실패 시 "UCRT public key does not match UIK public key")
- 그 다음 `_verify_ucrt(param_2, IVar5, &err)` 통과 필요

`_verify_ucrt`:
- PEM 에서 cert/intermediate 디코드 (count<2 면 intermediate = `_copyRootCertificate(9)` = UCRT SubCA)
- 공개키 크기 0x41(P-256) → `_copyRootCertificate(7)` / 0x61(P-384) → `_copyRootCertificate(8)` (UCRT Root CA)
- `_evaluateUCRTTrustWithCerts(leaf, intermediate, root, ...)`
- 추가 검증: InvalidSerial / InvalidUDID / InvalidMEID / InvalidIMEI / InvalidIMEI2
  → **기기 식별자 (Serial, UDID, MEID, IMEI, IMEI2) 가 기기와 일치해야 함**

## 3. UIK
`_copy_uik_certificate_info` @ 0x100006c90:
- `_libaks_system_key_collection(2, ...)` 로 AKS 에서 UIK 를 가져옴
- UCRT 공개키가 이 UIK 공개키와 일치해야 함

## 4. "Mac 활성화" 전체 흐름 (재확인)
- macOS/Intel: `MobileActivationMacOS` (arm64e) — createActivationInfo / handleActivationInfo / activateMacOS / ...
- T2: `createActivationInfoMacOS` → (ActivationInfoXML → Apple 서버) → 응답
  → `handleActivationInfoMacOS:activationData:` → `_storeUCRT` → `_verify_ucrt`
- 앵커: `_copyRootCertificate(7/8)` = UCRT Root CA
- factory 경로: `dealwith_activation` → FCRT → `_copyRootCertificate(6)` = FDR-CA1-ROOT-CM

## 5. 함의
- "Mac 활성화"를 로컬 UCRT 로 통과시키려면:
  1. **UIK 공개키** 확보 (AKS `_libaks_system_key_collection(2,...)` — 현재 AKS 호출은 0xe00002c2)
  2. **기기 식별자** (Serial/UDID/MEID/IMEI/IMEI2) 일치하는 UCRT
  3. **앵커 7/8 (UCRT Root CA)** 를 우리 키로 교체하는 injection
- factory 경로(6) + Mac 활성화(7/8) 모두 **같은 `_copyRootCertificate` 함수** → 하나의 injection 으로 6/7/8 모두 교체 가능

## 6. 미해결
- injection (RAMDISK TweakLoader / remotectl) 미확보
- UIK 공개키 — AKS 0xe00002c2 (엔타이틀먼트) / SEP pwn 필요
- SEP pwn 레이스 재시도 필요 (BPR 아님)

## 7. AKS UIK 호출 인자 (정정)
`_storeUCRT` 안에서:
```
uVar10 = 2; if (boolValue(self)==0) uVar10 = 3;
_certificatePublicKeyMatchesSystemPublicKey(uVar10, 2, cert, ...)
  → _libaks_system_key_get_public(param_2=2, param_1=uVar10, &out)
```
→ **`_libaks_system_key_get_public(2, uVar10)` (uVar10=2 또는 3)**.
이전 SIK 시도 `aks_system_key_get_public(1,1)` 은 인자가 달랐음 → **UIK 는 (2,2) 또는 (2,3) 로 재시도 가치 있음**

## 8. UCRT 기기 일치 검증 (상세)
`_verify_ucrt` → `_lockcrypto_query_certificate_properties(ucrt, "1.2.840.113635.100.10.1", ...)`
→ OID 1.2.840.113635.100.10.1 속성: `srnm`, `udid`, `meid`, `imei`, `ime2`
→ Gestalt 값과 비교: SerialNumber, UniqueDeviceID, MobileEquipmentIdentifier,
   InternationalMobileEquipmentIdentity, xRyzf9zFE_ycr_wJPweZvQ(IMEI2)
→ 불일치 시 InvalidSerial / InvalidUDID / InvalidMEID / InvalidIMEI / InvalidIMEI2

## 9. DCRT OID 검증
`_copyDCRT` → `_validateCertificateOIDArray(...)`, `_certificatePublicKeyMatchesSystemPublicKey(2, uVar14, ...)`
→ DCRT 역시 시스템키(UIK) 공개키 일치 + OID 검증

## 10. UCRT 추가 요건 (OID 1.2.840.113635.100.8.7)
`_verify_ucrt` 는 OID `1.2.840.113635.100.8.7` (device OS information) 도 확인:
- 속성 `1400` = ProductVersion (Gestalt ProductVersion 과 일치)
- 속성 `1403` = BuildVersion (Gestalt BuildVersion 과 일치)
- 불일치 시 InvalidProductVersion / InvalidBuildVersion
(OID 1.2.840.113635.100.8.5 는 sepClient 프로퍼티 필요 — DCRT 계열 검증)

## 11. UCRT 요구사항 총정리
UCRT 가 `_storeUCRT`/`_verify_ucrt` 통과하려면:
1. UCRT 공개키 == UIK 공개키 (AKS `_libaks_system_key_get_public(2, 2or3)`)
2. 체인: UCRT leaf ← UCRT SubCA(`_copyRootCertificate(9)`) ← UCRT Root CA(`_copyRootCertificate(7)` P-256 / `(8)` P-384)
3. OID 1.2.840.113635.100.10.1 : srnm/udid/meid/imei/ime2 == Gestalt
4. OID 1.2.840.113635.100.8.7 : 1400=ProductVersion, 1403=BuildVersion == Gestalt
5. 기기: iBridge2,14, Serial C02CF0NRMD6W, UDID = 00000001-0001293234028026, ProductVersion 11.0, BuildVersion 24P6005
