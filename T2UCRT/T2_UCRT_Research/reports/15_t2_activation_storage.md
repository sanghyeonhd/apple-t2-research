# 15  T2 활성화 인증서의 저장 위치와 SHA-256 조회

2026년 12월 22일 · MacBookPro15,1 · Intel x86_64 · Apple T2 · macOS 15.7.4 (24G517)

**이 Mac의 시동 전 활성화 인증서가 저장되는 정확한 위치, 인증서 원문, SHA-256 지문은 모두 UNKNOWN이다.** T2의 검증 절차와 보안 저장 장치의 종류는 공식 문서에서 확인했다. 두 사실을 연결해 인증서의 위치를 특정할 근거는 찾지 못했다.

## Apple이 공개한 저장 정보

| 확인한 내용 | 해석 범위 |
| --- | --- |
| [활성화 잠금 보안](https://support.apple.com/ko-kr/guide/security/sec0f8dfd030/web) | T2 펌웨어가 시동 전 유효한 활성화 인증서의 존재를 확인한다. UEFI는 T2에 활성화 상태를 조회한다. 미활성 상태에서는 복구용 OS가 활성화 서버에 인증서를 요청한다. T2 단락에 보관 매체, 파일 경로, 지문 반환 기능은 명시되지 않았다. |
| [Secure Enclave 기능 표](https://support.apple.com/ko-kr/guide/security/sec59b0b31ff/web) · [영문](https://support.apple.com/en-gb/guide/security/sec59b0b31ff/web) | T2의 보안 저장 장치 항목은 EEPROM이다. Apple은 Secure Enclave가 이 저장 장치에 독점적으로 접근한다고 설명한다. 어떤 인증서가 여기에 저장되는지 이 표에서 특정할 수 없다. |
| [Intel 기반 Mac 시동 절차](https://support.apple.com/ko-kr/guide/security/sec5d0fab7c6/web) | T2 메모리에 매핑된다고 명시된 대상은 검증된 UEFI 펌웨어 이미지다. 이 설명으로 활성화 인증서의 보관 위치를 알 수 없다. |
| [Apple Silicon LocalPolicy](https://support.apple.com/ko-kr/guide/security/sec1f90fbad1/web) | 서버가 `ucrt`를 보관하고 기기에 반환하는 절차를 설명한다. 해당 설명은 Intel T2의 로컬 저장 위치를 알려 주지 않는다. |

**DOCUMENTED** · 활성화 잠금 문서의 Apple Silicon 단락에 나오는 보안 저장 장치의 해시는 LocalPolicy 재전송 방지 확인용이다. 이를 T2의 활성화 인증서 SHA-256으로 간주할 근거가 없다.

## 현재 Mac에서 인증서 원문과 지문을 직접 대조한 결과

**CONFIRMED** · [키체인 인증서 열람](https://support.apple.com/ko-kr/guide/keychain-access/kyca15178/mac) 범위에서 일반 사용자로 검사했다. [Apple 도구 설명](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/SecurityTool/macOS/security.1#L846-L888) 및 [공개 구현](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/SecurityTool/macOS/keychain_find.c#L736-L804)과 설치된 명령의 도움말을 확인했다.

1. `security find-certificate -a -p`가 반환한 공개 인증서를 PEM에서 DER로 디코딩하고 **인증서 전체**의 SHA-256을 계산했다.
2. 같은 키체인에서 `security find-certificate -a -Z`가 출력한 SHA-256과 중복 횟수까지 대조했다. 키체인의 지문과 원문은 메모리에서만 비교했다.
3. 발급자·주체, 인증서 텍스트, UCRT 관련 확장, 기존 비교 표본 7장의 지문을 확인했다. [UCRT와의 동일성](14_t2_activation_identity.md)도 미확정이므로 해당 확장만으로 후보를 배제하지 않았다.

| 공개 인증서 조회 범위 | DER 해석 | SHA-256 일치 | 이름·확장·표본 일치 후보 |
| --- | ---: | ---: | ---: |
| 로그인 | 33 | 33 | 0 |
| 시스템 | 24 | 24 | 0 |
| 시스템 루트 | 154 | 154 | 0 |
| 합계 | 211 | 211 | 0 |

SHA-256 기준으로 중복을 제외하면 **209장**이다. 일반 공개 인증서의 지문을 읽고 독립적으로 검증할 수 있었다. 어느 지문도 이 Mac의 활성화 인증서에 귀속시킬 수 없었다. 이름이나 표지가 다른 인증서가 있을 가능성은 남는다.

## 키체인 이외의 확인 범위

- **시스템 정보** · 하드웨어와 T2 컨트롤러의 간략·전체 출력을 대조했다. 관련 필드는 전체 출력의 `activation_lock_status` 하나였다. 잠금 상태만으로 인증서 지문을 계산할 수 없다.
- **IOService** · 공개 속성명 후보 11개에 대한 조회 결과가 없었다. 대조용 `model`은 조회됐다. 후보명은 조사자가 정했으며 다른 이름이나 비공개 인터페이스까지 판단하지 않는다.
- **macOS SDK** · 15.5와 26.2의 공개 헤더 및 모듈 파일 19,475개에서 기존 활성화 인증서나 지문을 반환하는 명칭은 확인하지 못했다. 두 SDK에서 일반 인증서용 `SecCertificateCopyData` 선언은 확인했다.
- **인증서 파일** · 바탕화면·문서·다운로드의 Spotlight 색인에서 관련 이름을 가진 CER·CRT·DER 파일을 검색했다. 프로젝트 밖의 2건은 `FDRDC-UCRT-SUBCA.der`와 `TEST UCRT ATTESTATION ROOT CA.der`였다. [기존 공개 자료](11_local_followup.md)와 두 지문이 일치했고 모두 CA였다. 같은 질의에서 프로젝트 내 알려진 인증서 4개가 누락돼 색인 검색만으로 부재를 판정할 수 없다.

검사 대상은 기기의 일반 공개 정보와 공개 인증서로 한정했다. 보호 저장소, 활성화 레코드, 인증 토큰 및 개인키에 접근하지 않았다. 보안 설정 변경, 관리자 권한 사용, 재시동이나 활성화 요청도 없었다. 기기 고유값은 외부로 전송하지 않았다.

[검증 집계 및 검색 범위](../data/t2_activation_storage.json) · [미확인 항목](09_unverified_items.md) · [전체 목차](../README.md) · [비교 화면](../index.html)
