# 11  현재 Mac에서 추가 확인한 결과

**2026년 12월 22일 · MacBookPro15,1 · macOS 15.7.4 (24G517)**

공개 자료에서 이 Mac의 UCRT나 UIK 공개키를 확인하지 못했다. **UNKNOWN**을 유지한다. 이 Mac에 저장된 공개 인증서와 이 Mac에 발급된 인증서를 구별했다.

## 새로 확인한 로컬 인증서

다운로드·바탕화면·문서 폴더에서 UCRT, UIKPub, UIKPublicKey, UniqueDeviceCert, FDRDC, T8012, SEP Root CA 관련 인증서 파일명을 Spotlight로 검색했다. 기존 결과 폴더와 이미 받은 iPhone 7 PEM을 제외한 9개 파일이 모두 바탕화면의 apple-knowledge 공개 자료에 있었다. 색인에 포함되지 않은 파일까지 검색됐다고 볼 수는 없다.

| 인증서 | 파일 수 | 판정 |
| --- | ---: | --- |
| FDRDC-UCRT-SUBCA | 2 | 기존 iPhone 7 검증용 중간 CA와 DER 지문 일치 |
| SEP Root CA | 2 | 기존 SEP 루트와 DER 지문 일치 |
| T8012-TssLive-ManifestKey-RevA-DataCenter | 1 | 기존 보안 시동 인증서와 DER 지문 일치 |
| FDR-DC-SSL-ROOT | 2 | CA 인증서 |
| TEST UCRT ATTESTATION ROOT CA | 2 | 테스트용 CA 인증서 |

**CONFIRMED**  PEM과 DER의 중복을 제외하면 5장이다. 같은 폴더에서 [공개 저장소 고정 커밋](https://github.com/hack-different/apple-knowledge/tree/d4ae0dd9cc167c485ba8c7a6a255763dd00f6e7c/_data/certificates/apple)과 파일 내용이 일치한 인증서 216개를 추가로 분류했다. 9개 중 DER 사본은 이 집계에도 들어가며 합산하지 않는다. DER 기준 고유 인증서는 215장이었다. 일부 확장을 OpenSSL이 해석하는 중 경고가 있어 216개 원문에서 OID의 DER 인코딩도 별도로 대조했다. UCRT 하드웨어 속성 1.2.840.113635.100.10.1과 정수 확장 1.2.840.113635.100.10.2는 모두 0건, 중간 CA 표지 1.2.840.113635.100.6.44는 FDRDC-UCRT-SUBCA 1건이었다. 이 결과는 해당 공개 자료에 한정된다.

별도로 [Apple Security 회귀 테스트](https://github.com/apple-oss-distributions/Security/tree/db15acbe6a7f257a859ad9a3bb86097bfe0679d9/OSX/shared_regressions/si-20-sectrust-policies-data/)에서 파일명에 ucrt, baa_, attestation, device_activation 또는 device_cert가 포함된 인증서 17개를 대조했다. 하드웨어 OID는 ucrt.cer와 baa_ucrt_leaf.cer에서만 확인했다. 두 번째 표본은 BAA 말단이다. T8012 모델에 귀속되는 UCRT는 식별할 수 없었다.

## 현재 기기와 펌웨어

- Apple T2 보안 칩, 시스템 펌웨어 2094.80.5.0.0, iBridge 23.16.13120.0.0,0을 재확인했다. [동일한 버전 조합에 대한 공개 자료](https://eclecticlight.co/2026/03/24/what-has-changed-in-macos-tahoe-26-4/)도 있다.
- 컨트롤러 빌드 23P3120과 24P6005가 모두 표시된다. 두 항목의 부팅 식별값은 메모리에서 서로 다름만 확인하고 값을 저장하지 않았다. 이 사실로 칩 수나 활성 버전은 결정할 수 없다.
- 공개 IOService의 기존 인증서·공개키 후보명 8개를 재조회했으며 일치가 없었다. 추가 펌웨어 속성명과 설치 이력에서 활성 빌드를 가를 근거를 찾지 못했다. USB 정보는 일부 항목의 조회 오류로 판정에 쓰지 않았다.

## Apple SecTrust로 직접 검증한 범위

두 기존 표본 각각 3장으로 된 공개 체인을 이 Mac의 기본 X.509 정책으로 검사했다. 네트워크를 통한 인증서 가져오기를 차단했고 [폐지 검사도 로컬 캐시만 사용](https://developer.apple.com/documentation/security/ksecrevocationnetworkaccessdisabled)하도록 설정했다. 8개 조합을 두 번 실행해 동일한 결과를 얻었다.

| 평가 시점 | 평가에 사용한 루트 | iPhone 7 | Apple 테스트 |
| --- | --- | --- | --- |
| 조사일 | macOS 기본값 | 신뢰 안 됨 −67843 | 신뢰 안 됨 −67843 |
| 조사일 | 표본별 루트 | 만료 −67818 | 만료 −67818 |
| 2018-11-29 00:00 UTC | macOS 기본값 | 신뢰 안 됨 −67843 | 신뢰 안 됨 −67843 |
| 2018-11-29 00:00 UTC | 표본별 루트 | 통과 | 통과 |

[검사용 루트 지정](https://developer.apple.com/documentation/security/sectrustsetanchorcertificates%28_%3A_%3A%29)은 각 메모리 내 평가 객체에만 적용했다. 루트 설치나 시스템 신뢰 설정 변경은 없었다. 과거 날짜는 평가 기준일이며 당시 Apple 서버 상태를 복원한 것이 아니다. 기존 OpenSSL의 오류 34와 Apple의 [SecTrust 평가](https://developer.apple.com/documentation/security/sectrustevaluatewitherror%28_%3A_%3A%29)는 다른 검증기로 얻은 결과다. 원 기기 소유 관계, 최신 폐지 상태 및 Apple 전용 서비스의 수락 여부는 계속 UNKNOWN이다.

## 남은 원본 자료

- 대학 서버 직접 접속은 다시 시간 초과됐다. 11월 2일자 대학 검색 색인과 10월 17일자 [저자 공개 PDF](https://github.com/doug-leith/poor-privacy-practices-of-the-apple-app-store/blob/471bb35f87502bdb5abb4e21eca19114460a4581/iphone_identifiers.pdf)에서 [4쪽](https://www.scss.tcd.ie/doug.leith/pubs/iphone_identifiers.pdf#page=4)의 인증서 항목 2,163 B 및 기간, [6쪽](https://www.scss.tcd.ie/doug.leith/pubs/iphone_identifiers.pdf#page=6)의 UIK 공개키와 UCRT 대응 설명, [7쪽](https://www.scss.tcd.ie/doug.leith/pubs/iphone_identifiers.pdf#page=7)의 BAA 예시와 BORD 설명이 서로 부합했다. 대학 PDF 전 페이지와 해시는 검증하지 못했다.
- 기존 Library JSON·HTML은 로컬 다운로드 위치에서 확보를 확인하지 못했다. 다운로드 차단을 우회하지 않았다.

[실측 데이터](../data/local_followup.json) · [오프라인 검증 코드](../references/check_offline_trust.m) · [전체 목차](../README.md)
