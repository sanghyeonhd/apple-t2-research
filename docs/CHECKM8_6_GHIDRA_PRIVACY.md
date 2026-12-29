**Checkm8.info 6.0의 내부 구조·통신·개인정보 정적 분석**

2026년 12월 19일 KST. 현재 설치본의 사본을 Ghidra 12.2로 조사했다. **기기 속성 조회, 파일 입출력, 네트워크 기능은 확인했지만, 실제 개인정보 수집·외부 전송 여부와 제품 서버는 확정하지 못했다.** 이는 개인정보를 전송하지 않는다는 판정이 아니다. 전체 코드에 대한 보안 보증도 아니다.

Mach-O 파일 14개에서 Ghidra가 함수·중계 함수 32,570개를 식별했고, 개인정보·통신 관련 기준으로 선별한 **138개 함수를 모두 디컴파일**했다. 주 앱과 NMSSH의 자동 분석은 각각 240초와 150초 제한에 도달해 부분 분석 상태다. 두 파일에서도 선별한 36개·23개 함수의 디컴파일은 성공했다. 나머지 12개는 지정한 자동 분석 설정으로 완료됐다. 이 구분은 [집계 결과](ghidra-audit/summary.json)와 파일별 로그에 기록했다.

**설치 및 검증**

[NSA의 Ghidra 12.2 공식 배포본](https://github.com/NationalSecurityAgency/ghidra/releases/tag/Ghidra_12.2_build)을 설치했고, ZIP의 SHA-256이 공식 공개값과 일치했다. 기존 OpenJDK 25를 사용했다. 배포본에 포함된 공식 소스로 Mac Intel용 네이티브 디컴파일러를 빌드한 뒤 실제 디컴파일 동작을 확인했다. 설치 위치는 `/Users/deniallee/Applications/ghidra_12.2_PUBLIC`이고, [Ghidra 실행 파일](/Users/deniallee/Applications/Ghidra.command)을 만들었다. [설치 근거와 해시](ghidra-audit/installation.json)

분석 기준은 `/Applications/Checkm8.info [iCloud Bypass MacOS T2].app`의 6.0·빌드 1 설치본이다. 일반 파일 36개의 해시가 이전 REA 조사와 일치했고, 컴파일된 파일 14개를 실행 권한 없는 별도 사본으로 가져왔다. 원본 앱·저장소·연결 기기의 파일을 변경하지 않았다. Checkm8 코드를 실행하지 않았고, 분석 프로세스의 네트워크 접근도 차단했다. 공식 도구 다운로드와 공개 문서 열람은 별도로 수행했다. [사본 목록](ghidra-audit/manifest.json) · [무결성 재확인](ghidra-audit/integrity-check.json)

**구성 파일과 확인 범위**

14개 모두 Intel x86_64 Mach-O다. 이름과 심볼, 표준 API 호출을 함께 사용해 역할을 분류했다. 표의 함수 수는 Ghidra가 식별한 수이며 실제 원본 소스의 함수 수와 같다고 보장하지 않는다. 디컴파일 수가 0인 파일은 이번 개인정보 API 선별 기준에 해당하는 호출자를 찾지 못한 것으로, 파일을 검사하지 않았다는 뜻은 아니다. 모든 파일의 해시와 전체 번들 경로는 사본 목록에 있다.

| ID | 구성 요소 | 기술적 역할과 관찰 | 식별 함수 | 선별 디컴파일 |
|---|---|---|---:|---:|
| MAIN | 주 실행 파일 | 호스트 앱. libcurl·TLS·소켓·파일·장치 속성 조회 코드 포함 | 13,998 | 36 |
| F01 | MobileDeviceFramework | 기기 서비스 통신. 기기 속성 문자열과 `send` 호출 확인 | 4,065 | 1 |
| F02 | NMSSH | SSH 통신·파일 처리. 이름 해석, 소켓 연결, 파일 읽기 호출 확인 | 4,755 | 23 |
| F03 | Frameworks의 libirecovery | 기기 통신. I/O Registry 속성 조회 호출 확인 | 133 | 4 |
| U01 | idevicediagnostics | 진단 보조 실행 파일. 상세 서비스 동작은 이번 선별 범위 밖 | 33 | 0 |
| U02 | iproxy | 연결 중계. 소켓 생성·연결·수신 대기·송수신 코드 | 55 | 7 |
| U03 | libcrypto.1.1 | 암호·인증서와 범용 입출력 코드 | 6,517 | 25 |
| U04 | libimobiledevice-1.0.6 | 기기 서비스 통신·TLS·파일 처리 | 570 | 14 |
| U05 | Resources의 libirecovery | 기기 통신. F03과 파일 해시가 다른 사본 | 130 | 4 |
| U06 | libplist-2.0.3 | 속성 목록 데이터 처리 | 183 | 0 |
| U07 | libplist.3 | 속성 목록 데이터 처리. U06과 다른 빌드 | 216 | 0 |
| U08 | libssl.1.1 | TLS 및 인증서 처리 | 1,635 | 3 |
| U09 | libusbmuxd-2.0.6 | 기기 연결 다중화. 소켓·파일·환경 변수 참조 | 145 | 12 |
| U10 | libusbmuxd.4 | 기기 연결 다중화. U09와 다른 빌드 | 135 | 9 |

U01부터 U10까지가 앞서 확인한 미서명 코드 10개다. MAIN과 F01~F03은 임시 서명 상태다. 파일 이름이 공개 프로젝트와 같아도 공식 원본과 동일하거나 특정 소스를 재사용했다고 보증하지 않는다. [이전 서명·구조 검사](CHECKM8_6_STATIC_SECURITY.md) · [파일별 Ghidra 결과](ghidra-audit/results)

**통신 보안에서 새로 확인한 내용**

주 실행 파일 안의 한 설정 함수에서 `CURLOPT_SSL_VERIFYHOST=2`와 `CURLOPT_SSL_VERIFYPEER=1`을 확인했다. 각각 서버 호스트 이름과 인증서 검증을 활성화하는 값이다. Ghidra 중간 표현에서 옵션 번호 81·64와 상수 2·1을 확인하고 [libcurl 공식 헤더](https://raw.githubusercontent.com/curl/curl/master/include/curl/curl.h)와 대조했다. 이는 검증을 활성화하는 코드가 포함됐다는 증거다. 모든 요청이 이 함수를 사용하거나 이후 설정이 바뀌지 않는다는 뜻은 아니다. [MAIN 결과의 함수 ID `23b7a9ad`](ghidra-audit/results/MAIN.json) · [호스트 검증 설명](https://curl.se/libcurl/c/CURLOPT_SSL_VERIFYHOST.html) · [인증서 검증 설명](https://curl.se/libcurl/c/CURLOPT_SSL_VERIFYPEER.html)

U04에서는 표준 `SSL_set_verify` 호출의 모드 인수가 0으로 확인됐다. OpenSSL 1.1.1에서 `SSL_VERIFY_NONE`에 해당한다. 클라이언트 모드에서는 인증서 검증 결과만으로 연결을 중단하지 않는 설정이다. Ghidra 결과에 더해 `otool`로 해당 인수 레지스터를 0으로 만드는 명령을 확인했다. 연결 기기의 TLS에 적용되는 별도 신뢰 처리, 후속 검증, 인터넷 요청까지의 연결 경로는 분석하지 않았으므로 제품 전체의 HTTPS 검증이 꺼졌다고 판정하지 않는다. [U04 결과의 함수 ID `ba080cda`](ghidra-audit/results/U04.json) · [독립 대조](ghidra-audit/tls-crosscheck.json) · [OpenSSL 공식 설명](https://docs.openssl.org/1.1.1/man3/SSL_CTX_set_verify/) · [상수 정의](https://raw.githubusercontent.com/openssl/openssl/OpenSSL_1_1_1-stable/include/openssl/ssl.h)

U02·U04·U09·U10과 NMSSH에는 같은 호스트 안에서 쓰는 `AF_UNIX` 소켓 생성 코드가 있다. 일부 파일에는 IPv4 소켓 코드도 함께 있다. 따라서 소켓이나 송수신 API의 존재를 인터넷 개인정보 전송으로 해석할 수 없다. `bind`·`listen` 코드의 존재 역시 실제 실행 중 외부 수신 포트가 열렸다는 증거가 아니다. 주소 계열 값은 호스트 macOS SDK의 `sys/socket.h` 정의와 대조했다. [상수 인수 집계](ghidra-audit/summary.json)

Ghidra가 문자열로 식별한 URL의 호스트는 아래와 같다. URL 경로·쿼리·계정·토큰은 내보내지 않았다. 이 주소들은 공개 프로젝트 또는 규격 관련 단서이며, 실제 접속 목적지나 개인정보 수신 서버로 확정하지 않았다. 함수의 참조가 있더라도 도움말 출력이나 데이터 직렬화 등에서 사용될 수 있다.

| 파일 | 문자열에 포함된 호스트 | 판정 |
|---|---|---|
| MAIN | `curl.haxx.se` | curl 관련 주소. 제품 수집 서버라는 증거 없음 |
| F02 | `www.openssl.org` | OpenSSL 관련 주소. 실제 접속 여부 미확인 |
| U01 | `github.com`, `libimobiledevice.org` | 공개 프로젝트 관련 주소. 실제 접속 여부 미확인 |
| U06·U07 | `www.apple.com` | 속성 목록 규격 관련 문자열. 전송 증거 아님 |

제품 서버의 전체 목록, 전송 필드, 요청 본문, 서버 응답, 다운로드 내용, 보관 기간은 확인하지 못했다. 실행 중 조합되는 문자열과 간접 호출은 이 검사에서 누락될 수 있다. 이번 정적 결과만으로 방화벽 허용 목록을 만들 수 없다.

**개인정보 접근에 대한 판단**

| 정보 또는 동작 | 실제 확인한 정적 근거 | 결론과 한계 |
|---|---|---|
| 장치 속성 | MAIN·F03·U05의 `IORegistryEntryCreateCFProperty` 호출 | 속성 조회 기능 존재. 어떤 값을 실제로 읽었는지와 서버 전송은 미확인 |
| 호스트 이름 | MAIN 안의 라이브러리 이름을 가진 함수에서 `gethostname` 호출 | 이름 조회 기능 존재. 제품의 수집 목적이나 전송과 연결되지 않음 |
| 기기 이름·종류·버전·일련번호 | F01의 `DeviceName`, `ProductType`, `ProductVersion`, `SerialNumber`. U04의 이름·버전, U09·U10의 일련번호 관련 문자열 | 필드 이름 존재. 실제 값이나 외부 전송을 확인한 것은 아님 |
| 파일 읽기·쓰기 | MAIN·NMSSH·여러 라이브러리의 표준 파일 API 및 Objective-C 파일 처리 선택자 | 파일 처리 기능 존재. 사용자 문서 수집·업로드 여부 미확인 |
| Apple 계정·암호·키체인 | 검사 목록의 `SecItemCopyMatching` 등 키체인 조회 심볼이 14개 파일에서 검출되지 않음 | 직접 참조를 통한 수집 증거 없음. 간접 접근·사용자 입력 수집까지 배제하지 않음 |
| 화면 캡처·키 입력 감시 | 검사 목록의 화면 캡처·이벤트 탭 API 심볼 미검출 | 해당 방식의 직접 참조 증거 없음. 모든 감시 기법을 검사한 결과는 아님 |
| 브라우저 로그인·쿠키·연락처 저장소 | 고정 목록의 데이터베이스 파일명·경로 단서 미검출 | 검사한 문자열 기반 증거 없음. 동적 경로 생성은 미확인 |
| SSH 관련 파일 | NMSSH에 `.ssh/known_hosts` 문자열 1개. 검사한 SSH 개인키 고정 파일명은 미검출 | SSH 개인키 수집의 증거로 볼 수 없음. 실제 호스트 파일은 열지 않음 |
| 명령 실행 | MAIN에 `system` 심볼 및 호출 후보 존재 | 실행 기능에 대한 단서. 명령 내용과 실행 조건은 이번 선별 디컴파일에서 검증하지 않음 |

기기 식별자는 다른 정보와 결합해 개인 또는 업무 기기를 식별할 수 있으므로 수집 목적·전송 대상의 확인이 필요하다. 그러나 이번에는 실제 값을 읽거나 수집하지 않았다. 검사한 고정 목록은 [분석 스크립트](ghidra-audit/scripts/PrivacyInventory.java)와 [추가 문자열 검사 스크립트](ghidra-audit/scripts/PrivacyMarkers.java)에 있고, [파일별 문자열 결과](ghidra-audit/markers) 및 [SSH 경로 대조](ghidra-audit/ssh-markers.json)에 근거를 남겼다. `known_hosts`의 일반 용도는 [OpenSSH 문서](https://man.openbsd.org/ssh_config#UserKnownHostsFile)에서 확인할 수 있다.

**유지보수와 배포 보안**

NMSSH에서 `OpenSSL 1.0.2f`와 `libssh2_1.6.0`, U03·U08에서 `OpenSSL 1.1.1d` 문자열을 발견했다. OpenSSL 1.0.2·1.1.1은 일반 공개 지원이 종료된 계열이다. 배포자의 별도 유지보수·보안 패치 여부를 확인해야 할 단서다. 문자열만으로 현재 로드된 라이브러리 버전이나 특정 CVE의 영향을 확정하지 않았다. [버전 문자열 측정](ghidra-audit/version-literals.json) · [OpenSSL 지원 정책](https://openssl-library.org/policies/releasestrat/)

동일 해시의 기존 조사에서 앱 샌드박스·Hardened Runtime 부재, `get-task-allow`, 배포자 Team ID 부재와 광범위한 ATS 예외를 확인했다. 이들은 배포 신원과 실행 격리, 통신 보안을 평가할 근거다. 해당 설정만으로 악성 여부를 단정하지 않는다. `NSAllowsArbitraryLoads=true`는 ATS가 적용되는 요청에서 HTTP를 허용하지만 HTTPS의 기본 서버 신뢰 검증까지 자동으로 끄지는 않는다. [기존 보안 검사](CHECKM8_6_STATIC_SECURITY.md) · [개인정보 선언 검사](CHECKM8_6_PRIVACY_DECLARATIONS.md) · [Apple의 ATS 설명](https://developer.apple.com/documentation/bundleresources/information-property-list/nsapptransportsecurity/nsallowsarbitraryloads)

**분석의 한계와 보관 결과**

초기 자동 분기 분석이 오래 걸려 해당 보조 분석을 끄고 별도 프로젝트에서 다시 진행했다. MAIN·NMSSH는 이후에도 자동 분석 시간 제한에 도달했고, NMSSH에서는 일부 명령어 해석 경고가 있었다. 선택한 함수의 디컴파일 성공은 전체 함수의 의미·도달 가능성·데이터 흐름을 검증했다는 뜻이 아니다. 스크립트의 API 호출 수는 디컴파일 결과의 정적 호출 표현 수이며 실행 횟수가 아니다.

인증·활성화·기기 보안과 연결될 수 있는 함수는 보수적인 이름 필터로 선별에서 제외했다. 전체 C 코드, 인증 요청 형식, 우회 호출 경로를 내보내지 않았다. 이전에 미해석 데이터로 분류한 일반 리소스 2개도 이번 디컴파일 대상에서 제외했다. 이 때문에 앱 전체의 개인정보 처리 동작이나 모든 위험을 포괄하는 감사는 아니다.

Ghidra에서 다시 볼 프로젝트는 [주 앱](ghidra-audit/projects/FocusedMain.gpr), [재분석한 라이브러리](ghidra-audit/projects/FocusedLibraries.gpr), [그 외 라이브러리](ghidra-audit/projects/Libraries.gpr)다. 마지막 프로젝트의 F02·U03·U05~U09 항목은 이전 가져오기 또는 분석 상태이므로 해당 파일은 재분석 프로젝트를 기준으로 한다. 주 앱의 초기 `MainPrivacy.gpr`도 최종 기준으로 사용하지 않는다. [최종 집계](ghidra-audit/summary.json)에 각 결과를 만든 로그와 스크립트 해시를 기록했다.

현재 증거로 개인정보 전송이 없다고 보증할 수 없고, 악성 유출이 있었다고 단정할 수도 없다. 업무용 환경에서의 추가 실행 판단에는 배포자의 수집 항목·전송 대상·보관 정책·보안 업데이트 내역 또는 기존 실행 시점의 네트워크 기록이 추가로 필요하다. 이번 작업에서는 Checkm8 실행, 제품 서버 시험 요청, 연결 기기 변경 및 잠금 우회 구현을 수행하지 않았다.
