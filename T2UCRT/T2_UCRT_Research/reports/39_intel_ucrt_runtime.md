# 39  실행 중인 Intel용 mobileactivationd의 함수와 파일 접근 관찰

2026년 12월 22일 한국 시간 · MacBookPro15,1 · Apple T2 · macOS 15.7.4 (24G517)

**관찰 중 `copy_ucrt_path` 호출이나 `ucrt.pem`을 읽고 쓴 흔적을 확인하지 못했다. `UCRT_FILENAME`의 메모리 값을 실행 중 참조했는지는 UNKNOWN이다.** 같은 시점에 데몬의 활동 자체가 거의 보이지 않았다. 평소에도 호출되지 않는다고 판정할 수 없다.

## 이 Mac에서 실시간으로 관찰한 내용

| 검사 | 한국 시간과 범위 | 확인 결과 |
| --- | --- | --- |
| 실시간 통합 로그 | 18시 13분 39초~18시 17분 09초 · 210초 | 대상 데몬의 이벤트 0건. 명령은 정상 종료했다. JSON으로 파싱되지 않은 줄 1개를 집계에서 제외했다. |
| 호출 스택 표본 | 18시 14분 59초부터 30초 요청 · 20밀리초 간격 | 첫 스레드의 표본 수 1,475개. 대기 관련 프레임이 보였다. `copy_ucrt_path`와 그 초기화 함수, `dlsym`, `copyUCRT`, `storeUCRT`, `bridge_call_and_response`는 표본에 없었다. |
| 파일 시스템 활동 | 18시 14분 56초부터 90초 요청 · 명령 경과 약 91초 | 대상 데몬으로 식별된 파일 시스템 이벤트 0건. 별도 대조 프로세스가 공개 매뉴얼의 메타데이터를 확인한 18건은 전부 검출됐다. 그 밖에 분류되지 않은 출력 1줄이 있었다. |
| 열린 경로 | 18시 14분 56초~18시 16분 28초 · 관리자 권한 15회 | 매번 대상 프로세스 1개가 보였고 절대경로 참조 16건을 확인했다. `ucrt.pem`과 `MobileActivation/ucrt` 일치 0건. 누적 고유 파일 수를 의미하지 않는다. |

관리자 인증 후 대상의 실행 경로와 프로세스가 일치하는지 대조했다. 측정 전후 상태는 모두 대기 상태였고, 표시된 누적 CPU 시간은 양쪽 모두 1.53초였다. 표시 정밀도인 0.01초보다 짧은 작업은 구분할 수 없다.

[Apple의 파일 시스템 관찰 방법](https://developer.apple.com/library/archive/documentation/Performance/Conceptual/FileSystem/Articles/FileSystemCalls.html)에 따라 대상 프로세스와 대조 프로세스로 관찰 범위를 제한했다. [호출 스택 표본](https://developer.apple.com/documentation/xcode/analyzing-cpu-profiles-with-call-tree-views)은 측정 순간에 실행 중인 함수만 보여 준다. Apple의 `sample(1)`은 각 표본을 얻는 동안 프로세스를 잠시 멈췄다가 재개한다. 이 검사에서 상수의 메모리 읽기 자체는 추적하지 않았다.

## 과거에 UCRT 관련 함수가 실행된 근거

30일 범위를 요청해 저장된 macOS 이벤트를 다시 확인했다. 설치본의 Intel 실행 이미지 UUID와 같은 이벤트 1,511건에서 로그를 남긴 코드 위치와 기록된 스택 프레임을 비교했다. 1,511건 전체 중 주 실행 파일의 함수로 발신 위치를 확인한 항목은 109건이다. UCRT 관련 메시지 12건은 모두 발신 위치와 프레임이 같은 함수에 대응했다.

| 로그 발생 위치 | UCRT 관련 이벤트 | 그중 현재 부팅 세션과 프로세스 번호가 일치 |
| --- | ---: | ---: |
| `issueUCRT:withCompletionBlock:` | 7 | 2 |
| `createAndLogError` | 3 | 3 |
| `getUCRTDEPEnrollmentStateWithCompletionBlock:` | 1 | 1 |
| `copyUCRTVersionInfoWithCompletionBlock:` | 1 | 1 |
| **합계** | **12** | **7** |

이 수치는 로그 건수다. 예를 들어 발급 메서드 안에서 로그가 7건 발생했다고 해서 인증서가 7번 발급됐다고 해석할 수 없다. 관련 이벤트마다 보존된 프레임은 하나뿐이어서 호출 경로 전체는 알 수 없다. 명령에서 시계 조정 경고가 발생해 30일치 로그가 전부 보존돼 있다고 보장할 수 없다.

`copy_ucrt_path`와 초기화 코드, `copyUCRT`, `storeUCRT`에 대응하는 기록 위치는 없었다. 이름을 직접 언급한 메시지에서도 `UCRT_FILENAME`, `copy_ucrt_path`, `ucrt.pem`과 캐시 경로는 보이지 않았다. 일반 시동의 경로 생성 코드에서 직접 로그를 출력하는 호출이 보이지 않았다는 점도 고려해야 한다.

## 파일 위치에 대한 판정

- **CONFIRMED** · [Intel 코드가 계산하는 경로](36_intel_ucrt_filename.md)는 `/System/Library/Caches/MobileActivation/ucrt`다. 이 경로와 같은 폴더의 `ucrt.pem`, 그 아래 `ucrt/ucrt.pem`은 경로 재검사에서 모두 존재하지 않았다.
- **CONFIRMED** · [두 bridgeOS 배포본에서 확인한 상대경로](30_bridgeos_ucrt_path.md)는 해당 시스템 컨테이너의 데이터 폴더 아래 `Library/activation_records/ucrt.pem`이다.
- **UNKNOWN** · 이 맥북의 실제 T2에서 어떤 절대경로에 저장했는지, 이번 관찰 범위 밖에서 어떤 함수가 참조했는지는 확인하지 못했다. macOS 프로세스에 대한 관찰만으로 T2 내부 파일 접근을 볼 수 있다고 가정하지 않았다.

이번 조사에서 인증서 발급·저장, 브리지 요청, 서비스 재시작이나 보안 설정 변경을 하지 않았다. 원문 로그, 호출 스택, 열린 파일의 전체 목록을 보고서에 저장하지 않았다.

[관찰 시각과 집계](../data/intel_ucrt_runtime.json) · [기존 로그의 코드 위치 대조](../references/check_intel_ucrt_log_positions.py) · [간접 참조 조사](37_intel_ucrt_indirect.md) · [미확인 항목](09_unverified_items.md) · [목차](../README.md) · [비교 화면](../index.html)
