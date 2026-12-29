# 08  Apple Silicon 자료를 Intel T2에 적용할 수 있는 범위

**DOCUMENTED**  Apple의 LocalPolicy 문서는 Apple Silicon Mac에서 UIK 인증 시 부팅 정책에 필요한 제약을 요청할 수 있고, 발급된 ucrt의 X.509 v3 확장에 서버 측 제약과 요청된 제약이 담긴다고 설명한다. RemotePolicy의 예로 ECID, ChipID, BoardID를 든다.

| 개념 | 문서에서 확인한 역할 | 이번 분석 범위 |
| --- | --- | --- |
| UIK와 UCRT | UIK 공개키에 대응하는 인증서를 증명 서비스에서 조회 | 현재 T2의 대응 키는 UNKNOWN |
| OIK와 OIC | 소유자 키와 그 공개키에 대한 별도의 인증서가 LocalPolicy 서명에 관여 | UCRT와 구분 |
| BAA 말단 | 증명 대상 공개키에 대해 발급되는 별도 인증서 | 하드웨어 OID 공유 가능 |
| Intel T2의 보안 시동 | Boot ROM, iBoot 및 UEFI 검증 과정 | 매니페스트 서명 인증서를 기기 UCRT에서 제외 |

**INFERRED**  Apple Silicon과 iPhone 문헌은 비교할 용어와 필드를 정하는 근거가 된다. 문서에 나온 정책 제약 이름이 실제 iPhone 표본의 4자 코드 또는 특정 OID와 일대일로 동일하다는 근거는 없다.

**UNKNOWN**  Apple Silicon 실물 인증서는 분석하지 않았다. 특정 M 시리즈의 발급자·곡선·확장 목록이나 Intel T2의 발급 여부를 동일하다고 결론낼 수 없다. 이전 연구에서 인용한 블로그보다 Apple의 직접 설명을 우선했다.


[비교 화면](../index.html) · [전체 목차](../README.md)

## 근거

- [Apple · LocalPolicy 서명 키 생성 및 관리](https://support.apple.com/ko-kr/guide/security/sec1f90fbad1/web) — Apple Silicon의 UIK와 UCRT, 정책 제약, OIK와 OIC 구별
- [Apple · 증명 프로세스 보안](https://support.apple.com/ko-kr/guide/security/sec97eb9e2f2/web) — UIK 서명, 공개키와 ucrt의 대응 및 scrt 조회 관계
- [Apple · Intel 기반 Mac의 시동 프로세스](https://support.apple.com/ko-kr/guide/security/sec5d0fab7c6/web) — T2의 보안 시동과 인증서 역할 구분
- [Apple Security · BAA_UCRT 테스트](https://github.com/apple-oss-distributions/Security/blob/db15acbe6a7f257a859ad9a3bb86097bfe0679d9/OSX/shared_regressions/si-20-sectrust-policies-data/PinningPolicyTrustTest.plist#L3329-L3351) — 별도 정책과 발급 체인의 근거
- [The Apple Wiki · Activation keys and certificates](https://theapplewiki.com/wiki/Activation_keys_and_certificates) — 보조 자료 · UIK와 UCRT 용어
- [The Apple Wiki · Basic Attestation Authority](https://theapplewiki.com/wiki/Basic_Attestation_Authority) — 보조 자료 · BAA와 UCRT의 역할 구분
- [Rick Mark-Penwell · M 시리즈 연구 초안](https://rickmark.me/blog/apple-m-series-trust-assumptions/) — 과거 대화의 참고 자료. 특정 UCRT 발급기관 확정 근거에서 제외
