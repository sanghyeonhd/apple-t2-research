# T2 iCloud Activation Lock 우회 — 조사 상태 (STATE)

마지막 갱신: 2026-12-22

## 대상
- iBridge2,14 (MacBookPro16,1, J152fAP), BDID 0x3A, CPID 0x8012
- ECID 0001293234028026, serial C02CF0NRMD6W
- bridgeOS 11.0 build 24P6005

## 현재 타깃 상태
- 0x8600 (Apple T2 Controller, 부팅됨). DFU 재진입은 사용자 물리 조작 필요.

## 도구/자료 (영속)
- `t2-analysis/bins/mobileactivationd_110` — bridgeOS 11.0 mobileactivationd
- `t2-analysis/decomp/mobileactivationd_110.c` — Ghidra 디컴파일 (1.8MB)
- `t2-analysis/certs/mad_certs/cert0..22.pem` — mobileactivationd 내장 인증서 23개
- `t2-analysis/certs/fdr_certs/fdrcert0.pem` (FDR-LOCAL-V1), `fdrcert1.pem` (FDR-LOCAL)
- `t2-analysis/certs/fcrt.pem` — FCRT (FDR-LOCAL-V1 서명, CN=sik-TEST-anchor-verify)
- `t2-analysis/build/patch_anchor.dylib` — 앵커 패치 dylib (index6→FDR-LOCAL-V1)
- `checkm9/.venv/bin/python`, Ghidra `/Users/deniallee/Applications/ghidra_12.2_PUBLIC/support/analyzeHeadless`
- `bin/palera1n-macos-x86_64`, `bin/Pongo.bin` (Method 1 autopatch 빌드)
- 마운트: `/tmp/ibridge_os_mnt` (main OS), `/tmp/rd536`, `/tmp/rd568` (restore ramdisks)

## 확립된 핵심 사실

### "Mac 활성화" = 별도 흐름 (macOS activation)
- macOS/Intel 측: `MobileActivationMacOS` 프레임워크 (arm64e) —
  `getActivationState:`, `getUCRTActivationLockState:`, `getUCRTDEPEnrollmentState:`,
  `getDCRTState:`, `copyDCRT:`, `createActivationInfo:error:`, `handleActivationInfo:options:error:`,
  `deactivateDevice:error:`, `copyUCRTVersionInfo:`, `createActivationRequestMacOS`,
  `activateMacOS`, `MAEActivateMacOSWithError`, `MAEReissueUCRTMacOSWithCallback`
- T2 측: `createActivationInfoMacOS` → ActivationInfoXML → Apple 서버 → 응답
  → `handleActivationInfoMacOS:activationData:` → `_storeUCRT` → `_verify_ucrt`
- `_verify_ucrt` 앵커 = `_copyRootCertificate(7)` (P-256) / `(8)` (P-384) = UCRT Root CA
- factory 경로 앵커 = `_copyRootCertificate(6)` = FDR-CA1-ROOT-CM

### ⭐ 핵심 통찰
- factory 경로(6) + "Mac 활성화"(_verify_ucrt: 7/8) 모두 **같은 `_copyRootCertificate` 함수**를 사용
- 즉 **하나의 injection** 으로 6/7/8 앵커를 우리 키(FDR-LOCAL-V1)로 바꾸면 두 경로를 동시에 통과 가능

### 팩토리 경로 트리거 (확인됨)
- 활성 data_ark 컨테이너: `72F873A0-2A10-4F1F-8993-EE9D56392B14`
- `-FactoryUCRTForbidden=0` + `-SoftwareUpdateUCRTForbidden=1` + 모델 J152fAP(목록 외)
- → `dealwith_activation: Failed to verify UCRT // "Failed to evaluate trust: 5 ([leaf MissingIntermediate])"`
- FCRT: `/private/var/hardware/fcrt.pem`, CN=`sik-<SIK_hex>-<UDID>` (CN 64자 제한 이슈 있음)

### 유출/추출 키
- FDR-LOCAL-V1 RSA-2048 (self-signed), FDR-LOCAL EC P-256 → `libFDR.dylib`
- HACKTIVATOR "Apple iPhone Activation" RSA-1024
- libauthinstall hactivation RSA-4096 (Local Policy rsa4kSha384 Hacktivate)
- UCRT Root CA / FDR-CA1-ROOT-CM 개인키는 유출 안 됨

### 주입 문제 (미해결)
- `/cores/binpack` (read-only HFS DMG), `/usr/lib` (SSV read-only)
- `/cores` 는 writable HFS
- launchd 가 DYLD_INSERT_LIBRARIES/DYLD_LIBRARY_PATH 제거
- `JB_TWEAKLOADER_PATH` 는 부팅 시 fakedyld 의 DEFAULT_TWEAKLOADER 로 설정
  (`#define DEFAULT_TWEAKLOADER "JB_TWEAKLOADER_PATH=@default"` → `/usr/lib/TweakLoader.dylib`)
- RAMDISK (3.18MB) 는 palera1n 바이너리에 LZFSE(bvx2) 로 내장 (offset 0x367c95), LZFSE 복호화 실패
- bind-mount / p1ctl reload / reboot-userspace 모두 미지원

### SEP pwn
- `sep auto` → T2(0x8012) → `seprom_fwload_race()` (tz_blackbird → tz_lockdown → seprom_boot_tz0 → race)
- 1회 시도 실패: `sep is not pwned`, `sep peek` → "sep is not pwned!" (TZ0 locked)
- survey-oss: "TODO: T2 BPR?" (T2 BPR 미구현) → SEPOS 패치 불완전 가능
- SIK: AKS `aks_system_key_get_public(1,1,&out)` → rc=0xe00002c2 (엔타이틀먼트 거부)

## 열린 질문 (조사 대상)
1. `_copyRootCertificate` 인덱스 매핑 (6/7/8 정확히 어떤 cert 인지)
2. `_verify_ucrt` 의 UCRT 요구 포맷/OID/CN, `handleActivationInfoMacOS` 입력 형식
3. 주입 경로: RAMDISK(fakedyld DEFAULT_TWEAKLOADER) 패치 or remotectl/XPC
4. SEP pwn 실패 이유 (T2 BPR) / 재시도 전략
5. SIK 획득 (SEP pwn 의존?) — CN 64자 제한 이슈
6. macOS 측 MobileActivationMacOS 프로토콜 (XPC) / remotectl relay
