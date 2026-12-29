# 07  iPhone 7·Apple 테스트·Intel T2 비교

**결론**  A와 B는 X.509 v3, EC 공개키와 서명 방식이 일치한다. 발급 체인·공개키 값·기간·확장 구성이 다르다. C는 실제 말단을 얻지 못해 A와의 일치 여부와 차이 모두 UNKNOWN이다. Mac에 T2가 있다는 사실만으로 C의 필드를 채우지 않았다.

| 필드 | A · iPhone 7 | B · Apple 테스트 | C · 현재 T2 |
| --- | --- | --- | --- |
| 구조 | X.509 v3 · 말단 · CA=FALSE | X.509 v3 · 말단 · CA=FALSE | UNKNOWN |
| 발급자 CN | FDRDC-UCRT-SUBCA | ucrt test secp256r1 Intermediate Certificate | UNKNOWN |
| 주체 | ST=California / O=Apple Inc. / OU=ucrt Leaf Certificate / CN=[가림] | ST=California / O=Apple, Inc. / CN=ucrt test secp256r1 Leaf Certificate | UNKNOWN |
| 인증서 DER | 805 B | 839 B | UNKNOWN |
| 서명 대상 DER | 715 B | 750 B | UNKNOWN |
| 서명 알고리즘 | ECDSA + SHA-256 | ECDSA + SHA-256 | UNKNOWN |
| 유효기간 시작 | 2018-11-28 17:31:36 UTC | 2016-02-02 23:22:35 UTC | UNKNOWN |
| 유효기간 끝 | 2018-12-05 17:41:36 UTC | 2026-01-30 23:22:35 UTC | UNKNOWN |
| 전체 확장 | 5개 | 3개 | UNKNOWN |
| 하드웨어 필드 | 8개 | 12개 | UNKNOWN |
| DER SHA-256 | fa24b89c4993c96c54a158f4defa3e823b18a8a7a2b95afc3e34920f254187c5 | 47d4b645179c8faabb52fa7f93d90bc592892ef501e76a7c53d21f89f1697322 | UNKNOWN |
| 알고리즘 | id-ecPublicKey | id-ecPublicKey | UNKNOWN |
| 곡선 | P-256 (prime256v1) | P-256 (prime256v1) | UNKNOWN |
| 키 크기 | 256 bit | 256 bit | UNKNOWN |
| 점 표현 | 비압축 EC 점 | 비압축 EC 점 | UNKNOWN |
| 공개키 점 | 65 B | 65 B | UNKNOWN |
| BIT STRING 내용 | 66 B | 66 B | UNKNOWN |
| 전체 SPKI | 91 B | 91 B | UNKNOWN |
| SPKI SHA-256 | 1896b4534c26edd396d4588aafbb99b968cb4168a4774b805d3b5be61f1c5e8f | 64928f744865740a8deba2d84b025c1f2475ffd7fe25e99f0760635ddfff3386 | UNKNOWN |

## 공통점과 차이

- **CONFIRMED**  두 말단은 같은 3개 확장 OID를 공유한다. 하드웨어 속성 SET은 A 265 B, B 354 B이며 공통 코드 8개는 CHIP, ECID, bmac, imei, meid, srnm, udid, wmac이다.
- **CONFIRMED**  B에는 BORD, bbcp, bbsn, emac이 추가된다. A에는 정수 0 구조와 OS 정보 확장이 더 있다. B에 보이지 않는 OS 필드를 모든 Apple 테스트 인증서의 공통 성질로 일반화하지 않았다.
- **NOT PRESENT**  A에서 BORD와 seid를, B에서 seid와 OS 확장을 찾지 못했다. 이는 두 파일에 한정된다.
- **UNKNOWN**  T2 Mac의 CHIP·BORD·ECID·주소·셀룰러 관련 필드의 유무, 길이 및 값은 모두 미확인이다. 모델 사양만으로 imei·meid 등을 NOT PRESENT로 표기하지 않았다.

| 필드 | A · iPhone 7 | B · Apple 테스트 | C · 현재 T2 |
| --- | --- | --- | --- |
| Basic Constraints · 2.5.29.19 | SEQUENCE · 2 B · 필수 | SEQUENCE · 2 B · 필수 | UNKNOWN |
| Key Usage · 2.5.29.15 | BIT STRING · 4 B · 필수 | BIT STRING · 4 B · 필수 | UNKNOWN |
| 하드웨어 속성 · 1.2.840.113635.100.10.1 | SET · 265 B · 비필수 | SET · 354 B · 비필수 | UNKNOWN |
| Apple 전용 정수 구조 · 1.2.840.113635.100.10.2 | SEQUENCE · 5 B · 비필수 | NOT PRESENT | UNKNOWN |
| OS 환경 정보 · 1.2.840.113635.100.8.7 | SEQUENCE · 23 B · 비필수 | NOT PRESENT | UNKNOWN |
| BORD | NOT PRESENT | INTEGER · 1 B | UNKNOWN |
| CHIP | INTEGER · 3 B · 0x8010 | INTEGER · 2 B · 0x7000 | UNKNOWN |
| ECID | INTEGER · 7 B | INTEGER · 4 B | UNKNOWN |
| bbcp | NOT PRESENT | INTEGER · 3 B | UNKNOWN |
| bbsn | NOT PRESENT | OCTET STRING · 4 B | UNKNOWN |
| bmac | OCTET STRING · 17 B | OCTET STRING · 17 B | UNKNOWN |
| emac | NOT PRESENT | OCTET STRING · 17 B | UNKNOWN |
| imei | OCTET STRING · 15 B | OCTET STRING · 15 B | UNKNOWN |
| meid | OCTET STRING · 14 B | OCTET STRING · 14 B | UNKNOWN |
| srnm | OCTET STRING · 12 B | OCTET STRING · 12 B | UNKNOWN |
| udid | OCTET STRING · 40 B | OCTET STRING · 40 B | UNKNOWN |
| wmac | OCTET STRING · 17 B | OCTET STRING · 17 B | UNKNOWN |
| seid | NOT PRESENT | NOT PRESENT | UNKNOWN |
| [1400] OS 버전 | OCTET STRING · 4 B · 12.1 | NOT PRESENT | UNKNOWN |
| [1403] OS 빌드 | OCTET STRING · 5 B · 16B92 | NOT PRESENT | UNKNOWN |

[전체 구조 및 서명](04_x509_analysis.md) · [공개키](05_public_key_analysis.md) · [확장 해석](06_extension_analysis.md)


[비교 화면](../index.html) · [전체 목차](../README.md)

## 근거

- [Library · iPhone 7 PEM](https://chatgpt.com/library?file_id=libfile_fde3_f-f560250430388191994e6a09ee0d8f3a_93061b397ee081918a4afe9e02dcb657&account_id=personal) — 개인 계정 원본. DER 분석 기준
- [Apple Security · ucrt.cer](https://github.com/apple-oss-distributions/Security/blob/db15acbe6a7f257a859ad9a3bb86097bfe0679d9/OSX/shared_regressions/si-20-sectrust-policies-data/ucrt.cer) — UniqueDeviceCert 검사용 말단
- [Apple Security · SecPolicy.c 4190–4237행](https://github.com/apple-oss-distributions/Security/blob/db15acbe6a7f257a859ad9a3bb86097bfe0679d9/OSX/sec/Security/SecPolicy.c#L4190-L4237) — SEP 루트 지문, 경로 길이, 중간 및 말단 OID, EC 최소 키 크기
- [Apple · Apple T2 보안 칩이 탑재된 Mac](https://support.apple.com/ko-kr/103265) — 대상 모델과 시스템 정보 확인 기준
