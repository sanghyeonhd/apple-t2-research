# 20  Intel T2의 UIK 공개키도 P-256 비압축 65바이트인가?

2026년 12월 22일 · MacBookPro15,1 · Intel T2 · macOS 15.7.4 (24G517)

**현재 Mac의 UIK 곡선과 실제 인코딩 길이는 각각 UNKNOWN이다.** 기존 iPhone 7 UCRT와 Apple 테스트 UCRT에서 P-256 비압축 65바이트를 재확인했다. 이 Mac의 공개 키체인에서 같은 형식의 인증서 3장은 모두 인증기관(CA) 인증서였다.

## Apple이 명시한 범위

- **DOCUMENTED** · [증명 프로세스 보안](https://support.apple.com/ko-kr/guide/security/sec97eb9e2f2/web)은 UIK 서명과 공개키에 대응하는 UCRT를 설명한다. 이 설명에는 Intel T2 UIK의 곡선 이름과 공개키의 전송 길이가 제시되지 않는다.
- **CONFIRMED** · [UCRT 정책](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/OSX/sec/Security/SecPolicy.c#L4193-L4211)은 EC 키 크기로 256을 설정한다. [정책 검사 코드](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/trust/trustd/SecPolicyServer.c#L1691-L1698)가 호출하는 [인증서 크기 검사 함수](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/OSX/sec/Security/SecCertificate.c#L5844-L5872)는 실제 키 크기가 최솟값 이상인지 비교한다. 따라서 이 조건만으로 P-256 하나를 지정할 수 없다. 이 코드는 인증서 검증 규칙이며 T2 UIK 발급 사양을 제시하지 않는다.
- **INFERRED** · P-256은 기존 표본과 위 조건에 부합하는 후보이다. [Apple의 앱용 Secure Enclave 키 설명](https://developer.apple.com/documentation/security/protecting-keys-with-the-secure-enclave)은 앱이 키를 생성하는 경우를 다룬다. 한편 [NIST 4756 문서 6쪽](https://csrc.nist.gov/CSRC/media/projects/cryptographic-module-validation-program/documents/security-policies/140sp4756.pdf#page=6)은 여러 곡선을 기술하며 [8쪽](https://csrc.nist.gov/CSRC/media/projects/cryptographic-module-validation-program/documents/security-policies/140sp4756.pdf#page=8)에는 T2가 시험 환경에 포함된다. 어느 자료도 이 Mac의 UIK가 실제로 선택한 곡선을 알려 주지 않는다.

## 65바이트를 판정하는 기준

[Apple의 공개키 출력 규격](https://developer.apple.com/documentation/security/seckeycopyexternalrepresentation%28_%3A_%3A%29)과 [RFC 5480](https://www.rfc-editor.org/rfc/rfc5480#section-2.2)에 따라 곡선과 점의 표현을 구분했다. P-256 비압축 점은 `04` 한 바이트와 X·Y 각 32바이트를 합쳐 **65바이트**다. 같은 곡선이라도 압축 여부나 공개키를 감싸는 구조에 따라 길이가 달라진다.

| 항목 | A · 기존 iPhone 7 | B · Apple 테스트 | C · 이 Mac의 UIK |
| --- | --- | --- | --- |
| 곡선 | P-256 | P-256 | UNKNOWN |
| 곡선 OID | 1.2.840.10045.3.1.7 | 1.2.840.10045.3.1.7 | UNKNOWN |
| 비압축 점 | 65 B | 65 B | UNKNOWN |
| BIT STRING 내용 | 66 B | 66 B | UNKNOWN |
| 공개키 정보 전체(SPKI) | 91 B | 91 B | UNKNOWN |

**CONFIRMED** · 두 표본의 인증서 원문에서 SPKI가 내보낸 DER과 일치하는지 확인하고 좌표를 분리하여 비압축 점과 일치하는지 검사했다. [기존 하드웨어 필드 분석](07_iphone7_vs_t2.md)에서 CHIP은 각각 0x8010, 0x7000이었다. 두 표본 모두 현재 T2에서 얻은 인증서가 아니다. [표본의 UIK 대응에 관한 한계](05_public_key_analysis.md)도 그대로 적용된다.

## 맥북에서 직접 검사한 결과

| 공개 키체인 | 검사 건수 | P-256·65 B | 그중 CA | 그중 CA가 아닌 인증서 |
| --- | ---: | ---: | ---: | ---: |
| 로그인 | 33 | 0 | 0 | 0 |
| 시스템 | 24 | 0 | 0 | 0 |
| 시스템 루트 | 154 | 3 | 3 | 0 |
| 합계 | 211 | 3 | 3 | 0 |

중복을 제외하면 209장이다. 다음 검사를 독립적으로 수행했다.

1. Node.js로 인증서의 명명된 곡선과 공개키 점, 원본 내 SPKI를 대조했다. 위 3장의 공개키는 서로 달랐고 A·B의 공개키와도 일치하지 않았다.
2. macOS의 [SecCertificateCopyKey](https://developer.apple.com/documentation/security/seccertificatecopykey%28_%3A%29)로 인증서 공개키를 가져와 EC 256비트 키의 외부 표현을 확인했다. 두 표본과 키체인 3건 모두 04로 시작하는 65바이트였다.
3. OpenSSL로 해당 곡선과 기본 제약의 CA 값을 확인했다. 공개 키체인에서 같은 형식을 가진 인증서 3장은 모두 CA로 확인됐다.

**해석 한계** · 공개키 형식은 키의 용도를 증명하지 않는다. 이 조사로 T2에 UIK가 없다고 판단할 수 없다. 실제 UIK로 연결되는 인증서나 공개키를 확인하지 못해 기기 내부의 표현과 전송 길이도 판정할 수 없다.

## 재검증과 조사 범위

프로젝트 폴더에서 `node references/check_public_curve.mjs`와 `/usr/bin/python3 -B references/check_public_curve_macos.py`를 실행하면 각 검사 집계를 확인할 수 있다. 두 번째 검사는 설치된 컴파일러로 임시 실행 파일을 만들고 검사 후 정리한다. 공개 인증서의 개별 사용자 정보나 좌표는 저장하지 않는다.

일반 사용자 권한으로 공개 인증서와 기존 표본만 열람했다. 별도 키 생성, 개인키·Keybag·보호 저장소·활성화 레코드 접근, 인증 요청 또는 설정 변경은 하지 않았다.

[실측 집계](../data/t2_uik_curve.json) · [공개키 검사](../references/check_public_curve.mjs) · [macOS 교차 검사](../references/check_public_curve_macos.py) · [Apple API 코드](../references/verify_public_curve.m) · [목차](../README.md) · [비교 화면](../index.html)
