# 03  공개 키체인에서 확인된 범위

**CONFIRMED**  3개 키체인에서 공개 인증서 항목 211건을 읽었고 관련 후보는 0건이었다. **UNKNOWN**  이 Mac의 UCRT 보유 여부와 UIK 대응 공개키는 판정할 수 없다. 이 숫자는 키체인별 조회 건수의 합이며 중복을 제거한 고유 인증서 수를 뜻하지 않는다.

| 키체인 | 공개 인증서 항목 | 해석 실패 | 이름 또는 OID 후보 |
| --- | --- | --- | --- |
| 로그인 | 33 | 0 | 0 |
| 시스템 | 24 | 0 | 0 |
| 시스템 루트 | 154 | 0 | 0 |

## 조회 방법

- 사용자 로그인, 시스템, 시스템 루트 키체인을 각각 /usr/bin/security find-certificate로 열람했다. 각 키체인에서 UCRT, UniqueDeviceCertificate, FDRDC-UCRT-SUBCA, SEP Root CA를 -a -c로 검색한 12개 조합은 모두 정상 종료했고 일치 항목이 없었다.
- 이름이 일련번호처럼 보이는 말단도 고려해 -a -p의 공개 인증서를 메모리에서 OpenSSL로 읽었다. Subject와 Issuer 양쪽의 대소문자 및 일부 띄어쓰기 변형, UniqueDeviceCert, FDRDC, T8012, Secure Enclave·SEP 루트, Apple Secure Boot Root 명칭과 1.2.840.113635.100.10.1, 1.2.840.113635.100.10.2, 1.2.840.113635.100.8.7 확장을 대조했다.
- 저장한 것은 범위와 건수다. 관련 없는 원본·이름·키·인증서 지문은 남기지 않았다. 개인키, 인증 토큰, 활성화 레코드, 보호 저장소는 조사 대상에서 제외했다. 별도 인증 요청을 보내지 않았다.

## 공개 비교 자료의 분류

| ID | 분류 | 주체 | 발급자 CN |
| --- | --- | --- | --- |
| A | iPhone 7 기기 말단 | ST=California / O=Apple Inc. / OU=ucrt Leaf Certificate / CN=[가림] | FDRDC-UCRT-SUBCA |
| B | Apple 테스트 말단 | ST=California / O=Apple, Inc. / CN=ucrt test secp256r1 Leaf Certificate | ucrt test secp256r1 Intermediate Certificate |
| AI | 기기 인증서 중간 CA | ST=California / O=Apple Inc. / CN=FDRDC-UCRT-SUBCA | SEP Root CA |
| AR | SEP 루트 CA | CN=SEP Root CA / O=Apple Inc. / ST=California | SEP Root CA |
| BI | 테스트 중간 CA | ST=California / O=Apple, Inc. / CN=ucrt test secp256r1 Intermediate Certificate | ucrt test secp256r1 Root Certificate Authority |
| BR | 테스트 루트 CA | ST=California / O=Apple, Inc. / CN=ucrt test secp256r1 Root Certificate Authority | ucrt test secp256r1 Root Certificate Authority |
| SB | 보안 시동용 매니페스트 서명 말단 | CN=T8012-TssLive-ManifestKey-RevA-DataCenter / O=Apple Inc. / C=US | Apple Secure Boot Root CA - G2 |

A는 Library, B·BI·BR은 Apple Security 회귀 테스트, AI·AR·SB는 공개 PKI 자료에서 왔다. 어느 표본도 현재 Mac의 키체인에서 추출한 것이 아니다. SB의 주체에 T8012가 있어도 Apple Secure Boot Root CA - G2가 발급한 매니페스트 서명 인증서다. UCRT와 구별되는 RSA 4096비트 공개키를 담고 있다.

Apple의 별도 BAA 테스트 표본에도 하드웨어 확장 1.2.840.113635.100.10.1가 존재한다. 발급자는 Basic Attestation User Sub CA1이고 별도 정책을 사용한다. 명칭이나 OID 하나만으로 이 Mac의 기기 인증서라고 결론내릴 수 없다.


[비교 화면](../index.html) · [전체 목차](../README.md)

## 근거

- [Apple Security · SecPolicy.c 4190–4237행](https://github.com/apple-oss-distributions/Security/blob/db15acbe6a7f257a859ad9a3bb86097bfe0679d9/OSX/sec/Security/SecPolicy.c#L4190-L4237) — SEP 루트 지문, 경로 길이, 중간 및 말단 OID, EC 최소 키 크기
- [Apple Security · UniqueDeviceCert 테스트](https://github.com/apple-oss-distributions/Security/blob/db15acbe6a7f257a859ad9a3bb86097bfe0679d9/OSX/shared_regressions/si-20-sectrust-policies-data/PinningPolicyTrustTest.plist#L2059-L2105) — Leaf·Intermediates·Anchors와 양성 테스트의 루트 해시
- [Apple Security · BAA 별도 표본](https://github.com/apple-oss-distributions/Security/blob/db15acbe6a7f257a859ad9a3bb86097bfe0679d9/OSX/shared_regressions/si-20-sectrust-policies-data/baa_ucrt_leaf.cer) — Basic Attestation User Sub CA1 발급. 하드웨어 OID를 공유하는 별도 증명서
- [Apple Security · BAA_UCRT 테스트](https://github.com/apple-oss-distributions/Security/blob/db15acbe6a7f257a859ad9a3bb86097bfe0679d9/OSX/shared_regressions/si-20-sectrust-policies-data/PinningPolicyTrustTest.plist#L3329-L3351) — 별도 정책과 발급 체인의 근거
- [Apple · Intel 기반 Mac의 시동 프로세스](https://support.apple.com/ko-kr/guide/security/sec5d0fab7c6/web) — T2의 보안 시동과 인증서 역할 구분
- [T8012-TssLive-ManifestKey-RevA-DataCenter.der](https://github.com/hack-different/apple-knowledge/blob/d4ae0dd9cc167c485ba8c7a6a255763dd00f6e7c/_data/certificates/apple/T8012-TssLive-ManifestKey-RevA-DataCenter.der) — 보안 시동용 매니페스트 서명 말단 · 공개 PKI 아카이브에서 획득, 이 Mac에서 찾은 인증서가 아님
