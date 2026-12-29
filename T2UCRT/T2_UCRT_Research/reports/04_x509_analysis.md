# 04  X.509 구조 및 서명 검증

**CONFIRMED**  iPhone 7 표본 A, Apple 테스트 표본 B 및 각 체인의 중간·루트와 보안 시동 대조 자료를 독립적으로 해석했다. 조사 기준일 2026-12-22에 두 말단 모두 notAfter가 지났다. 시간은 UTC다.

## 개별 서명과 경로 판정

1. A ← AI ← AR, B ← BI ← BR의 발급자 및 주체 이름이 연결된다. 로컬에서 Node.js X509Certificate.verify를 사용한 4개 발급 서명과 두 루트 자체 서명이 모두 일치했다. AR은 Apple 소스의 SEP 루트 지문과, BR은 테스트 정책의 루트 지문과 각각 일치한다.
2. 두 체인의 유효기간이 겹치는 2018-11-29 00:00:00 UTC를 지정해 OpenSSL verify로 과거 시점의 경로 검증을 별도로 실행했다. 두 경로 모두 깊이 1에서 오류 34(unhandled critical extension)로 실패했다. 양쪽 중간 인증서에 필수로 선언된 Apple 전용 1.2.840.113635.100.6.44가 있고 내부값은 IA5String ucrt다. 필수 확장 검사를 끄지 않았다.
3. **UNKNOWN**  현재의 Apple 정책 승인 및 폐지 여부는 평가하지 않았다. Apple 공개 구현은 인증서 3개로 구성된 체인, SEP 앵커, 중간 표지, 말단 하드웨어 OID, 최소 256비트 EC 키를 요구한다. 이 코드는 현재 Mac의 실제 적용 정책이나 정확한 키 크기를 입증하지 않는다.

## 두 말단의 ASN.1 배치

오프셋은 DER의 첫 바이트를 0으로 센다. 부분 구조가 상위 구조에 포함되므로 각 행의 길이를 합산하지 않는다. 생략한 일련번호와 키 값 대신 길이만 제시한다.

### A · iPhone 7

| 구성 요소 | DER 시작 | 태그·길이 B | 내용 B | 전체 B |
| --- | --- | --- | --- | --- |
| Certificate | 0 | 4 | 801 | 805 |
| tbsCertificate | 4 | 4 | 711 | 715 |
| version | 8 | 2 | 3 | 5 |
| serialNumber | 13 | 2 | 6 | 8 |
| signature | 21 | 2 | 10 | 12 |
| issuer | 33 | 2 | 69 | 71 |
| validity | 104 | 2 | 30 | 32 |
| subject | 136 | 2 | 110 | 112 |
| subjectPublicKeyInfo | 248 | 2 | 89 | 91 |
| algorithmIdentifier | 250 | 2 | 19 | 21 |
| subjectPublicKey | 271 | 2 | 66 | 68 |
| extensions [3] | 339 | 4 | 376 | 380 |
| Extensions | 343 | 4 | 372 | 376 |
| signatureAlgorithm | 719 | 2 | 10 | 12 |
| signatureValue | 731 | 2 | 72 | 74 |

### B · Apple 테스트

| 구성 요소 | DER 시작 | 태그·길이 B | 내용 B | 전체 B |
| --- | --- | --- | --- | --- |
| Certificate | 0 | 4 | 835 | 839 |
| tbsCertificate | 4 | 4 | 746 | 750 |
| version | 8 | 2 | 3 | 5 |
| serialNumber | 13 | 2 | 1 | 3 |
| signature | 16 | 2 | 10 | 12 |
| issuer | 28 | 2 | 98 | 100 |
| validity | 128 | 2 | 30 | 32 |
| subject | 160 | 2 | 90 | 92 |
| subjectPublicKeyInfo | 252 | 2 | 89 | 91 |
| algorithmIdentifier | 254 | 2 | 19 | 21 |
| subjectPublicKey | 275 | 2 | 66 | 68 |
| extensions [3] | 343 | 4 | 407 | 411 |
| Extensions | 347 | 4 | 403 | 407 |
| signatureAlgorithm | 754 | 2 | 10 | 12 |
| signatureValue | 766 | 2 | 71 | 73 |

## 일곱 인증서의 공개 메타데이터

### A · iPhone 7 기기 말단

- 원본은 [iPhone7-UCRT.pem](../references/originals/iPhone7-UCRT.pem)이며 X.509 v3, DER 805 B이다.
- 발급자  ST=California / O=Apple Inc. / CN=FDRDC-UCRT-SUBCA
- 주체  ST=California / O=Apple Inc. / OU=ucrt Leaf Certificate / CN=[가림]
- 유효기간  2018-11-28 17:31:36 UTC ~ 2018-12-05 17:41:36 UTC
- 서명  ECDSA + SHA-256 (1.2.840.10045.4.3.2)
- 키  id-ecPublicKey · P-256 (prime256v1) · 256비트 · 공개키 데이터 65 B · SPKI 91 B
- SPKI SHA-256  1896b4534c26edd396d4588aafbb99b968cb4168a4774b805d3b5be61f1c5e8f
- DER SHA-256  fa24b89c4993c96c54a158f4defa3e823b18a8a7a2b95afc3e34920f254187c5

| OID | critical | extnValue B | Extension 전체 B | 내부 의미 |
| --- | --- | --- | --- | --- |
| 2.5.29.19 | true | 2 | 14 | CA=FALSE |
| 2.5.29.15 | true | 4 | 16 | digitalSignature, nonRepudiation, keyEncipherment, dataEncipherment |
| 1.2.840.113635.100.10.1 | false | 265 | 284 | SET · PRIVATE 태그 8개 |
| 1.2.840.113635.100.10.2 | false | 5 | 20 | SEQUENCE { INTEGER 0 } |
| 1.2.840.113635.100.8.7 | false | 23 | 38 | SEQUENCE · [1400] 12.1, [1403] 16B92 |

### B · Apple 테스트 말단

- 원본은 [ucrt.cer](../references/public/ucrt.cer)이며 X.509 v3, DER 839 B이다.
- 발급자  ST=California / O=Apple, Inc. / CN=ucrt test secp256r1 Intermediate Certificate
- 주체  ST=California / O=Apple, Inc. / CN=ucrt test secp256r1 Leaf Certificate
- 유효기간  2016-02-02 23:22:35 UTC ~ 2026-01-30 23:22:35 UTC
- 서명  ECDSA + SHA-256 (1.2.840.10045.4.3.2)
- 키  id-ecPublicKey · P-256 (prime256v1) · 256비트 · 공개키 데이터 65 B · SPKI 91 B
- SPKI SHA-256  64928f744865740a8deba2d84b025c1f2475ffd7fe25e99f0760635ddfff3386
- DER SHA-256  47d4b645179c8faabb52fa7f93d90bc592892ef501e76a7c53d21f89f1697322

| OID | critical | extnValue B | Extension 전체 B | 내부 의미 |
| --- | --- | --- | --- | --- |
| 2.5.29.19 | true | 2 | 14 | CA=FALSE |
| 2.5.29.15 | true | 4 | 16 | digitalSignature, nonRepudiation, keyEncipherment, dataEncipherment |
| 1.2.840.113635.100.10.1 | false | 354 | 373 | SET · PRIVATE 태그 12개 |

### AI · 기기 인증서 중간 CA

- 원본은 [FDRDC-UCRT-SUBCA.der](../references/public/FDRDC-UCRT-SUBCA.der)이며 X.509 v3, DER 539 B이다.
- 발급자  CN=SEP Root CA / O=Apple Inc. / ST=California
- 주체  ST=California / O=Apple Inc. / CN=FDRDC-UCRT-SUBCA
- 유효기간  2016-04-25 23:45:47 UTC ~ 2029-06-24 21:43:24 UTC
- 서명  ECDSA + SHA-256 (1.2.840.10045.4.3.2)
- 키  id-ecPublicKey · P-256 (prime256v1) · 256비트 · 공개키 데이터 65 B · SPKI 91 B
- SPKI SHA-256  58afbbbce492cd5e3a9b11bcc5198b9bb55005a1c700cbdfafc03fba455ff43b
- DER SHA-256  cbcb453fc59c36f7edef85c6cb2098bf61bc86d6c71c04c342898e4d8fa53e8d

| OID | critical | extnValue B | Extension 전체 B | 내부 의미 |
| --- | --- | --- | --- | --- |
| 2.5.29.14 | false | 22 | 31 | OCTET STRING |
| 2.5.29.19 | true | 5 | 17 | CA=TRUE |
| 2.5.29.35 | false | 24 | 33 | SEQUENCE |
| 2.5.29.15 | true | 4 | 16 | keyCertSign, cRLSign |
| 1.2.840.113635.100.6.44 | true | 6 | 24 | IA5String "ucrt" |

### AR · SEP 루트 CA

- 원본은 [SEP-Root-CA.der](../references/public/SEP-Root-CA.der)이며 X.509 v3, DER 504 B이다.
- 발급자  CN=SEP Root CA / O=Apple Inc. / ST=California
- 주체  CN=SEP Root CA / O=Apple Inc. / ST=California
- 유효기간  2014-06-24 21:43:24 UTC ~ 2029-06-24 21:43:24 UTC
- 서명  ECDSA + SHA-384 (1.2.840.10045.4.3.3)
- 키  id-ecPublicKey · P-384 (secp384r1) · 384비트 · 공개키 데이터 97 B · SPKI 120 B
- SPKI SHA-256  5b698e1234f24400a4205c6435d11bc3aa79d42c7e4f5d9af8a0092cef2ecf37
- DER SHA-256  d1df8200f3894ee996f377df763b0a168fd96c58c03ec9b05fa56479c0e8c9e7

| OID | critical | extnValue B | Extension 전체 B | 내부 의미 |
| --- | --- | --- | --- | --- |
| 2.5.29.14 | false | 22 | 31 | OCTET STRING |
| 2.5.29.19 | true | 5 | 17 | CA=TRUE |
| 2.5.29.15 | true | 4 | 16 | keyCertSign, cRLSign |

### BI · 테스트 중간 CA

- 원본은 [ucrtTestIntermediate.cer](../references/public/ucrtTestIntermediate.cer)이며 X.509 v3, DER 499 B이다.
- 발급자  ST=California / O=Apple, Inc. / CN=ucrt test secp256r1 Root Certificate Authority
- 주체  ST=California / O=Apple, Inc. / CN=ucrt test secp256r1 Intermediate Certificate
- 유효기간  2016-01-29 21:06:25 UTC ~ 2026-01-26 21:06:25 UTC
- 서명  ECDSA + SHA-256 (1.2.840.10045.4.3.2)
- 키  id-ecPublicKey · P-256 (prime256v1) · 256비트 · 공개키 데이터 65 B · SPKI 91 B
- SPKI SHA-256  37eff9e43e8325e2fafaf0fdb255940e46b32dbd320970672ad7fd6dce6493c0
- DER SHA-256  a6124752d8dc222cc0f15c240c2b3a73d34e82decd0a08d6aada478f6130e652

| OID | critical | extnValue B | Extension 전체 B | 내부 의미 |
| --- | --- | --- | --- | --- |
| 2.5.29.19 | true | 5 | 17 | CA=TRUE |
| 2.5.29.15 | true | 4 | 16 | keyCertSign, cRLSign |
| 1.2.840.113635.100.6.44 | true | 6 | 24 | IA5String "ucrt" |

### BR · 테스트 루트 CA

- 원본은 [ucrtTestRootCA.cer](../references/public/ucrtTestRootCA.cer)이며 X.509 v3, DER 551 B이다.
- 발급자  ST=California / O=Apple, Inc. / CN=ucrt test secp256r1 Root Certificate Authority
- 주체  ST=California / O=Apple, Inc. / CN=ucrt test secp256r1 Root Certificate Authority
- 유효기간  2015-12-15 01:57:23 UTC ~ 2025-12-12 01:57:23 UTC
- 서명  ECDSA + SHA-256 (1.2.840.10045.4.3.2)
- 키  id-ecPublicKey · P-256 (prime256v1) · 256비트 · 공개키 데이터 65 B · SPKI 91 B
- SPKI SHA-256  ad211511192893288a71f0fd0c2291b9e956c688d25d997ce06b945b5803312d
- DER SHA-256  3963d5c0164f43a6a9b860dbcd8c8eb3713a97e7f36e3abea4b2816478ed4749

| OID | critical | extnValue B | Extension 전체 B | 내부 의미 |
| --- | --- | --- | --- | --- |
| 2.5.29.14 | false | 22 | 31 | OCTET STRING |
| 2.5.29.19 | true | 5 | 17 | CA=TRUE |
| 2.5.29.35 | false | 24 | 33 | SEQUENCE |
| 2.5.29.15 | true | 4 | 16 | digitalSignature, keyCertSign, cRLSign |

### SB · 보안 시동용 매니페스트 서명 말단

- 원본은 [T8012-TssLive-ManifestKey-RevA-DataCenter.der](../references/public/T8012-TssLive-ManifestKey-RevA-DataCenter.der)이며 X.509 v3, DER 1710 B이다.
- 발급자  CN=Apple Secure Boot Root CA - G2 / O=Apple Inc. / C=US
- 주체  CN=T8012-TssLive-ManifestKey-RevA-DataCenter / O=Apple Inc. / C=US
- 유효기간  2015-09-02 20:40:47 UTC ~ 2034-12-14 20:13:10 UTC
- 서명  RSA PKCS#1 v1.5 + SHA-384 (1.2.840.113549.1.1.12)
- 키  rsaEncryption · RSA · 4096비트 · 공개키 데이터 526 B · SPKI 550 B
- SPKI SHA-256  496f60e84874357cf760a0298c3b34f48e3af29280fc494310698f5409cea8b1
- DER SHA-256  a1d50c838b5786d327ac3b5b6efd89191039c71c6c78c8eabea47c9853912b52

| OID | critical | extnValue B | Extension 전체 B | 내부 의미 |
| --- | --- | --- | --- | --- |
| 2.5.29.14 | false | 22 | 31 | OCTET STRING |
| 2.5.29.19 | true | 2 | 14 | CA=FALSE |
| 2.5.29.35 | false | 24 | 33 | SEQUENCE |
| 2.5.29.15 | true | 4 | 16 | digitalSignature |
| 1.2.840.113635.100.6.1.15 | true | 268 | 291 | Apple 전용 값 · 의미 미판정 |

C에 대해서는 인증서 DER, 발급자, 주체, 유효기간, 서명 및 확장 모두 UNKNOWN이다.

[비교 화면](../index.html) · [전체 목차](../README.md)

## 근거

- [Apple Security · SecPolicy.c 4190–4237행](https://github.com/apple-oss-distributions/Security/blob/db15acbe6a7f257a859ad9a3bb86097bfe0679d9/OSX/sec/Security/SecPolicy.c#L4190-L4237) — SEP 루트 지문, 경로 길이, 중간 및 말단 OID, EC 최소 키 크기
- [Apple Security · UniqueDeviceCert 테스트](https://github.com/apple-oss-distributions/Security/blob/db15acbe6a7f257a859ad9a3bb86097bfe0679d9/OSX/shared_regressions/si-20-sectrust-policies-data/PinningPolicyTrustTest.plist#L2059-L2105) — Leaf·Intermediates·Anchors와 양성 테스트의 루트 해시
- [IETF · RFC 5280](https://www.rfc-editor.org/rfc/rfc5280) — X.509 구조 및 필수 확장 처리
- [FDRDC-UCRT-SUBCA.der](https://github.com/hack-different/apple-knowledge/blob/d4ae0dd9cc167c485ba8c7a6a255763dd00f6e7c/_data/certificates/apple/FDRDC-UCRT-SUBCA.der) — 기기 인증서 중간 CA · 공개 PKI 아카이브에서 획득, 이 Mac에서 찾은 인증서가 아님
- [SEP Root CA.der](https://github.com/hack-different/apple-knowledge/blob/d4ae0dd9cc167c485ba8c7a6a255763dd00f6e7c/_data/certificates/apple/SEP%20Root%20CA.der) — SEP 루트 CA · 공개 PKI 아카이브에서 획득, 이 Mac에서 찾은 인증서가 아님
- [Apple Security · ucrt.cer](https://github.com/apple-oss-distributions/Security/blob/db15acbe6a7f257a859ad9a3bb86097bfe0679d9/OSX/shared_regressions/si-20-sectrust-policies-data/ucrt.cer) — UniqueDeviceCert 검사용 말단
- [Apple Security · ucrtTestIntermediate.cer](https://github.com/apple-oss-distributions/Security/blob/db15acbe6a7f257a859ad9a3bb86097bfe0679d9/OSX/shared_regressions/si-20-sectrust-policies-data/ucrtTestIntermediate.cer) — 테스트 중간 CA
- [Apple Security · ucrtTestRootCA.cer](https://github.com/apple-oss-distributions/Security/blob/db15acbe6a7f257a859ad9a3bb86097bfe0679d9/OSX/shared_regressions/si-20-sectrust-policies-data/ucrtTestRootCA.cer) — 테스트 루트 CA
- [T8012-TssLive-ManifestKey-RevA-DataCenter.der](https://github.com/hack-different/apple-knowledge/blob/d4ae0dd9cc167c485ba8c7a6a255763dd00f6e7c/_data/certificates/apple/T8012-TssLive-ManifestKey-RevA-DataCenter.der) — 보안 시동용 매니페스트 서명 말단 · 공개 PKI 아카이브에서 획득, 이 Mac에서 찾은 인증서가 아님
