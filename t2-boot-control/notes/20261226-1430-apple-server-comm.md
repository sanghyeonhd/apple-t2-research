# Apple server 통신 전수 조사 (2026-12-26)

## Request 생성 (MobileActivationMacOS.framework x86)
- MAECreateActivationRequestMacOSWithError → _createActivationRequestMacOS
  - createActivationInfo → XPC → macOS mobileactivationd → bridge CreateActivationInfoRequest
    → T2 createActivationInfoMacOS: (UIK bump: libaks_system_key_operate(2,1) unless UseCommittedUIK)
    → _create_ucrt_info(dataark, options, &err) → dict (DeviceID, DeviceInfo, UIKCertification,
      RKCertification, RKSignature, ChipID, BoardId, BuildVersion, ProductVersion,
      Ap_RemotePolicyNonceHash, OID 1.2.840.113635.100.8.7 ...) → _dictionary_to_xml
  - _createXMLRequest: NSMutableURLRequest POST, timeout _NETWORK_TIMEOUT_SECONDS,
    Content-Type/Content-Length 헤더, HTTPBody = XML
  - URL = _ACTIVATION_URL_MACOS (0x7ff8429bd050, CFString length 91?) — 내용 해독 실패
  - internal: kMAUCRTOOBOverrideURL → https://tbsc.apple.com/ucrt/vend2
- KRA: "MAECreateActivationRequestMacOSWithError succeeded, starting data task..." → NSURLSession

## Response 처리
- MAEActivateMacOSWithError(data) → _activateMacOS → -[MobileActivationMacOS handleActivationInfo:options:error:]
  → XPC → x86 mobileactivationd handleActivationInfo:options:withCompletionBlock:
  → _handleActivationInfo:activationData:... → _storeUCRT(dark,data,opts) → bridge
  → kMAHandleActivationInfoWithSessionRequest → T2 handleActivationInfoMacOS:activationData:withCompletionBlock:
- T2 _storeUCRT: lockcrypto_decode_pems(data,"CERTIFICATE") → SecCertificateCreateWithData
  → _certificatePublicKeyMatchesSystemPublicKey(UIK) → _verify_ucrt(data, opts with UseEnhancedValidation)
  → ucrt.pem 저장 → libaks_system_key_operate(2,2) (commit) → data_ark LastActivated/ActivationState=Activated
- 이후 _issueDCRT... (UseCommittedUIK 아니면), DCRT/OOB 관련 함 수 다수
- "server says an unlock is still required" 문구 → Activation Lock(Apple ID) unlock 흐름

## 확인한 URL / endpoint
- https://tbsc.apple.com/ucrt/vend2 (UCRT OOB internal only)
- https://gsa.apple.com (GSX/ Apple ID auth)
- KRA 안 URL 은 http://www.apple.com/library/test/success.html (captive portal) 뿐
- ACTIVATION_URL_MACOS: 아직 미해독 (0x7ff8429bd050; 문자열 91자 추정)

## Options (MAE)
ActivationResponseHeaders, ActivationLockIntended, UserAdminCredentials, ForceUCRTUpgrade,
DeleteLocalPolicy, ValidateOIK, IgnoreExistingDCRT, DEPEnrolled, IgnoreExistingUCRT,
NetworkTimeoutInterval, SDCRTAttestation, UseCommittedUIK
