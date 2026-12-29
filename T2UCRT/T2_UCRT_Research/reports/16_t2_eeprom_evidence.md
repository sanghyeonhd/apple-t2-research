# 16  T2 EEPROM에 활성화 인증서나 지문이 있는가?

2026년 12월 22일 · MacBookPro15,1 · Intel T2 · macOS 15.7.4 (24G517)

**인증서 원문의 저장 여부와 SHA-256 지문의 저장 여부는 각각 UNKNOWN이다.** 현재 Mac에서 일반 사용자가 두 항목의 EEPROM 저장 여부를 확인할 수 있는 공개 읽기 전용 기능은 찾지 못했다. EEPROM의 실제 내용은 읽지 않았다.

## Apple이 명시한 내용

- **DOCUMENTED** · [Secure Enclave의 비휘발성 보안 저장 장치와 기능 표](https://support.apple.com/ko-kr/guide/security/sec59b0b31ff/web)는 T2의 보안 저장 장치로 EEPROM을 명시한다. [영문 설명](https://support.apple.com/en-gb/guide/security/sec59b0b31ff/web)에서도 이 EEPROM에 직접 접근할 수 있는 주체는 Secure Enclave로 한정된다. Apple은 비휘발성 보안 저장 장치가 사용자 데이터 암호화 키의 기반이 되는 무작위 데이터인 엔트로피를 보관한다고 설명한다.
- **DOCUMENTED** · [활성화 잠금 보안](https://support.apple.com/ko-kr/guide/security/sec0f8dfd030/web)에서 T2 펌웨어가 확인하는 것은 유효한 활성화 인증서의 존재다. 그 확인에 쓰이는 원문이나 지문의 저장 위치는 제시하지 않는다.
- **DOCUMENTED** · [Apple Silicon의 LocalPolicy 파일 설명](https://support.apple.com/ko-kr/guide/security/secc745a0845/web)에 나오는 `lpnh`는 재전송 방지에 쓰이는 값인 LPN의 **SHA-384**다. 이 설명은 Intel T2의 활성화 인증서 SHA-256에 대한 근거로 사용할 수 없다.

EEPROM에 직접 접근할 수 있는 주체와 macOS에 공개되는 정보의 범위는 별개다. 펌웨어가 저장 사실을 증명하는 정보를 제공한다면 간접 확인이 가능하겠지만, 조사한 공개 인터페이스에서는 그런 항목을 찾지 못했다.

## Apple의 NIST 보안 정책에서 확인한 범위

[Apple T2 보안 칩 인증 목록](https://support.apple.com/ko-kr/guide/certifications/apc3225ccbd21/web)에서 보안 키 저장소 모듈에 연결된 NIST 문서 4건을 대조했다. 표의 페이지는 PDF 기준이다.

| NIST 문서 | 적용 기종 확인 | 비휘발성 플래시 관련 내용 |
| --- | --- | --- |
| [4756](https://csrc.nist.gov/CSRC/media/projects/cryptographic-module-validation-program/documents/security-policies/140sp4756.pdf#page=6) | 7~8쪽에 T2 명시 | 6쪽에 클래스 D 키와 암호화된 키 모음 보관 |
| [5025](https://csrc.nist.gov/CSRC/media/projects/cryptographic-module-validation-program/documents/security-policies/140sp5025.pdf#page=9) | 추출 본문에서 T2 명칭 미확인 | 9쪽에 암호화된 클래스 D 키 보관. T2 직접 근거에서는 제외 |
| [5307](https://csrc.nist.gov/CSRC/media/projects/cryptographic-module-validation-program/documents/security-policies/140sp5307.pdf#page=6) | 8~9쪽에 T2 명시 | 6쪽에 암호화된 클래스 D 키 보관 |
| [5303](https://csrc.nist.gov/CSRC/media/projects/cryptographic-module-validation-program/documents/security-policies/140sp5303.pdf#page=7) | [9쪽의 시험 환경](https://csrc.nist.gov/CSRC/media/projects/cryptographic-module-validation-program/documents/security-policies/140sp5303.pdf#page=9)에 T2 명시 | 7쪽에 암호화된 클래스 D 키 보관 |

**CONFIRMED** · 네 문서의 추출 텍스트에서 EEPROM, Activation, UCRT, UIK, User Identity Certificate, Fingerprint 표현을 찾지 못했다. 5303의 7쪽과 9쪽은 원본 페이지에서도 확인했다. 이 문서의 플래시를 T2의 EEPROM과 동일한 저장 영역으로 볼 근거는 확인되지 않았다.

보안 정책은 특정 버전의 암호화 모듈에 관한 검증 자료다. T2 전체의 저장 항목 목록을 제공하지 않으며, 현재 Mac의 설치 빌드와 같은 버전임을 전제하지 않았다. 따라서 이 문서에 인증서가 언급되지 않았다는 이유로 저장되지 않는다고 판정할 수 없다.

## 이 Mac의 읽기 전용 검사

| 검사 | 관측 결과 |
| --- | --- |
| 시스템 정보 51개 유형 | EEPROM, Secure Enclave 저장 항목, 활성화 인증서 및 지문을 직접 나타내는 전용 유형명은 없었다. |
| 하드웨어와 T2 컨트롤러 | 하드웨어의 17개 필드 중 관련 필드는 `activation_lock_status` 하나였다. T2 출력 두 건의 필드 4종에도 EEPROM 원문이나 지문은 없었다. |
| 시스템 정보의 기존 진단 항목 | 이름, 마지막 실행 시점, 결과라는 필드 3종만 확인했다. 재시동이 필요한 [Apple 진단](https://support.apple.com/ko-kr/102550)을 새로 실행하지 않았다. |
| macOS SDK 15.5 및 26.2 | 공개 헤더·모듈 파일 9,103개와 10,372개에서 EEPROM, 보안 저장 장치, 활성화 인증서와 관련 지문을 나타내는 명칭을 검색했다. 일치 0건, 읽기 오류 0건이었다. 대조용 `SecCertificateCopyData`는 양쪽에 있었다. |

[앞선 키체인 검사](15_t2_activation_storage.md)에서는 공개 인증서 211건의 지문 계산이 정확함을 확인했다. 설령 키체인과 펌웨어에서 같은 지문이 관측돼도 그 값만으로 EEPROM에 원문이 저장되는지, 지문만 저장되는지, 필요할 때 계산되는지 구분할 수 없다. 저장 위치와 형식을 직접 명시하는 자료나 기기 출력이 있어야 판정할 수 있다.

일반 사용자 권한으로 공개 정보만 조회했다. EEPROM·보호 저장소·개인키·활성화 레코드·토큰에 접근하지 않았다. 설정 변경, 재시동, 기기 인증 요청, 기기 고유정보 전송은 없었다.

[검증 데이터와 NIST 문서 지문](../data/t2_eeprom_evidence.json) · [미확인 항목](09_unverified_items.md) · [전체 목차](../README.md) · [비교 화면](../index.html)
