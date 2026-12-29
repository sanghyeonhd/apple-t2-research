**NMSSH 추가 정적 분석**

설치된 Checkm8.info 6.0의 NMSSH 프레임워크에서 공개 연결·파일 입출력·로그 API와 관련된 17개 함수 및 메서드를 선별 디컴파일했다. 모두 성공했다. 기존 프로젝트의 전체 자동 분석은 여전히 시간 제한에 따른 부분 분석이며, 이번 결과가 전체 NMSSH 또는 제품 전체를 검증했다는 뜻은 아니다. [측정 결과](ghidra-audit/nmssh-detail/NMSSH_METHODS.json) · [분석 스크립트](ghidra-audit/scripts/NMSSHPrivacyDetail.java)

현재 설치된 MAIN과 F02의 SHA-256이 기존 사본 목록과 일치함을 다시 확인했다. F02의 해시는 `8bacc26416dcd78b14d9f2256e2d8d5aa98630150dc89d1852c942ce024cbae6`다. 프레임워크 속성 목록은 식별자 `se.ninemuses.NMSSH`, 표시 버전 `1.0`, 빌드 `1`을 담고 있다. 이 값만으로 공개 NMSSH 소스의 정확한 버전이나 커밋을 확정하지 않았다.

| 범위 | 설치 바이너리에서 추가 확인한 내용 | 개인정보 관점의 해석 |
|---|---|---|
| 초기화 | 호스트·포트·사용자명 설정 선택자와 URL 변환 선택자 | 공개 API가 접속 설정을 받는 구조와 부합한다. Checkm8이 전달한 실제 값은 확인하지 않았다. |
| 이름 해석 | `hostIPAddresses`에서 `CFHostCreateWithName`, `CFHostStartInfoResolution`, `CFHostGetAddressing` 호출 | 호스트 이름을 주소로 해석하는 기능이 존재한다. 특정 운영 서버를 식별한 결과는 아니다. |
| 연결 | `connectWithTimeout:`의 SSH 핸드셰이크와 호스트 지문 판정 콜백 선택자 | 연결 상대 확인에 사용할 수 있는 경로가 존재한다. 앱이 어떤 정책을 적용하는지는 미확인이다. |
| 알려진 호스트 확인 | 호스트 키 취득, known-hosts 파일 읽기 및 비교 API 호출 | 신뢰 확인 기능의 존재를 확인했다. 실제 사용 여부나 모든 연결에 대한 강제 적용은 검증하지 않았다. |
| SFTP 수신 | 원격 읽기 API와 출력 스트림 쓰기 선택자 | 원격 파일 내용을 받아 스트림에 쓰는 기능이 있다. 실제 받은 파일은 미확인이다. |
| SFTP 송신 | 파일 입력 스트림 생성, 스트림 읽기 및 SFTP 쓰기 API | 전달받은 파일 또는 스트림의 내용을 보낼 수 있다. 파일 이름·본문·개인정보 항목은 확인하지 않았다. |
| 로그 | 설정 가능한 로그 블록·레벨·활성화 선택자와 `NSLog` 호출 블록 | 로그 출력 기능을 확인했다. 실제 실행 시 설정이나 로그 본문은 읽지 않았다. |

공개 [NMSSHSession API](https://raw.githubusercontent.com/NMSSH/NMSSH/master/NMSSH/NMSSHSession.h)도 호스트·포트·SSH 사용자명을 입력으로 받는다. [NMSFTP API](https://raw.githubusercontent.com/NMSSH/NMSSH/master/NMSSH/NMSFTP.h)는 경로·내용·스트림을 이용한 파일 전송을 제공한다. 공개 API와 설치본에서 확인한 메서드·호출의 역할은 부합하지만, 소스 전체와 바이너리의 동등성을 입증한 것은 아니다. SSH 사용자명이라는 API 입력을 Apple 계정 수집의 증거로 해석하지 않는다.

호스트 이름·주소, 포트, 파일·디렉터리 경로, 호스트 지문과 관련된 서식 문자열이 F02에서 각각 12·3·9·1개 검출됐다. 공유 라이브러리 문자열도 포함하므로 이 수치는 로그 기록 횟수나 실제 수집 항목 수가 아니다. 공개 [NMSSH 로거 문서](https://raw.githubusercontent.com/NMSSH/NMSSH/master/NMSSH/Config/NMSSHLogger.h)는 로그 블록을 바꿀 수 있다고 설명한다. 설치본의 로거에도 관련 구조가 있지만, Checkm8이 이를 변경했는지 또는 외부로 전달했는지는 확인하지 않았다. [서식 문자열 분류](ghidra-audit/nmssh-detail/FORMAT_CATEGORIES.json)

**서버 주소 후보를 확대 검색한 결과**

이전 HTTP URL 검색을 보완해 MAIN과 F02의 평문 ASCII에서 도메인 모양과 점으로 구분된 숫자를 검색했다. URL 경로·쿼리·계정·토큰은 보관하지 않았다. 인코딩된 요청이나 인증 흐름은 복원하지 않았다.

| 파일 | 단서 | 분류 |
|---|---|---|
| F02 | `www.openssl.org` | URL 문자열. 제품 수집 서버라는 근거 없음 |
| F02 | `Xcode.app` 5개 | 빌드 경로를 도메인처럼 인식한 오탐 |
| F02 | `0.0.0.0` | 미지정 주소 문자열. 실제 외부 서버 주소로 판정하지 않음 |
| MAIN | `checkm8.info` 7개 | HTTP URL 형태가 아닌 제품명 또는 일반 문자열. 접속 목적지로 확정하지 않음 |
| MAIN | `curl.haxx.se` | curl 관련 URL 문자열. 실제 접속 여부 미확인 |
| MAIN | `www.apple.com` | 속성 목록 규격 관련 문자열 |
| MAIN | `127.0.0.1` | 루프백 주소 문자열. 그 자체는 외부 서버 주소가 아님 |
| MAIN | `1.2.0.4` | 용도를 확정하지 못한 숫자 문자열. 버전 등과 구별할 증거가 없어 서버로 분류하지 않음 |

[검색 결과](ghidra-audit/nmssh-detail/NETWORK_LITERALS.json) · [문자열 주변 형태에 따른 분류](ghidra-audit/nmssh-detail/NETWORK_LITERAL_CLASSIFICATION.json)

**확인되지 않은 사항**

이번 결과로 특정 외부 서버에 기기 일련번호, Apple 계정, 암호, 사용자 문서가 전송됐다고 결론 내릴 수 없다. 전송하지 않는다는 보증도 아니다. 확인한 것은 접속 설정을 입력받고 파일·스트림을 송수신할 수 있는 범용 기능이다. 실제 수집 항목, 수신자, 실행 중 로그 설정, 요청·응답 본문 및 보관 기간은 미확인으로 남긴다.

NMSSH 공식 저장소에는 [MIT 라이선스와 저작권 고지 유지 조건](https://raw.githubusercontent.com/NMSSH/NMSSH/master/LICENSE)이 있다. 따라서 모든 구성 요소에 라이선스 조건이 없다는 전제를 적용하지 않았다. 이 문서는 Apple이 별도로 제공했다는 허락의 진위·범위나 제품 전체의 재사용 권리를 판정하지 않는다.

Ghidra는 네트워크가 차단된 상태에서 기존 분석 프로젝트를 읽기 전용으로 열었다. 대상 앱 실행, 제품 서버 시험 요청, 연결 기기 조작, 전체 C 코드 내보내기, 활성화·우회 흐름 복원은 수행하지 않았다. `checkm8-real`은 별도 요청에 따라 파일 목록·형식·크기·Git 메타데이터만 읽었으며, 해당 코드의 구현 내용이나 동작은 분석하지 않았다.
