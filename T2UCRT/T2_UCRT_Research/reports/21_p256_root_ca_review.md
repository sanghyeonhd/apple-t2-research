# 21  시스템 루트 CA 3장과 UCRT 발급 체인의 관계

2026년 12월 22일 · MacBookPro15,1 · Intel T2 · macOS 15.7.4 (24G517)

**세 장 모두 macOS에 포함된 자체 서명 루트 CA다. Apple의 공개 UCRT 정책이 지정한 SEP Root CA와 일치하지 않았고, 기존 UCRT 두 체인에도 포함되지 않았다.** 이 Mac에 실제로 발급된 T2 UCRT 체인은 계속 **UNKNOWN**이다.

## 세 인증서의 신원

[macOS 15의 Apple 루트 목록](https://support.apple.com/ko-kr/121672)에 있는 일련번호와 SHA-256을 대조했다. 각 인증서의 DER 전체가 Apple의 공개 저장소에 있는 파일과 바이트 단위로 일치했다.

| 인증서 · Apple 공개본 | 유효기간(UTC 날짜) | 인증서 SHA-256 앞 12자리 |
| --- | --- | --- |
| [Amazon Root CA 3](https://github.com/apple-oss-distributions/security_certificates/blob/686038f6795fcc88f51b86f98f8286dadf678fc1/certificates/roots/18CE6CFE7BF14E60B2E347B8DFE868CB31D02EBB3ADA271569F50343B46DB3A4.cer) | 2015-05-26 ~ 2040-05-26 | `18ce6cfe7bf1…` |
| [GlobalSign ECC Root CA - R4](https://github.com/apple-oss-distributions/security_certificates/blob/686038f6795fcc88f51b86f98f8286dadf678fc1/certificates/roots/B085D70B964F191A73E4AF0D54AE7A0E07AAFDAF9B71DD0862138AB7325A24A2.cer) | 2012-11-13 ~ 2038-01-19 | `b085d70b964f…` |
| [Trustwave Global ECC P256 Certification Authority](https://github.com/apple-oss-distributions/security_certificates/blob/686038f6795fcc88f51b86f98f8286dadf678fc1/certificates/roots/945BBC825EA554F489D1FD51A73DDF2EA624AC7019A05205225C22A78CCFA8B4.cer) | 2017-08-23 ~ 2042-08-23 | `945bbc825ea5…` |

세 장 모두 발급자와 주체가 같으며 각각 자체 공개키로 서명이 검증됐다. 기본 제약은 CA=TRUE이고 인증서 서명 권한이 있다. 공개키는 P-256 비압축 65바이트, SPKI 91바이트, 서명 알고리즘은 ECDSA-SHA256이다. 세 공개키는 서로 다르다.

GlobalSign의 일반 이름(CN)은 `GlobalSign`이고 조직 단위(OU)가 `GlobalSign ECC Root CA - R4`다. Trustwave의 만료일은 [영문 목록](https://support.apple.com/en-us/121672)과 로컬 인증서의 notAfter로 확인했다. 확인한 한국어 목록의 해당 만료일 칸에는 일련번호가 반복 표기돼 있었다.

## 발급 체인 검증

[Apple의 UCRT 정책](https://github.com/apple-oss-distributions/Security/blob/69137e520532e175818418ad240a16f56684e8ad/OSX/sec/Security/SecPolicy.c#L4165-L4214)은 일반 검증에서 **SEP Root CA**의 인증서 SHA-256을 지정한다. 세 버전의 공개 소스에서 같은 지문을 확인했으며 기존 SEP 루트의 DER 지문도 이 값과 일치했다.

`d1df8200f3894ee996f377df763b0a168fd96c58c03ec9b05fa56479c0e8c9e7`

| 대조 항목 | Amazon | GlobalSign | Trustwave |
| --- | --- | --- | --- |
| SEP 루트 인증서와 SHA-256 일치 | 아니요 | 아니요 | 아니요 |
| SEP 루트의 공개키와 일치 | 아니요 | 아니요 | 아니요 |
| FDRDC-UCRT-SUBCA 서명 검증 | 불일치 | 불일치 | 불일치 |
| Apple 테스트 중간 CA 서명 검증 | 불일치 | 불일치 | 불일치 |
| 비교 표본 두 체인 중 어느 한 인증서와 공개키 일치 | 아니요 | 아니요 | 아니요 |

**대조 검사** · 원래 발급자의 공개키를 사용하면 아래 두 체인의 말단·중간 CA 서명은 모두 검증됐다. 각 루트의 자체 서명도 검증됐다. 표본의 유효기간이나 온라인 폐지 상태를 판정하는 검사와는 별개다.

- 기존 iPhone 7 표본은 `SEP Root CA → FDRDC-UCRT-SUBCA → UCRT 말단`으로 연결된다.
- Apple 회귀 테스트 표본은 `테스트 루트 → 테스트 중간 CA → ucrt.cer`로 연결된다.

공개 시스템 루트 154장 전체에서도 SEP 루트와 인증서나 공개키가 일치하는 항목, 위 중간 CA 2장 중 하나라도 직접 서명한 공개키는 발견되지 않았다. 전용 정책에 지정된 루트와 일반 시스템 루트 목록은 별도로 평가해야 한다.

기존 체인의 **SEP Root CA는 P-384**, 중간 CA와 말단은 P-256이다. 인증서의 공개키 형식이 같다는 점만으로 서로의 발급 관계나 UIK 용도를 판정할 수 없다. 이번 비교로 이 Mac의 T2 말단 인증서 자체를 확보한 것은 아니다.

## 전체 지문

**Amazon Root CA 3**

- 인증서 SHA-256 `18ce6cfe7bf14e60b2e347b8dfe868cb31d02ebb3ada271569f50343b46db3a4`
- SPKI SHA-256 `36abc32656acfc645c61b71613c4bf21c787f5cabbee48348d58597803d7abc9`

**GlobalSign ECC Root CA - R4**

- 인증서 SHA-256 `b085d70b964f191a73e4af0d54ae7a0e07aafdaf9b71dd0862138ab7325a24a2`
- SPKI SHA-256 `08b3a6335fce5ef48f8f0e543986c07fd18a3b1226129f61864bbd5bdd1f1cc9`

**Trustwave Global ECC P256 Certification Authority**

- 인증서 SHA-256 `945bbc825ea554f489d1fd51a73ddf2ea624ac7019a05205225c22a78ccfa8b4`
- SPKI SHA-256 `497128fc90656b87290482b223efb72240fe9c421e79938de5f8110cb0be9056`

## 검증 범위와 재현

일반 사용자로 시스템 루트 키체인의 공개 인증서만 다시 조회했다. macOS의 SHA-256 표시값에도 세 지문이 각각 한 번씩 등장했다. 공개 파일과 소스를 대조할 때 기기 식별정보를 외부로 전송하지 않았다. 신뢰 설정·시스템 파일을 변경하지 않았고, 인증서 설치·권한 상승·개인키·활성화 레코드 접근은 없었다.

프로젝트 폴더에서 `node references/check_three_ca.mjs`를 실행하면 네트워크 요청 없이 로컬 인증서와 보관된 두 체인의 서명 및 지문을 대조한다. Apple 공개본과의 바이트 대조 결과는 데이터 파일에 별도로 기록했다.

[전체 비교 데이터](../data/p256_root_ca_review.json) · [오프라인 검증 코드](../references/check_three_ca.mjs) · [앞선 211건 검사](20_t2_uik_curve.md) · [목차](../README.md) · [비교 화면](../index.html)
