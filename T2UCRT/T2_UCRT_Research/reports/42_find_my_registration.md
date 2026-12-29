# 42  Apple 계정에서 나의 Mac 찾기를 켠 결과와 등록 상태

2026년 12월 22일 한국 시간 · Intel MacBook Pro · Apple T2 · macOS 15.7.4 (24G517)

**Apple 계정의 iCloud 설정에서 ‘나의 Mac 찾기’를 켰고 ‘나의 찾기 네트워크’도 켬으로 표시됐다. Apple 계정의 ‘이 Mac’ 정보는 끔, macOS 시스템 정보의 활성화 잠금은 비활성화였다.** 등록 요청은 세 번 모두 433 응답을 받았다. 원격으로 위치를 찾거나 잠글 수 있는 상태인지는 확인하지 못했다.

## 같은 맥에서 두 설정 화면이 다르게 동작한 이유

두 확장 프로그램 모두 Apple 코드 서명이 유효하며 App Sandbox가 활성화돼 있었다. 설치된 프로그램의 서명에 포함된 서비스 조회 권한을 비교했다.

| 확인 항목 | Apple 계정 | 인터넷 계정 |
| --- | --- | --- |
| 실행 프로그램 | `AppleIDSettings` | `InternetAccountsSettingsExtension` |
| 디스크 관리 서비스 `com.apple.storagekitd.dm`이 조회 허용 목록에 있음 | 예 | 아니요 |
| 이번 구간의 나의 Mac 찾기 사용 가능 판정 | 8건 | 0건 |
| 이번 구간의 디스크 조회 실패와 복구 파티션 경고 판정 | 0건 | 2건 |

Apple 계정 프로그램의 서명에는 `com.apple.security.temporary-exception.mach-lookup.global-name` 항목에 해당 서비스가 포함돼 있다. 인터넷 계정 프로그램의 서비스 조회 목록에는 같은 항목이 없다. [앞선 조사](41_find_my_disk_lookup.md)에서 커널과 launchd는 인터넷 계정 프로그램의 서비스 조회를 샌드박스가 거부했다고 기록했다. 이번에도 인터넷 계정 쪽은 연결 초기화가 실패한 뒤 복구 디스크 조회에서 오류 −69812와 빈 결과를 받았다. 두 프로그램의 접근 권한 차이가 실제 동작과 일치한다. Apple이 이 차이를 의도했는지, 소프트웨어 결함인지는 확인되지 않았다. [Apple의 샌드박스 진단 안내](https://developer.apple.com/documentation/security/discovering-and-diagnosing-app-sandbox-violations)

시동 디스크는 내부 `disk1s7s1`이고 복구 볼륨은 `disk1s3`이다. 외장 USB의 `disk8s3`은 Catalina 설치 볼륨 이름과 일치했고 부팅 가능 표시가 있었다. 실제 외장 부팅 여부나 T2의 외장 시동 허용 정책은 이 표시로 알 수 없다. 외장 디스크를 연결한 상태에서도 인터넷 계정 쪽 경고는 재현됐다.

## 실제 조작 및 표시

1. 인터넷 계정 화면에서 나의 Mac 찾기를 열자 이전과 동일한 복구 파티션 경고가 나타났다.
2. 사용자 승인에 따라 [Apple이 안내하는 경로](https://support.apple.com/ko-kr/102648)인 시스템 설정 → 사용자 이름 → iCloud → 모두 보기 → 나의 Mac 찾기에서 ‘끔’을 확인하고 ‘켜기’를 눌렀다. 나의 Mac 찾기의 위치 사용 요청을 허용했다. 네트워크 항목은 따로 조작하지 않았다.
3. 두 항목이 모두 ‘켬’으로 표시됐다. 화면을 닫고 다시 열어도 유지됐다. [Apple 계정의 기기 정보](https://support.apple.com/ko-kr/guide/mac-help/mchl78de875c/15.0/mac/15.0)에서 ‘이 Mac’을 선택했을 때 나의 Mac 찾기는 ‘끔’이었다. 계정 화면에서 다시 iCloud로 들어가 확인해도 두 항목은 ‘켬’이었다. 표시 지연 여부를 확정할 수 없다.
4. 시스템 정보의 `activation_lock_status`는 18시 47분 28초에도 `activation_lock_disabled`였다. [Apple의 활성화 잠금 요구 사항](https://support.apple.com/ko-kr/102541)에 따르면 T2 Mac은 기본 보안 시동과 외부 또는 제거 가능한 미디어에서 시동 허용 안 함 등의 조건을 충족해야 한다. 이 맥의 실제 시동 보안 정책은 미확인이다. 외장하드를 연결했다는 사실만으로 해당 정책을 추정할 수 없다.

## 등록과 UCRT 기록

로그 대조 구간은 18시 41분부터 18시 46분 42초까지다. 아래는 로컬 통합 로그에서 확인한 시각이다.

| 시각 | `findmydeviced`의 등록 응답 | 같은 시각 CFNetwork 상태 | 다음 자동 재시도 예정 |
| --- | --- | --- | --- |
| 18:42:27.849 | 433 | 433 | 18:43:27 |
| 18:43:28.754 | 433 | 433 | 18:46:28 |
| 18:46:29.908 | 433 | 433 | 18:55:29 |

앞선 403은 `activationLock=false` 조건의 UCRT 재발급 요청에서 관찰됐다. 이번 구간에는 UCRT 재발급 요청 및 해당 서버 오류 403 메시지가 없었다. 새 등록 응답 433의 구체적인 의미와 403과의 인과관계는 확인되지 않았다. 등록 후 UCRT 상태 조회가 숫자 3을 반환했고 조회 오류는 없었다. 숫자의 뜻을 임의로 해석하지 않았다. 활성화 잠금 여부 조회 결과는 0으로 시스템 정보와 일치했다.

켜진 설정을 그대로 두었다. 추가로 껐다 켜거나 위치를 요청하지 않았다. 계정 로그아웃, 시동 보안 변경, 재시동, 디스크 변경은 하지 않았다. **원격 찾기와 분실 보호가 실제 작동한다고 전제하지 않는다.**

## 소유자와 키의 관계

- [Touch ID](https://support.apple.com/ko-kr/105095)는 등록한 지문의 특징을 수학적 표현으로 보호하며 Secure Enclave 안에서 비교한다. 사용자가 등록한 손가락을 관리해도 저장된 생체 정보를 원문으로 읽는 기능은 제공되지 않는다.
- [Secure Enclave에서 생성한 개인키](https://developer.apple.com/documentation/security/protecting-keys-with-the-secure-enclave)는 허용된 연산에 사용할 수 있다. 기기 관리자에게도 해당 개인키의 평문을 내보내는 기능은 제공되지 않는다. 모든 종류의 개인키가 같은 제약을 갖는다고 볼 수는 없다.
- 인증서의 [SHA-256 지문](https://docs.openssl.org/master/man1/openssl-x509/)은 인증서 전체를 DER 형식으로 해시한 값이다. 계산에 개인키나 손가락 지문은 필요하지 않다. 현재 맥의 UCRT 원문 및 SHA-256은 미확인이다. 이 맥의 UCRT에 Touch ID 정보가 포함된다는 증거도 없다.

## Apple 지원에 전달할 요약

> macOS 15.7.4 (24G517) Intel T2 Mac입니다. 인터넷 계정 경로는 디스크 서비스 조회 거부와 −69812로 복구 파티션 경고가 뜹니다. Apple 계정 → iCloud에서 나의 Mac 찾기와 네트워크는 켬인데 동일 Apple 계정의 이 Mac 기기 정보에는 끔이고 시스템 정보에서 활성화 잠금도 비활성화입니다. 12월 22일 한국 시간 18시 42분, 43분, 46분에 findmydeviced의 등록 요청이 모두 433 응답을 받아 macOS가 재시도를 예약했습니다. Apple 측 등록 상태와 433의 원인을 확인해 주세요.

[Apple 지원](https://support.apple.com/ko-kr/contact) · [식별자를 제외한 측정값](../data/find_my_registration.json) · [읽기 전용 검증 코드](../references/check_find_my_registration.py) · [미확인 항목](09_unverified_items.md) · [목차](../README.md) · [비교 화면](../index.html)
