# activation 외부 환경 요소 (2026-12-26)

- 시각: _evaluateUCRTTrustWithCerts (0x100012ae8) — date = options[ServerResponseDate](NSDate) 있으면 그 값, 없으면 NSDate.date.
  _SecCertificateIsValid(cert, date) 실패 → "Certificate is expired."
  KRA: apple.com captive check(success.html) → clock 보정 ("Failed to verify clock with apple.com", "Failed to set clock").
  x86 daemon 에 ActivationResponseHeaders / ServerResponseDate 문자열 존재 (헤더→date 옵션 변환 추정)
- 네트워크: NSURLSession dataTask; DNS/라우팅/TLS 필요. Recovery 네트워크 설정(wi-fi) 없으면 요청 생성/전송 실패 가능.
- Apple server: "unlock is still required" → Activation Lock(Apple ID) → unlock flow.
- UCRT 내용의 기기 식별정보: srnm==SerialNumber, udid==UniqueDeviceID, enhanced: MEID/IMEI/IMEI2, OID .8.7(1400/1403).
  불일치 → InvalidSerial / InvalidUDID / InvalidMEID ...
- data_ark 플래그: FactoryUCRTForbidden, SoftwareUpdateUCRTForbidden=true (deactivate 시 set); UCRTOOBForbiddenCount,
  UCRTHealingRequired, UIKUpgradeRequired 등은 통계/기타 경로에서만 읽힘 — 메인 storeUCRT 경로 차단 아님.
- 내부빌드 스위치 UseQACertificates: internal_build 에서만.
- AKS: operate(2,1) bump 실패 시 "Failed to bump UIK".
