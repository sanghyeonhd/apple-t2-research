# 01  이전 조사와 이번 검증의 경계

**CONFIRMED**  2026년 12월 22일의 「T2 UCRT인증서 및 UIK키 조사」를 ChatGPT 공식 대화 기록에서 직접 읽었다. 독립 대화이며 연결된 프로젝트 ID는 없었다. 연구 표식, PEM·JSON 파일명, 발급자, 대화 제목 및 모델·공개키 문구 등 요청한 검색어 7개를 대화에서 대조했다. 공식 웹 전역 검색에서 연구 표식으로 Library 파일을 찾아 제공된 세 링크와 대조했다.

[무결성 보고서](../references/integrity_report.md)에서 PEM 원본은 일치했다. JSON과 HTML은 웹 미리보기에서 파일명과 내용 일부를 확인했고 Chrome 다운로드 기록에 두 파일 모두 차단으로 표시됐다. 로컬 보고서와 비교 데이터는 PEM·공개 자료로 새로 작성했다.

## 이전 결론의 재검증

- **RECONSTRUCTED**  iPhone 7, iPhone9,1, T8010이라는 기종 귀속은 기존 대화와 그 대화의 GitHub 경로에 근거한다. 이번 조사에서 해당 진단 로그나 활성화 레코드는 수집하지 않았다.
- **CONFIRMED**  저장된 PEM에서 CHIP 0x8010, 12.1, 16B92, 말단 발급자, 65 B 공개키 및 확장 5개가 확인됐다. Apple 테스트 표본은 CHIP 0x7000과 확장 3개다.
- **DOCUMENTED**  Apple Silicon의 UCRT 근거를 Apple LocalPolicy 문서에서 확인했다. 일반 증명 절차와 특정 T2 기기에서 볼 수 있는 인증서 범위를 구별했다.
- **UNKNOWN**  이전에 확인되지 않았던 T2 말단 및 UIK 공개키는 이번 공개 키체인 조사에서도 식별하지 못했다. 기존 Codex용 요청에 있던 장비·권한 제한을 유지했다.

## Leith 논문 4·6·7쪽

대학 링크는 웹에서 열리지 않았고 로컬 HTTPS 연결도 시간 초과됐다. 이전 캡처 설명이 가리킨 저자 GitHub의 2026년 10월 17일자 10쪽 판본을 내려받아 세 쪽 전체를 새로 렌더링하고 텍스트와 대조했다. 과거 PNG 파일과의 바이트 동일성은 검증하지 않았다. 표본은 iPhone 8, iOS 16.7.11이다.

| 쪽 | 표시 내용 | 해석 범위 |
| --- | --- | --- |
| 4 · Listing 1 | UniqueDeviceCertificate 항목 2,163 B PEM, FDRDC-UCRT-SUBCA, 2026-02-17~24 | 값을 생략한 요약이다. 2,163 B를 단일 DER 길이로 볼 수 없다. |
| 6 · Listing 3 | UIKPub 65 B와 해당 UCRT 키의 대응 | 값 일부 생략. 논문에 같이 나오는 다른 공개키와 구별한다. |
| 7 · Listing 4 | BAA 인증서 확장의 SET과 PRIVATE 태그 예시 | 논문 비교 대상 UCRT에는 BORD가 추가되지만 이번 A에는 없다. |

논문 제목은 *Device And User Identifiers In iPhone Network Traffic: Activation, Attestation And Anisette*이다. 서로 다른 기기·발급 시점·인증서 용도를 합쳐 하나의 고정 규격으로 해석하지 않았다.


[비교 화면](../index.html) · [전체 목차](../README.md)

## 근거

- [기존 ChatGPT 연구 대화](https://chatgpt.com/c/6b29fa96-2af8-83ec-a66d-30f7453ca416) — 관련 대화와 이전 분석·캡처 설명·후속 요청을 직접 확인. 개인 계정 필요
- [Library · iPhone 7 PEM](https://chatgpt.com/library?file_id=libfile_fde3_f-f560250430388191994e6a09ee0d8f3a_93061b397ee081918a4afe9e02dcb657&account_id=personal) — 개인 계정 원본. DER 분석 기준
- [이전 대화에 기록된 GitHub 출처](https://github.com/emtee40/pegasus_spyware_detection_utils_ios_aos/blob/b5f2e057d5a589d22dbabe4cf119646c970ccada/iOS_Legacy_Data_Analysis/_iPhone9,1_12.1_Wed-Nov-28-2018-12_11_42-CST/DiagnosticLogs/sysdiagnose/sysdiagnose_2018.11.28_12-10-54-0600_iPhone_OS_iPhone_16B92/logs/MobileActivation/ucrt_oob_response.txt#L16-L34) — iPhone9,1 및 원본 경로에 대한 전사 기록. 활성화 관련 로그는 수집하지 않음
- [D. J. Leith · 저자 공개 PDF](https://github.com/doug-leith/poor-privacy-practices-of-the-apple-app-store/blob/471bb35f87502bdb5abb4e21eca19114460a4581/iphone_identifiers.pdf) — 2026-10-17 기술 보고서. 4·6·7쪽을 렌더링하고 텍스트와 대조
- [Trinity College Dublin · 대학 서버 판본](https://www.scss.tcd.ie/doug.leith/pubs/iphone_identifiers.pdf) — 웹 도구 접근 실패 및 로컬 HTTPS 연결 시간 초과. 저자 GitHub 판본 사용
- [Apple Security · UniqueDeviceCert 테스트](https://github.com/apple-oss-distributions/Security/blob/db15acbe6a7f257a859ad9a3bb86097bfe0679d9/OSX/shared_regressions/si-20-sectrust-policies-data/PinningPolicyTrustTest.plist#L2059-L2105) — Leaf·Intermediates·Anchors와 양성 테스트의 루트 해시
- [Apple · 증명 프로세스 보안](https://support.apple.com/ko-kr/guide/security/sec97eb9e2f2/web) — UIK 서명, 공개키와 ucrt의 대응 및 scrt 조회 관계
- [Apple · LocalPolicy 서명 키 생성 및 관리](https://support.apple.com/ko-kr/guide/security/sec1f90fbad1/web) — Apple Silicon의 UIK와 UCRT, 정책 제약, OIK와 OIC 구별
