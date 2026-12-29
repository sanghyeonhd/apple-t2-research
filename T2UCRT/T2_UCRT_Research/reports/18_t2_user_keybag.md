# 18  사용자 Keybag에 T2 활성화 인증서나 지문이 있는가?

2026년 12월 22일 · MacBookPro15,1 · Intel T2 · macOS 15.7.4 (24G517)

**Apple이 공개한 사용자 Keybag 형식과 NIST 5303에는 T2 활성화 인증서 원문이나 그 SHA-256 지문을 보관하는 필드가 명시돼 있지 않다.** 이 Mac의 실제 포함 여부는 두 항목 모두 **UNKNOWN**이다. 공개 문서의 필드 목록을 검토했으며 기기의 Keybag 내용은 읽지 않았다.

## 34쪽의 ‘저장된다’는 표현이 가리키는 대상

[NIST 5303의 34쪽](https://csrc.nist.gov/CSRC/media/projects/cryptographic-module-validation-program/documents/security-policies/140sp5303.pdf#page=34) 제9.1절은 사용자 키 모음 자체가 플래시에 보관된다고 설명한다. 개별 인증서가 이 모음 안에 들어 있는지는 설명하지 않는다. [35~37쪽 제9.4절](https://csrc.nist.gov/CSRC/media/projects/cryptographic-module-validation-program/documents/security-policies/140sp5303.pdf#page=35)의 표에서는 사용자 키 모음에 대해 A, C, AK, AKU, CK, CKU 클래스의 AES 키와 암호화된 플래시 보관을 확인했다. 이 표는 검증 대상 모듈이 관리하는 보안 매개변수를 설명하므로 모든 메타데이터 필드를 열거한 것으로 볼 수 없다.

[Apple T2 보안 인증 목록](https://support.apple.com/ko-kr/guide/certifications/apc3225ccbd21/web)은 5303을 macOS 14 Sonoma용 sepOS에 연결한다. 현재 Mac은 macOS 15.7.4다. 검증 자료만으로 이 기기에 설치된 버전의 실제 내용을 확인할 수는 없다.

## 지문이나 UIK로 오인하기 쉬운 항목

[Apple의 데이터 보호용 Keybag 설명](https://support.apple.com/ko-kr/guide/security/sec6483d5760/web)과 [용어집의 keybag 항목](https://support.apple.com/ko-kr/guide/security/sec93292bfa6/web)에서 사용자 키 모음의 주된 역할은 보호된 클래스 키를 관리하는 것이다.

| 문서에 나오는 항목 | 문서에서 확인한 의미 |
| --- | --- |
| 서명된 Keybag 헤더의 HMAC | Keybag의 인증·무결성에 관계된 값이다. 특정 X.509 인증서 원문의 SHA-256을 가리킨다는 설명은 없다. |
| 비대칭 클래스의 공개키 | 해당 데이터 보호 클래스에 속한 공개키다. 이를 UIK에 대응하는 공개키로 식별할 근거가 없다. |
| [5303의 16쪽 SHA-256](https://csrc.nist.gov/CSRC/media/projects/cryptographic-module-validation-program/documents/security-policies/140sp5303.pdf#page=16) | 표 9에서 난수 생성에 쓰는 물리적 엔트로피의 처리에 사용된다. |
| [30쪽](https://csrc.nist.gov/CSRC/media/projects/cryptographic-module-validation-program/documents/security-policies/140sp5303.pdf#page=30) 및 [39쪽](https://csrc.nist.gov/CSRC/media/projects/cryptographic-module-validation-program/documents/security-policies/140sp5303.pdf#page=39)의 HMAC-SHA256 | 모듈 펌웨어의 무결성 확인과 자체 시험을 설명한다. |

**CONFIRMED** · NIST 보안 정책 4756, 5025, 5303, 5307의 PDF 지문을 기존 조사와 대조하고 본문을 재검색했다. 5303에서 SHA-256 표기가 나타난 세 페이지는 원본 페이지로 확인했다. 네 문서의 추출 텍스트에서 활성화 인증서, UCRT, UIK 또는 인증서 지문을 사용자 키 모음과 연결하는 근거를 찾지 못했다. 이전에 검토한 [플래시와 EEPROM의 관계](17_t2_flash_comparison.md)도 미확인 상태다.

## 현재 Mac에서 읽기 전용으로 확인한 범위

- **시스템 정보** · 51개 유형의 이름과 하드웨어, T2, 진단, NVMe, 저장 장치의 세부 필드명을 검색했다. 관련 필드는 `activation_lock_status` 하나였고 Keybag 구성 정보는 없었다.
- **macOS 보안 도구** · `security`의 명령 목록과 인증서 조회 도움말을 확인했다. [키체인](https://support.apple.com/ko-kr/guide/security/secb0694df1a/web)에서 조회 가능한 공개 인증서의 지문은 확인할 수 있다. [이전 공개 인증서 211건 검사](15_t2_activation_storage.md)만으로 사용자 Keybag에 무엇이 들어 있는지 알 수 없다.
- **공개 SDK** · macOS 15.5와 26.2의 헤더·모듈 19,475개를 검색했다. 두 SDK에서 KeyBag을 포함하는 헤더는 각각 두 개였다. `oidsattr.h`에는 [PKCS #12](https://www.rfc-editor.org/rfc/rfc7292#section-4.2) 관련 식별자, `cssmapple.h`에는 CSSM 관련 상수가 있었다. 이 중 기기의 사용자 키 모음에 활성화 인증서가 있는지 반환하는 선언은 찾지 못했다.

이 결과는 실제 Keybag에 해당 필드가 없다는 판정과 구별된다. Keybag 파일, 보호 저장소, 개인키, 활성화 레코드 및 토큰에 접근하지 않았다. 권한 상승, 재시동, 설정 변경, 기기 인증 요청, 기기 고유정보 전송도 없었다.

[실측 데이터와 문서별 일치 페이지](../data/t2_user_keybag.json) · [미확인 항목](09_unverified_items.md) · [전체 목차](../README.md) · [비교 화면](../index.html)
