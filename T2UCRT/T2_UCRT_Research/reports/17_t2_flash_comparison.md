# 17  NIST의 비휘발성 플래시와 T2 EEPROM은 같은 장치인가?

2026년 12월 22일 · MacBookPro15,1 · Intel T2 · macOS 15.7.4 (24G517)

| 질문 | 판정 | 핵심 근거 |
| --- | --- | --- |
| NIST 보안 정책의 플래시와 T2 EEPROM은 같은 물리적 장치인가? | **UNKNOWN** | 서로 다른 보안 저장 장치를 쓰는 여러 칩에 공통 블록도가 사용된다. |
| 이 플래시에 시동 전 활성화 인증서 원문이 저장되는가? | **UNKNOWN** | 공개된 플래시 용도에서 해당 인증서를 식별하지 못했다. |
| 이 플래시에 인증서 전체의 SHA-256이 저장되는가? | **UNKNOWN** | 해당 지문의 보관 위치를 밝힌 자료나 기기 출력이 없다. |

## 같은 도면을 여러 칩에 적용한다는 점이 중요하다

**CONFIRMED** · Apple이 NIST에 제출한 [보안 정책 5303의 8쪽 그림 1](https://csrc.nist.gov/CSRC/media/projects/cryptographic-module-validation-program/documents/security-policies/140sp5303.pdf#page=8)은 `Flash storage`를 SoC의 물리 경계와 암호화 모듈 경계 안에 표시한다. Secure Key Store와 연결된 이 블록에는 EEPROM, NAND, I²C 또는 개별 부품 식별자가 표시되지 않는다. [9쪽 시험 대상 표](https://csrc.nist.gov/CSRC/media/projects/cryptographic-module-validation-program/documents/security-policies/140sp5303.pdf#page=9)에는 Apple A10, A11, A12, T2가 함께 등장한다.

**DOCUMENTED** · [Apple의 Secure Enclave 기능 표](https://support.apple.com/ko-kr/guide/security/sec59b0b31ff/web)는 A10·A11·T2의 보안 저장 장치를 EEPROM으로 명시한다. A12에는 출시 시기에 따라 1세대 또는 2세대 보안 저장 장치 구성 요소가 표시된다. Apple은 Secure Enclave 전용의 비휘발성 저장 장치가 전용 I²C 버스로 연결된다고 설명한다.

**INFERRED** · 공통 도면에서 플래시의 위치는 읽을 수 있지만, 그 블록을 T2의 EEPROM과 일대일로 연결할 수는 없다. 서로 다른 부품이라고 단정할 근거도 부족하다. 같은 유형의 블록은 [4756의 7쪽](https://csrc.nist.gov/CSRC/media/projects/cryptographic-module-validation-program/documents/security-policies/140sp4756.pdf#page=7)과 [5307의 7쪽](https://csrc.nist.gov/CSRC/media/projects/cryptographic-module-validation-program/documents/security-policies/140sp5307.pdf#page=7)에서도 확인했다. [5025의 10쪽](https://csrc.nist.gov/CSRC/media/projects/cryptographic-module-validation-program/documents/security-policies/140sp5025.pdf#page=10)은 도면 비교에만 사용했다.

## 저장 항목을 대조한 결과

| 출처 | 문서가 설명하는 대상 |
| --- | --- |
| [5303의 7쪽](https://csrc.nist.gov/CSRC/media/projects/cryptographic-module-validation-program/documents/security-policies/140sp5303.pdf#page=7) · [34쪽 표 16과 본문](https://csrc.nist.gov/CSRC/media/projects/cryptographic-module-validation-program/documents/security-policies/140sp5303.pdf#page=34) | 비휘발성 플래시에 암호화된 클래스 D 키를 보관한다고 설명한다. 저장 영역 설명에서는 사용자 키 모음이 플래시에 보관되며 모듈만 접근할 수 있다고 밝힌다. [5307의 33쪽](https://csrc.nist.gov/CSRC/media/projects/cryptographic-module-validation-program/documents/security-policies/140sp5307.pdf#page=33)에도 같은 취지의 설명이 있다. |
| [Apple 데이터 보호 클래스](https://support.apple.com/ko-kr/guide/security/secb010e978a/web) · [용어 정의](https://support.apple.com/ko-kr/guide/security/aside/sec0183122de/1/web/1) | 클래스 D 키 보관과 관련해 언급되는 삭제 가능한 저장 장치(Effaceable Storage)는 NAND의 전용 영역이다. Apple은 macOS에서 해당 데이터 보호 클래스가 지원되지 않는다고 명시한다. 이 사실로 T2 내부 sepOS의 저장 방식을 결정할 수 없다. |
| [Apple T2 보안 개요 6쪽](https://www.apple.com/ca/mac/docs/Apple_T2_Security_Chip_Overview.pdf#page=6) · [15쪽](https://www.apple.com/ca/mac/docs/Apple_T2_Security_Chip_Overview.pdf#page=15) | 2018년 T2 설명서는 미디어 키 보관에 사용하는 삭제 가능한 저장 영역과 NAND를 설명한다. 이 미디어 키와 클래스 D 키, 활성화 인증서는 각각 구별해야 한다. |
| [Apple 활성화 잠금 보안](https://support.apple.com/ko-kr/guide/security/sec0f8dfd030/web) | 시동 전에 T2가 유효한 활성화 인증서의 존재를 확인한다. 원문이나 지문이 어느 저장 매체에 있는지 명시하지 않는다. |

네 보안 정책의 PDF 지문을 [이전 조사](16_t2_eeprom_evidence.md)와 대조한 후 본문을 다시 검색했다. EEPROM, I2C, NAND, Effaceable Storage, Activation, UCRT, Fingerprint 명칭은 추출 텍스트에서 확인되지 않았다. 그림은 별도로 확인했다. 문서의 범위는 해당 버전의 보안 모듈이다. 기기 전체에 저장된 모든 항목을 열거한 자료로 간주하지 않았다.

## 현재 Mac에서 직접 읽은 공개 정보

일반 사용자 권한으로 시스템 정보의 여섯 가지 유형을 전체 상세 수준으로 점검했다. 아래 수치는 출력 항목 수와 중첩된 항목을 포함한 고유 필드명 수다. 항목 수를 물리적 장치 수로 해석하지 않았다.

| 시스템 정보 | 항목 수 | 필드명 수 | 확인된 범위 |
| --- | ---: | ---: | --- |
| 하드웨어 | 1 | 17 | 관련 항목은 활성화 잠금 상태뿐이었다. |
| iBridge | 2 | 4 | T2를 확인했다. 보안 저장 매체의 식별 정보는 없었다. |
| NVMe | 1 | 23 | 일반 저장 장치의 연결·TRIM 관련 필드가 있었다. |
| 저장 장치 | 7 | 17 | SSD와 PCI 또는 NVMe 계열 프로토콜 표시를 확인했다. |
| SPI | 0 | 0 | 표시 항목이 없었다. 이 결과로 전용 I²C 장치의 존재 여부를 알 수 없다. |
| 기존 진단 | 1 | 3 | 활성화 인증서나 지문 필드가 없었다. |

**CONFIRMED** · 위 출력은 일반 저장 장치와 T2가 존재함을 보여준다. 보안 모듈 내부 플래시와 EEPROM을 연결하는 정보는 찾지 못했다. 현재 공개 정보로는 인증서가 저장되는지 또는 지문을 필요할 때 계산하는지도 구분할 수 없다.

플래시와 EEPROM의 내용을 직접 읽지 않았다. 보호 저장소, 활성화 레코드, 인증 토큰, 개인키에도 접근하지 않았다. 관리자 권한 사용, 재시동, 장치 설정 변경, 외부 인증 요청, 기기 식별정보 전송은 없었다.

[검증 데이터 및 문서별 페이지](../data/t2_flash_comparison.json) · [미확인 항목](09_unverified_items.md) · [목차](../README.md) · [비교 화면](../index.html)
