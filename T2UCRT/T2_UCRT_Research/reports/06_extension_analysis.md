# 06  확장 OID와 하드웨어 필드

## 말단 인증서별 확장

| 필드 | A · iPhone 7 | B · Apple 테스트 | C · 현재 T2 |
| --- | --- | --- | --- |
| Basic Constraints · 2.5.29.19 | SEQUENCE · 2 B · 필수 | SEQUENCE · 2 B · 필수 | UNKNOWN |
| Key Usage · 2.5.29.15 | BIT STRING · 4 B · 필수 | BIT STRING · 4 B · 필수 | UNKNOWN |
| 하드웨어 속성 · 1.2.840.113635.100.10.1 | SET · 265 B · 비필수 | SET · 354 B · 비필수 | UNKNOWN |
| Apple 전용 정수 구조 · 1.2.840.113635.100.10.2 | SEQUENCE · 5 B · 비필수 | NOT PRESENT | UNKNOWN |
| OS 환경 정보 · 1.2.840.113635.100.8.7 | SEQUENCE · 23 B · 비필수 | NOT PRESENT | UNKNOWN |

길이는 바깥 OCTET STRING의 내용인 extnValue 기준이다. critical이 생략된 확장은 기본값 false다. 표에서 ‘필수’는 critical=true라는 뜻이다. 검증기가 이 확장을 이해하고 처리하지 못하면 인증 경로를 거부해야 한다. 이 표시만으로 다른 모든 인증서에도 같은 확장이 있어야 한다고 판단할 수는 없다. 두 표본의 Basic Constraints는 빈 SEQUENCE(30 00)이고 CA는 false다. Key Usage의 비트열은 두 표본 모두 digitalSignature, nonRepudiation, keyEncipherment, dataEncipherment를 나타낸다. 비트 선언 자체는 실제 사용의 증거가 아니다.

## 하드웨어 속성의 내부 구조

1.2.840.113635.100.10.1는 실제 두 표본에서 SET으로 시작한다. SET 안의 각 PRIVATE 태그 번호는 4자 이름의 바이트를 큰 자리부터 읽은 정수와 일치한다. 각 태그 안의 SEQUENCE는 IA5String 이름 4 B와 INTEGER 또는 OCTET STRING 값을 담는다. 일부 사전의 포괄적 sequence 설명보다 실측 DER 구조를 우선했다.

| 필드 | A · iPhone 7 | B · Apple 테스트 | C · 현재 T2 |
| --- | --- | --- | --- |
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

길이는 값의 내용만 센 것이다. CHIP 0x8010은 DER에서 양수 부호를 보존하는 선행 00 때문에 3 B이며 0x7000은 2 B다. ECID는 두 표본 모두 INTEGER이지만 내용 길이가 각각 7 B와 4 B다. bmac·wmac 값 길이 17 B는 인코딩된 문자열 크기이며 원시 MAC 주소 길이로 해석하지 않는다. seid는 두 말단에서 모두 NOT PRESENT다. 한 표본에서의 부재를 제품군 전체에 적용할 수 없다.

## Apple 전용 정수 및 OS 정보

A의 1.2.840.113635.100.10.2는 30 03 02 01 00, 즉 SEQUENCE 안의 INTEGER 0이다. 정수의 정책적 의미는 UNKNOWN이다. 1.2.840.113635.100.8.7는 23 B의 SEQUENCE이며 문맥 태그 안에서 다음 값을 읽었다.

| 필드 | A · iPhone 7 | B · Apple 테스트 | C · 현재 T2 |
| --- | --- | --- | --- |
| [1400] OS 버전 | OCTET STRING · 4 B · 12.1 | NOT PRESENT | UNKNOWN |
| [1403] OS 빌드 | OCTET STRING · 5 B · 16B92 | NOT PRESENT | UNKNOWN |

태그 번호와 데이터는 CONFIRMED다. 버전·빌드라는 명칭은 기존 기록 및 문자열 형식과 대조한 해석이다. B의 두 확장 부재는 NOT PRESENT, C는 UNKNOWN이다. [OID 사전](../data/oid_dictionary.json)과 [인증서별 상세 길이](../data/comparison.json)에 원자료 위치와 명칭 근거를 구분했다.


[비교 화면](../index.html) · [전체 목차](../README.md)

## 근거

- [Library · iPhone 7 PEM](https://chatgpt.com/library?file_id=libfile_fde3_f-f560250430388191994e6a09ee0d8f3a_93061b397ee081918a4afe9e02dcb657&account_id=personal) — 개인 계정 원본. DER 분석 기준
- [Apple Security · ucrt.cer](https://github.com/apple-oss-distributions/Security/blob/db15acbe6a7f257a859ad9a3bb86097bfe0679d9/OSX/shared_regressions/si-20-sectrust-policies-data/ucrt.cer) — UniqueDeviceCert 검사용 말단
- [Apple Security · SecPolicy.c 4190–4237행](https://github.com/apple-oss-distributions/Security/blob/db15acbe6a7f257a859ad9a3bb86097bfe0679d9/OSX/sec/Security/SecPolicy.c#L4190-L4237) — SEP 루트 지문, 경로 길이, 중간 및 말단 OID, EC 최소 키 크기
- [Apple Security · BAA 별도 표본](https://github.com/apple-oss-distributions/Security/blob/db15acbe6a7f257a859ad9a3bb86097bfe0679d9/OSX/shared_regressions/si-20-sectrust-policies-data/baa_ucrt_leaf.cer) — Basic Attestation User Sub CA1 발급. 하드웨어 OID를 공유하는 별도 증명서
- [apple-knowledge · PKI 사전](https://github.com/hack-different/apple-knowledge/blob/d4ae0dd9cc167c485ba8c7a6a255763dd00f6e7c/_data/pki.yaml) — 비공식 OID 명칭 대조. 자료형은 실제 DER 우선
- [D. J. Leith · 저자 공개 PDF](https://github.com/doug-leith/poor-privacy-practices-of-the-apple-app-store/blob/471bb35f87502bdb5abb4e21eca19114460a4581/iphone_identifiers.pdf) — 2026-10-17 기술 보고서. 4·6·7쪽을 렌더링하고 텍스트와 대조
- [IETF · RFC 5280](https://www.rfc-editor.org/rfc/rfc5280) — X.509 구조 및 필수 확장 처리
