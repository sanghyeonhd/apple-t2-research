# 19  Keybag의 비대칭 클래스 공개키와 T2의 UIK는 같은가?

2026년 12월 22일 · MacBookPro15,1 · Intel T2 · macOS 15.7.4 (24G517)

**문서상 두 키의 역할은 다르다. 현재 Mac의 두 공개키 값이 같은지는 UNKNOWN이다.** Keybag의 비대칭 클래스 공개키를 UIK 공개키로 간주할 근거는 찾지 못했다. 이 Mac에서 두 역할에 대응하는 실제 키를 각각 식별하거나 대조하지 못했다.

## Apple이 구분하는 키의 용도

| 구분 | 설명 | 근거 |
| --- | --- | --- |
| Keybag의 비대칭 클래스 공개키 | 파일이나 키체인 데이터 보호 클래스의 키에 속한다. Apple은 비대칭 클래스에서 공개키를 클래스 키 목록의 일부로 설명한다. | [Keybag 용어 정의](https://support.apple.com/ko-kr/guide/security/sec93292bfa6/web) · [데이터 보호용 Keybag](https://support.apple.com/ko-kr/guide/security/sec6483d5760/web) |
| 클래스 B의 공개키 | 잠금 중에도 파일을 쓸 수 있게 하는 보호 방식에 사용된다. Apple은 이 사례에서 Curve25519 기반 키 합의를 명시하며, 클래스의 정적 공개키와 파일별 임시 공개키를 구분한다. | [데이터 보호 클래스](https://support.apple.com/ko-kr/guide/security/secb010e978a/web) · [영문 설명](https://support.apple.com/en-gb/guide/security/secb010e978a/web) |
| UIK의 공개키 | Apple은 하드웨어 증명의 UIK 서명을 검증하고 UIK 공개키에 대응하는 UCRT를 활성화 레코드에서 찾는다고 설명한다. | [증명 프로세스 보안](https://support.apple.com/ko-kr/guide/security/sec97eb9e2f2/web) |

**해석 범위** · 클래스 B는 비대칭 데이터 보호의 한 사례다. 이 Mac에 해당 클래스의 공개키가 실제로 존재한다거나, 모든 비대칭 클래스가 같은 곡선을 사용한다고 가정하지 않았다. 증명 서비스의 설명만으로 이 Intel Mac의 UIK 곡선이나 값도 확정할 수 없다.

## 이 기기에서 확인한 사항

Apple은 [암호화 및 데이터 보호 개요](https://support.apple.com/ko-kr/guide/security/sece3bee0835/web)에서 Intel Mac의 볼륨 암호화와 Apple Silicon의 데이터 보호 지원을 구별한다. [볼륨의 파일 보호 속성 지원 여부](https://developer.apple.com/documentation/foundation/urlresourcekey/volumesupportsfileprotectionkey)를 일반 사용자로 조회했다. 이 속성은 파일별 보호 기능을 지원하는지 나타낸다. 파일의 내용, 사용자 키 모음, 개인키에는 접근할 필요가 없다.

| 검사한 경로 | Foundation | Core Foundation | 로컬·내장 볼륨 |
| --- | --- | --- | --- |
| 시동 루트 | false | false | 예 |
| 연구 폴더 | false | false | 예 |
| 연구 폴더의 README | false | false | 예 |

**CONFIRMED** · 두 API의 결과가 일치했다. 경로 3곳이 별도 볼륨 3개라는 뜻은 아니다. `false`는 조회한 볼륨이 해당 파일 보호 속성을 지원하지 않는다는 뜻이다. [FileVault](https://support.apple.com/ko-kr/guide/security/sec4c6dc1b6e/web)의 활성 상태, Secure Enclave의 유무 또는 Keybag 내부에 저장된 키의 존재 여부는 이 값으로 판단할 수 없다.

시스템 정보 51개 유형과 하드웨어·T2·진단·NVMe·저장 장치의 세부 필드명을 재확인했다. 관련 필드는 `activation_lock_status` 하나였다. macOS SDK 15.5와 26.2의 공개 헤더 및 모듈 19,475개를 검색했다. `CSSM_KEYCLASS_PUBLIC_KEY`는 키가 공개키임을 표시하는 범용 상수다. 특정 데이터 보호 클래스용 키나 UIK를 반환하는 선언을 찾지 못했다.

## 기존 인증서로 비교 방법 확인

OpenSSL로 기존 공개 인증서에서 공개키 정보(SPKI)를 다시 읽어 비교했다. [표본 A와 B](05_public_key_analysis.md)는 모두 P-256이며 SPKI는 각각 91바이트다. SHA-256 지문은 서로 달랐다. 형식과 길이만으로 키가 같다고 볼 수 없다.

문서에 나온 Curve25519 클래스 B 키와 두 표본의 P-256 공개키는 서로 다른 곡선의 키다. 두 표본은 이 Mac에서 확인한 UIK가 아니므로 이 차이를 기기 실측 결과로 옮겨 적용하지 않았다. 이 Mac에 대한 동일성 판정에는 각각의 역할이 확인된 두 공개키가 필요하다. 현재 읽기 전용 범위에서는 이 두 값을 확인할 수 있는 공개 기능을 찾지 못했다.

Keybag, 보호 저장소, 개인키, 활성화 레코드와 토큰을 읽지 않았다. 새 키를 만들거나 증명 요청을 보내지 않았고 보안 설정을 변경하지 않았다.

[볼륨 속성 확인 코드](../references/check_volume_capability.m) · [실측 결과와 검증 범위](../data/t2_key_roles.json) · [이전 Keybag 조사](18_t2_user_keybag.md) · [전체 목차](../README.md) · [비교 화면](../index.html)
