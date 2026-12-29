# 35  관리자 권한으로 확인한 macOS 시스템 컨테이너와 mobileactivationd

2026년 12월 22일 17시 52분~17시 55분 한국 시간 · MacBookPro15,1 · Apple T2 · macOS 15.7.4

**macOS가 `/private/var/containers`에 대해 반환한 직속 항목 수는 여섯 번 모두 0개였다. 관리자 권한에서 관찰한 `mobileactivationd`의 절대경로 참조 16건에도 해당 폴더와 `ucrt.pem`은 없었다.** 디렉터리 이름 목록은 관리자 권한에서도 읽기가 거부됐다. 이 Mac의 T2 내부 저장 위치는 미확인이다.

## 권한에 따라 무엇이 달라졌는가

[이전 조사](34_visible_container_census.md)에서 접근이 거부된 대상을 macOS의 `containermanagerd_system(8)`에 기재된 시스템 컨테이너 위치로 한정했다. macOS의 관리자 인증 창에서 승인된 조사 프로세스가 실행됐고 유효 사용자 ID가 0인지 직접 확인했다.

| 측정 항목 | 일반 사용자 | 관리자 인증 후 |
| --- | --- | --- |
| `/private/var/containers` 목록 조회 | EPERM | EPERM |
| 실행 중인 macOS `mobileactivationd` | 1개 | 1개 |
| 열린 파일 목록에서 관찰된 대상 프로세스 | 0개 | 1개 |
| 절대경로 참조 건수 | 미확인 | 16건 |
| 이 중 시스템 컨테이너 아래의 참조 | 미확인 | 0건 |
| 이 중 파일명이 `ucrt.pem`인 참조 | 미확인 | 0건 |

목록 조회가 첫 단계에서 거부돼 하위 항목의 이름을 순회하거나 개별 메타데이터 식별자를 대조하지 못했다. [Apple의 파일 시스템 권한 설명](https://developer.apple.com/forums/thread/678819)에 따르면 강제 접근 제어는 루트 프로세스에도 적용된다. 이 Mac에서 어떤 보호 규칙이 거부했는지는 오류 번호만으로 판정하지 않았다. SIP와 개인정보 보호 설정을 변경하지 않았다.

열린 경로는 해당 프로세스에 한해 시점별로 확인했다. 관리자 측정의 16건은 서로 다른 파일 수를 뜻하지 않는다. 이미 닫았거나 나중에 열 파일은 포함되지 않을 수 있다. 개별 파일 내용과 무관한 경로 이름은 저장하지 않았다.

## 목록과 별도로 측정한 디렉터리 항목 수

[Apple XNU의 getattrlist(2) 설명](https://github.com/apple-oss-distributions/xnu/blob/main/bsd/man/man2/getattrlist.2#L1013-L1018)에 따르면 `ATTR_DIR_ENTRYCOUNT`는 해당 디렉터리의 직속 파일 시스템 객체 수다. 합성 항목과 `.`, `..`는 제외한다. 일반 사용자 권한에서 디렉터리 자체의 이 속성을 읽었다. 디렉터리 유형과 요청한 속성의 반환 비트를 모두 검사해, 반환되지 않은 값을 0으로 계산하는 경우를 배제했다.

| 대상 | 첫 번째 측정 | 두 번째 측정 |
| --- | --- | --- |
| `/private/var/containers` | 17시 53분 44~46초 · 0, 0, 0 | 17시 54분 56~58초 · 0, 0, 0 |
| 같은 볼륨의 임시 대조 폴더 | 0 → 3 → 0 | 0 → 3 → 0 |
| 보고서 폴더의 직접 집계와 반환값 | 34개 일치 | 34개 일치 |

임시 대조 폴더에 일반 파일, 점으로 시작하는 파일, 하위 폴더를 하나씩 만들고 지웠다. 보고서 대조는 이 35번 보고서를 쓰기 전에 했다. 대상 경로에 따로 마운트된 볼륨이나 하위 마운트는 확인되지 않았다. `/Library` 아래의 `Containers`, `Group Containers`, `Daemon Containers` 세 경로도 존재하지 않았다.

## 프로그램에서 확인한 파일명과 실제 파일의 차이

- **CONFIRMED** · 이 Mac의 Apple 서명을 검증한 `/usr/libexec/mobileactivationd`에서 Intel용 코드와 ARM용 코드에 각각 독립된 문자열 `ucrt.pem`을 한 번씩 확인했다. 두 코드에서 `/var/containers/`와 `activation_records`라는 문자열은 발견되지 않았다. launchd 설정에 고정된 컨테이너 경로가 없었으며, 서명에서 `com.apple.security.system-container` 권한도 확인되지 않았다. 동적으로 구성되는 경로의 존재 여부는 이 검사로 판단할 수 없다.
- **INFERRED** · 이 시점에 macOS가 보고한 해당 디렉터리의 일반 파일 시스템 항목 수에 따르면, 그 아래에 실제 하위 컨테이너나 `ucrt.pem`이 저장돼 있을 가능성은 낮다. 이름별 직접 검증은 완료되지 않았다.
- **UNKNOWN** · 이 Mac의 다른 위치에 같은 이름의 파일이 있는지, 실행 중인 T2에 할당된 시스템 컨테이너의 개수와 절대경로, 기기 UCRT 원문 및 SHA-256 지문은 확인하지 못했다. [bridgeOS 배포본의 상대경로](30_bridgeos_ucrt_path.md)를 macOS의 시스템 컨테이너 위치와 결합하지 않았다.

[관리자 검사와 측정 데이터](../data/system_container_scope.json) · [항목 수 검사 코드](../references/check_system_dir_count.py) · [출처 목록](../references/source_manifest.json) · [미확인 사항](09_unverified_items.md) · [목차](../README.md) · [비교 화면](../index.html)
