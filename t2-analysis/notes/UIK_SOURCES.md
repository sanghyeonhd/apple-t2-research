# UIK 공개키 로컬 획득 가능성 조사 (2026-12-22)

## 결론: 로컬에서는 못 얻음. 타깃 T2(SSH/DFU) 필요.

## 확인한 소스
| 소스 | 결과 |
|---|---|
| 타깃 T2 (0x8600) | SSH 없음. remotectl 서비스 2개만 — mobileactivationd.bridge 없음. Library/uik/uik.pem 접근 불가 |
| 타깃 저장 데이터 (data_ark plist) | UIK 키 없음 (ActivationState/HW/Build/Forbidden 등만) |
| 워크스페이스/ /tmp / zsh history | "uik" 문자열 없음 |
| 호스트 NVRAM | fm-activation-locked, fm-spstatus (호스트 자신) — UIK 없음 |
| 호스트 파일시스템 | find(백그라운드, 중단) / Spotlight mdfind → uik.pem, ucrt.pem 없음 |
| 호스트 USB | 타깃 0x8600 + 일반 Apple HID 만 |
| 호스트 mobileactivationd | pid 306 실행중. 문자열에 `Library/uik/uik.pem`, `ucrt.pem` 존재.
  XPC (com.apple.mobileactivationd) 로 CopyUCRTRequest 등 시도 → **Connection interrupted** (엔타이틀먼트 거부) |
| 호스트 MobileActivationMacOS.framework | 리소스만 (binary 없음) |
| remotectl identity show | 미지원(사용법 출력) |

## 호스트 T2 (iBridge2,3 localbridge) 메모
- remotectl list: 6C4D9900-… localbridge iBridge2,3 J680AP 10.3 (23P3120)
- 타깃(iBridge2,14)과 다른 장치 → 호스트 UIK 는 쓸 수 없음
- 호스트도 fm-activation-locked YES (호스트 자신이 activation lock 상태)

## 재시도 가치 (SSH 상태에서)
- `cat <system container>/Library/uik/uik.pem` → `scripts/make_uik_pub.py` 로 공개키 추출
- 또는 AKS `_libaks_system_key_get_public(2,2)` (인자 (2,2) 확정)

## 인터넷 키 검색 (2026-12-22, 2차)
검색어: UCRT private key leak / FDRDC-UCRT-SUBCA private key / SEP Root CA private key leak /
Apple UCRT signing key leaked / github ucrt.pem activation bypass / FDR-CA1-ROOT-CM private key /
appleUniqueDeviceCertificate private key / SEP Root CA (Local) / UseQACertificates /
T2 Mac activation lock bypass UCRT key github / checkm8 UCRT signing key leak /
humbug apple BAA key leak / humb.apple.com private key / hacktivation UCRT private key

- 누출된 UCRT/UIK 개인키: **없음**
- 공개된 것: DeviceCheck server pubkey (공개키, 무관), macinfo 바이너리 AES key (무관)
  apple-knowledge 의 CA 인증서 공개본 (루트/서브CA 공개키만, 개인키 없음)
- 연구 레포: Leeksov/ios-devicecheck-research (BAA/UCRT 리서치), tr4m0ryp/ios-26-activation-research
  (31개 iOS 26.3 취약점, VU#346053 BAA injection PoC), satyamisme/macinfo (FMM/T2 bridge)
  → 키 자료 없음
- GitHub API: repos "ucrt activation" 0건, "ucrt" 116건 전부 Windows UCRT(무관)
- grep.app 차단(429)
- CVE-2026-84612: iOS DeviceCheck 서명 오라클 (UIK 누출 아님)

## 로컬 키 전수 대조
- 워크스페이스 개인키 파일 43개 → UCRT CA(SEP Root CA, FDRDC-UCRT-SUBCA, TEST UCRT CA) 공개키와 대조
- **MATCH: anchor_root.key (우리가 만든 것) 뿐** → 실제 UCRT CA 개인키 없음
