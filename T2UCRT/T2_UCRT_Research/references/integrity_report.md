# 원본 확보 및 무결성 검증

2026년 12월 22일 · 기준은 사용자가 제공한 파일 전체의 바이트 수와 SHA-256이다. 원본은 줄바꿈이나 인코딩을 변경하지 않고 계산했다. SHA-256 일치는 제출된 기준과의 동일성을 나타내며 출처의 소유 관계는 입증하지 않는다.

| 파일 | 기준 B | 실측 B | 실제 파일 확보 | 무결성 |
| --- | --- | --- | --- | --- |
| [iPhone7-UCRT.pem](https://chatgpt.com/library?file_id=libfile_fde3_f-f560250430388191994e6a09ee0d8f3a_93061b397ee081918a4afe9e02dcb657&account_id=personal) | 1147 | 1147 | 예 | CONFIRMED · 일치 |
| [iPhone7-UCRT-decoded.json](https://chatgpt.com/library?file_id=libfile_fde3_f-5a5737c966bc819194f8a75266047075_93061b397ee081918a4afe9e02dcb657&account_id=personal) | 12666 | 미측정 | 미리보기만 확인 | UNKNOWN · 비교 불가 |
| [iPhone7-UCRT-decoded.html](https://chatgpt.com/library?file_id=libfile_fde3_f-85e1d8109bc0819192819da71a028c16_93061b397ee081918a4afe9e02dcb657&account_id=personal) | 15732 | 미측정 | 미리보기만 확인 | UNKNOWN · 비교 불가 |

## iPhone7-UCRT.pem

- 기준 SHA-256  a362838511a8a2e3f39343249d0da43633cd8e6b4723d6ac4c62a7242bb0ca0c
- 실측 SHA-256  a362838511a8a2e3f39343249d0da43633cd8e6b4723d6ac4c62a7242bb0ca0c
- 원본 바이트와 기준 일치

## iPhone7-UCRT-decoded.json

- 기준 SHA-256  6745e6a61cd8b054d1cd855cf7e5b86b2ce85670edb023b1b5bf717cae3951e3
- 실측 SHA-256  미측정
- 미리보기 확인 · Chrome 다운로드 기록에서 실패(차단됨)

## iPhone7-UCRT-decoded.html

- 기준 SHA-256  afd0adb0d12f21ac366e6534f5489a46f6dd3a7a1edd1eb36f0c78309cf60c81
- 실측 SHA-256  미측정
- 미리보기 확인 · Chrome 다운로드 기록에서 실패(차단됨)

JSON과 HTML은 다운로드 차단으로 해시 불일치 여부 자체가 UNKNOWN이다. 로컬의 comparison.json과 index.html은 신규 분석 결과다. 두 파일을 Library 원본의 대체 사본으로 집계하지 않았다.

## 인증서 단위의 교차 검증

원래 PEM에서 Base64를 풀어 얻은 805 B는 OpenSSL의 DER 출력과 바이트 단위로 일치했다. 전달받은 DER SHA-256도 fa24b89c4993c96c54a158f4defa3e823b18a8a7a2b95afc3e34920f254187c5로 실측값과 같다. PEM 해시와 DER 해시는 계산 범위가 다르다.

| 자료 | DER 크기 | DER SHA-256 |
| --- | --- | --- |
| A · iPhone 7 기기 말단 | 805 | fa24b89c4993c96c54a158f4defa3e823b18a8a7a2b95afc3e34920f254187c5 |
| B · Apple 테스트 말단 | 839 | 47d4b645179c8faabb52fa7f93d90bc592892ef501e76a7c53d21f89f1697322 |
| AI · 기기 인증서 중간 CA | 539 | cbcb453fc59c36f7edef85c6cb2098bf61bc86d6c71c04c342898e4d8fa53e8d |
| AR · SEP 루트 CA | 504 | d1df8200f3894ee996f377df763b0a168fd96c58c03ec9b05fa56479c0e8c9e7 |
| BI · 테스트 중간 CA | 499 | a6124752d8dc222cc0f15c240c2b3a73d34e82decd0a08d6aada478f6130e652 |
| BR · 테스트 루트 CA | 551 | 3963d5c0164f43a6a9b860dbcd8c8eb3713a97e7f36e3abea4b2816478ed4749 |
| SB · 보안 시동용 매니페스트 서명 말단 | 1710 | a1d50c838b5786d327ac3b5b6efd89191039c71c6c78c8eabea47c9853912b52 |

공개 인증서 6개의 Git 객체 식별자를 각 저장소의 고정 커밋 트리와 비교했다. SEP 루트 지문은 Apple SecPolicy.c의 SEPRootCA_SHA256과 일치하고 테스트 루트 지문은 양성 테스트의 SecPolicyRootDigest와 일치했다. 각 발급 서명과 경로 검증 결과는 [X.509 분석](../reports/04_x509_analysis.md)에 구분했다.

## 오프라인 재검증

결과 폴더에서 `node references/verify.mjs`를 실행하면 로컬 파일만 읽어 원본 기준과 각 서명을 대조한다. `shasum -a 256 references/originals/iPhone7-UCRT.pem`으로 원본 해시를 별도로 확인할 수 있다. Node.js v26.5.0과 OpenSSL 4.1.0에서 검사했다. 키체인에 인증서를 설치할 필요가 없다.

- [출처와 파일 경로](source_manifest.json)
- [전체 목차](../README.md)

## 근거

- [Apple Security · SecPolicy.c 4190–4237행](https://github.com/apple-oss-distributions/Security/blob/db15acbe6a7f257a859ad9a3bb86097bfe0679d9/OSX/sec/Security/SecPolicy.c#L4190-L4237) — SEP 루트 지문, 경로 길이, 중간 및 말단 OID, EC 최소 키 크기
- [Apple Security · UniqueDeviceCert 테스트](https://github.com/apple-oss-distributions/Security/blob/db15acbe6a7f257a859ad9a3bb86097bfe0679d9/OSX/shared_regressions/si-20-sectrust-policies-data/PinningPolicyTrustTest.plist#L2059-L2105) — Leaf·Intermediates·Anchors와 양성 테스트의 루트 해시
