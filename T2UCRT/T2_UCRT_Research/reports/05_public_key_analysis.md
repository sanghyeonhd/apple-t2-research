# 05  UIK와 공개키 인코딩

**DOCUMENTED**  Apple 증명 서버는 UIK 서명을 확인하고 그 공개키와 대응하는 ucrt를 조회한다. 아래에서 측정한 것은 각 인증서에 포함된 공개키다. **UNKNOWN**  현재 Mac의 UIK와 대조할 기기 말단 인증서나 공개키를 이 범위에서 확보하지 못했다.

| 필드 | A · iPhone 7 | B · Apple 테스트 | C · 현재 T2 |
| --- | --- | --- | --- |
| 알고리즘 | id-ecPublicKey | id-ecPublicKey | UNKNOWN |
| 곡선 | P-256 (prime256v1) | P-256 (prime256v1) | UNKNOWN |
| 키 크기 | 256 bit | 256 bit | UNKNOWN |
| 점 표현 | 비압축 EC 점 | 비압축 EC 점 | UNKNOWN |
| 공개키 점 | 65 B | 65 B | UNKNOWN |
| BIT STRING 내용 | 66 B | 66 B | UNKNOWN |
| 전체 SPKI | 91 B | 91 B | UNKNOWN |
| SPKI SHA-256 | 1896b4534c26edd396d4588aafbb99b968cb4168a4774b805d3b5be61f1c5e8f | 64928f744865740a8deba2d84b025c1f2475ffd7fe25e99f0760635ddfff3386 | UNKNOWN |

## 256비트와 65바이트의 관계

A와 B의 id-ecPublicKey OID는 1.2.840.10045.2.1, 곡선 OID는 1.2.840.10045.3.1.7이다. P-256의 비압축 점은 형식 바이트 04 뒤에 X 32 B와 Y 32 B가 이어진다. 키 크기 256비트는 좌표 두 개를 직렬화한 전체 길이가 아니다.

- 점 데이터는 1 + 32 + 32 = 65 B다.
- BIT STRING 내용은 미사용 비트 개수 0을 나타내는 바이트를 포함해 66 B다. 태그와 길이를 더하면 68 B다.
- AlgorithmIdentifier DER 21 B와 BIT STRING DER 68 B를 감싸는 SEQUENCE 헤더가 2 B라서 SPKI는 91 B다.

두 SPKI를 원본 DER에서 읽은 뒤 OpenSSL이 내보낸 공개키 구조와 바이트 단위로 대조했다. OpenSSL pkey -pubcheck가 두 키를 모두 유효한 공개키로 판정했다. SPKI 지문이 서로 달라 두 표본의 실제 공개키는 다르다. 불필요한 식별값 노출을 줄이기 위해 좌표 원문을 재출력하지 않았다.

## 추론 한계

Leith의 iPhone 8 관측은 65 B UIKPub과 UCRT 공개키의 대응을 설명한다. A의 프로토콜상 역할은 이 관측 및 Apple 설명과 부합한다(**INFERRED**). 원 기기와의 실시간 대응은 검증하지 않았다. B는 형식 확인을 위한 회귀 테스트라 실물 UIK와의 연결을 주장할 수 없다. Apple 소스의 EC 최소 조건은 정확히 P-256만 허용한다는 의미가 아니며 T2 길이를 65 B로 단정할 수 없다.


[비교 화면](../index.html) · [전체 목차](../README.md)

## 근거

- [Apple · 증명 프로세스 보안](https://support.apple.com/ko-kr/guide/security/sec97eb9e2f2/web) — UIK 서명, 공개키와 ucrt의 대응 및 scrt 조회 관계
- [D. J. Leith · 저자 공개 PDF](https://github.com/doug-leith/poor-privacy-practices-of-the-apple-app-store/blob/471bb35f87502bdb5abb4e21eca19114460a4581/iphone_identifiers.pdf) — 2026-10-17 기술 보고서. 4·6·7쪽을 렌더링하고 텍스트와 대조
- [Apple Security · SecPolicy.c 4190–4237행](https://github.com/apple-oss-distributions/Security/blob/db15acbe6a7f257a859ad9a3bb86097bfe0679d9/OSX/sec/Security/SecPolicy.c#L4190-L4237) — SEP 루트 지문, 경로 길이, 중간 및 말단 OID, EC 최소 키 크기
- [IETF · RFC 5480](https://www.rfc-editor.org/rfc/rfc5480) — ECC 공개키 및 비압축 점 표현
- [IETF · RFC 5758](https://www.rfc-editor.org/rfc/rfc5758) — ECDSA SHA-2 알고리즘 식별자
