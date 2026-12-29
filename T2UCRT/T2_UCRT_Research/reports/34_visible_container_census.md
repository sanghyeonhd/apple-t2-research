# 34  현재 Mac에서 사용 중인 컨테이너와 UCRT 경로 확인

2026년 12월 22일 17시 41분 11초~17시 42분 47초 한국 시간 · MacBookPro15,1 · Apple T2 · macOS 15.7.4 (24G517)

**마지막 측정에서 현재 계정의 85개 폴더에 열린 파일 또는 디렉터리 참조가 있었다. 이 Mac의 T2에서 가동 중인 컨테이너 수와 `ucrt.pem`의 실제 절대경로는 UNKNOWN이다.**

[사용 흔적이 있는 85개 최상위 폴더 경로](../data/visible_container_paths.local.txt) · [9회 측정 집계](../data/visible_container_census.json) · [검사 코드](../references/check_visible_containers.py)

경로 목록에는 현재 사용자의 홈을 뜻하는 `~` 아래의 폴더명과 관찰 유형이 들어 있다. 앱 이름 등이 드러날 수 있어 소유자만 읽고 쓸 수 있게 저장했다. 앱 내부 파일명, 프로세스 번호와 데이터 내용은 기록하지 않았다.

## 어느 폴더를 확인했는가

macOS의 `containermanagerd(8)`에서 확인한 사용자 컨테이너 세 위치에 대해 최상위 항목을 전부 집계했다. [Apple의 앱 샌드박스 설명](https://developer.apple.com/documentation/security/accessing-files-from-the-macos-app-sandbox)에 따르면 앱 컨테이너는 처음 실행할 때 생성된다. 폴더 수와 현재 사용 중인 수를 구분했다.

| 현재 계정에서 확인한 경로 | 일반 폴더 | 마지막 측정에서 참조 확인 | 그중 번호가 있는 파일 디스크립터 확인 |
| --- | ---: | ---: | ---: |
| `~/Library/Containers` | 798 | 61 | 6 |
| `~/Library/Group Containers` | 142 | 16 | 16 |
| `~/Library/Daemon Containers` | 12 | 8 | 8 |
| **합계** | **952** | **85** | **30** |

이름이 점으로 시작하는 그룹 폴더 하나를 더하면 검사한 디렉터리는 **953개**다. 이 폴더의 열린 참조는 없었다. 세 위치에서 링크는 없었고, 앱 영역의 일반 파일 한 개는 폴더 수에서 제외했다. 별칭용 `~/Library/GroupContainersAlias` 경로는 존재하지 않았다. 세 차례의 측정 묶음에서 각각 시작·종료 시점에 확인한 폴더 목록은 같았다.

## 사용 여부를 판정한 방법

1. 현재 권한의 `lsof(8)`에 나타난 열린 경로를 위의 최상위 폴더와 대조했다. 프로세스 여러 개가 같은 폴더를 참조해도 한 번만 셌다. 매번 조사 프로그램이 열어 둔 자체 파일을 찾아 집계가 동작하는지 확인했다. 9회 모두 대조군이 보였고 경고는 없었다.
2. 첫 세 번은 86, 86, 86개, 다음은 89, 89, 89개, 마지막은 89, 88, 85개였다. 마지막 세 번 중 최소 한 번 확인한 폴더는 89개, 세 번 모두 확인한 폴더는 85개였다. 각 수치는 그 시점에 관찰된 값이다.
3. 마지막 85개를 중복 없이 나누면 번호가 있는 파일 디스크립터를 확인한 폴더가 30개, 작업 디렉터리로만 쓰인 폴더가 53개, 작업 디렉터리와 실행 파일 또는 매핑 참조가 함께 보인 폴더가 2개였다. 그 순간 파일을 실제로 읽거나 썼는지, 각 폴더를 어느 앱이 독점하는지는 알 수 없다.
4. [NSWorkspace.runningApplications](https://developer.apple.com/documentation/appkit/nsworkspace/runningapplications)로 마지막에 실행 앱 71개를 확인했다. 서로 다른 번들 식별자 60개 가운데 앱 폴더명과 정확히 일치한 13개는 모두 85개 안에 포함됐다. 이 보조 검사로 그룹이나 데몬의 소유 앱을 지정하지 않았다.

## mobileactivationd와 ucrt.pem을 찾은 결과

| 관찰 대상 | 직접 확인한 결과 |
| --- | --- |
| 사용자 컨테이너 이름 | 953개 중 `mobileactivation` 또는 `ucrt`를 포함한 이름이 0개였다. 임의의 UUID 이름은 문자열 검색으로 식별할 수 없다. |
| 데몬 폴더 | 이름 12개 모두 UUID 형식이었다. 9회 모두 8개씩 열린 참조가 보였다. 12개 전부 현재 사용자 소유이고 macOS의 `mobileactivationd` 실행 계정과 소유자가 일치한 폴더는 0개였다. 소유자만으로 사용 가능성을 배제하지 않았다. |
| macOS의 동명 데몬 | 9회 모두 측정 전후에 프로세스 1개가 실행 중이었다. 이 프로세스의 파일 목록은 현재 권한의 `lsof`에 표시되지 않았다. 해당 데몬이 연 컨테이너 수는 미확인이다. |
| 시스템 컨테이너 | `containermanagerd_system(8)`에 기재된 macOS의 `/private/var/containers`는 목록 조회가 거부됐다(`EPERM`). 권한 상승이나 다른 접근은 시도하지 않았다. 이 위치에 T2 경로가 있다는 근거는 없다. |
| 파일명 검사 | 9회 모두 관찰할 수 있는 전체 열린 경로에서 `ucrt.pem`이 0건이었다. Spotlight에서는 `Safari.app`이 1건이고 `ucrt.pem`이 0건이었다. 프로젝트에 실제로 있는 `references/public/ucrt.cer`도 검색되지 않아 색인이 불완전함을 확인했다. |
| 진단 및 마운트 정보 | 사용자·시스템·T2 중계 진단 폴더의 최상위 항목 중 관련 이름이 0건이었다. 마운트 경로에서 bridgeOS, iBridge, Bridge OS, Apple T2로 표시된 항목은 0건이었다. [앞선 공개 진단 검사](33_bridgeos_directory_name.md)에서도 T2의 컨테이너 목록이나 해당 경로를 얻지 못했다. |

## 판정

- **CONFIRMED** · macOS 사용자 영역의 최상위 폴더 수와 각 측정 시점의 열린 참조 수를 확인했다. 파일을 이미 닫았거나 현재 계정에 표시되지 않는 프로세스도 있을 수 있다.
- **INFERRED** · [두 bridgeOS 배포본의 이름 결정 방식](33_bridgeos_directory_name.md)을 적용하면 별도로 생성한 UUID가 디렉터리 이름일 가능성이 있다. `MCMMetadataUUID`와 코드 서명 식별자만으로 폴더명을 계산할 수 없다. 이 Mac의 사용자 데몬 폴더 8개 중 하나를 T2 폴더로 지정할 근거도 없다.
- **UNKNOWN** · 실행 중인 T2 내부 컨테이너 개수, 해당 컨테이너의 절대경로, 이 T2의 UCRT 원문과 DER 기준 SHA-256 지문은 확인하지 못했다. [배포본에서 확인한 상대경로](30_bridgeos_ucrt_path.md)는 시스템 컨테이너의 데이터 폴더를 기준으로 `Library/activation_records/ucrt.pem`이다. 이 조사에서 보호된 레코드와 앱 내부 파일을 열지 않았다.

[참고 자료](../references/source_manifest.json) · [미확인 항목](09_unverified_items.md) · [목차](../README.md) · [비교 화면](../index.html)
