# remotectl 접근 (2026-12-22, T2 0x8600 / Method 1 부팅 상태)

## 가능
- `/usr/libexec/remotectl list` → 2 device:
  - 6C4D9900-… localbridge iBridge2,3 J680AP 10.3
  - **8B6CAF6B-A87F-4CEF-AE05-1FBB1B8607EA bridge-16 iBridge2,14 J152fAP 11.0 (24P6005)**
- `/usr/libexec/remotectl show bridge-16` → 전체 device properties:
  - SerialNumber C02CF0NRMD6W, UniqueChipID 326770574393382,
    UniqueDeviceID 00000001-0001293234028026, HWModel J152fAP, BoardId 0
  - EffectiveProductionStatusSEP true, EffectiveSecurityModeSEP true
  - EffectiveProductionStatusAp true, **EffectiveSecurityModeAp false**, SigningFuse false
  - CertificateProductionStatus false, CertificateSecurityMode true
  - Services: com.apple.CSCRemoteSupportd, com.apple.mobile.storage_mounter_proxy.bridge
  - Local Services: com.apple.osanalytics.logRelay/logTransfer

## 불가 (이 상태)
- `remotectl relay bridge-16 com.apple.mobileactivationd.bridge` → 65 Unable to find service
- 나머지 2개 서비스도 relay → 69 Unable to connect
- echo → Service com.apple.internal.xpc.remote.echo not found
→ Method 1 자동패치 부팅(0x8600)에서는 mobileactivationd.bridge 미등록.
  (SSH 부팅 상태에서 다시 시도해야 함)

## selector 메모
- `remotectl relay <name> <service>` — name 은 `bridge-16` (list 2번째 컬럼)
- `localbridge` 는 다른 기기(iBridge2,3)의 이름
