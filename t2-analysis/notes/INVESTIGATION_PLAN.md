# 코드 조사 계획 (INVESTIGATION PLAN)

목적: DFU 재진입 전에 checkm8-oss / checkm8-real 전체를 다시 조사해
"Mac 활성화" 우회에 쓸 수 있는 놓친 부분을 찾는다.

## 조사 대상 폴더
- `checkm8-oss/` — 01~11 + gitee (13 dirs, 약 47k files)
- `checkm8-real/` — 16 repos
  a12-bypass, apple-knowledge, apple-t2-xpc, bibimbap, Bypass-Mac-MDM,
  bypass-mdm, go-aapl-integrity, HACKTIVATOR, ios_triage*, smcutil,
  t8012-DTS, tr4mpass(-advanced/-basic), usbpatchd

## 조사 핵심 질문
1. "Mac 활성화"(macOS activation) 흐름의 문서/코드가 있는가?
   - MobileActivationMacOS, createActivationInfo, handleActivationInfo,
     activateMacOS, createActivationRequestMacOS, MAEActivateMacOSWithError
   - createActivationInfoMacOS / handleActivationInfoMacOS / _storeUCRT / _verify_ucrt
2. UCRT/DCRT/FCRT 구조·포맷·OID·CN — 우회 힌트?
   - ucrt, dcrt, fcrt, FDRDC-UCRT-SUBCA, UCRT Root CA, 1.2.840.113635.100.10.*
3. 주입(injection) 경로 — RAMDISK/TweakLoader/fakedyld/remotectl/XPC
   - DEFAULT_TWEAKLOADER, JB_TWEAKLOADER_PATH, systemhook, TweakLoader,
     remotectl, localbridge, mobileactivationd.bridge
4. SEP pwn / SIK / nonce
   - sep pwn, seprom, tz0, blackbird, SIK, apnonce, sepnonce, keybag, BPR
5. macOS 쪽 activation 프로토콜 / XPC
   - XPC, bridge, MobileActivationMacOSProtocol
6. Gestalt/demotion — bibimbap (11.0 캐시 없음), demotion 관련 키
   - effective-production-status-ap, certificate-production-status, demotion, fuse
7. factory 활성화 명령/경로
   - FactoryActivateRequest, CreateFactoryActivationInfoRequest,
     CreateTunnel1FactoryActivationInfoRequest, HandleFactoryActivationInfoRequest

## 검색 도구
- DSH `grep` tool (ripgrep) 사용 권장 (bash grep -r 은 47k 파일에서 매우 느림)
- 단일 레포는 bash grep 가능
- 예:
  - grep pattern "UCRT" path "checkm8-real/apple-knowledge"
  - grep pattern "activateMacOS|createActivationRequestMacOS" path "checkm8-real"

## 1차 결과 (재조사에서 확인)
- MobileActivationMacOS 심볼 (apple-knowledge/symbols/MobileActivationMacOS.txt)
- apple-t2-xpc: remotectl relay localbridge <service> + HTTP/2 XPC
- tr4mpass activation: libimobiledevice 기반 iOS 전용
- bibimbap: Gestalt 캐시 (9.2~10.0b, 11.0 없음)
- PKI: ucrt leaf → FDRDC-UCRT-SUBCA → ...
- `_verify_ucrt` 앵커 = _copyRootCertificate(7/8); factory = (6)

## 다음 할 일
1. 위 질문별로 grep/read 로 실제 코드/문서 확인
2. "Mac 활성화"(_verify_ucrt, 앵커 7/8) 우회 가능성 확정
3. 하나의 injection 으로 6/7/8 앵커 교체 가능한지 검증
4. 결과를 이 폴더 notes 에 기록 후 시뮬레이션 갱신
