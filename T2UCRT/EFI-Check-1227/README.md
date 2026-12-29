# WD 외장하드의 OpenCore 제거 및 A2141 복제 기록 대조

> 이 문서는 FAT32 복구 전의 기록이다. 이후 12월 27일 16시 32분에 EFI를 200.0MB FAT32로 복구했다. [최신 작업 결과](../WD-FAT32-1227/README.md)

## 처음 제작한 EFI와 현재 상태 비교

12월 27일 16시 27분에 WD Elements의 상태를 다시 읽었다. **OpenCore는 제거됐지만 처음 제작한 EFI와 현재 EFI는 다르다.** 이번 대조에서는 외장하드에 쓰거나 포맷하지 않았다. [수치와 시동 파일 해시](WD-history-comparison.json)

| 항목 | 12월 22일 01시 08분 재연결 기록 | 12월 27일 16시 27분 |
|---|---|---|
| GPT 순서와 파티션 유형 | 두 번째, EFI | 두 번째, EFI |
| 볼륨 이름 | EFI | EFI |
| 시작 위치 | 874,340,417,536바이트 | 874,340,417,536바이트 |
| 파일 시스템 | FAT32 | FAT16 |
| 크기 | 199,999,488바이트 | 199,229,440바이트 |
| 다음 Catalina 설치 파티션까지 빈 공간 | 0바이트 | 770,048바이트(752KiB) |

12월 21일 작업 전에는 이 외장하드에 EFI가 없었다. 기존 Elements 데이터를 보존하려고 확보한 빈 공간에 23시 11분경 `diskutil addPartition`으로 EFI 유형의 200MB 파티션을 추가했다. 이어 Catalina 설치 파티션과 APFS 컨테이너를 만들었다. [실제 파티션 작업 기록](/Users/deniallee/Documents/CatalinaExternal-Recovery/04_EXTERNAL_DISK_LAYOUT.md)

[제작 스크립트](/Users/deniallee/Documents/CatalinaExternal-Recovery/scripts/make_installer_volume.sh)는 FAT 상태를 확인하고 필요할 때 `newfs_msdos`로 이름이 EFI인 FAT32 볼륨을 만들도록 작성됐다. [작업 일지](/Users/deniallee/Documents/CatalinaExternal-Recovery/SESSION_STATE.md)는 포맷 실행을 기록했고 [완료 기록](/Users/deniallee/Documents/CatalinaExternal-Recovery/05_INSTALLATION_PROGRESS.md)과 이튿날 재연결 측정 결과도 FAT32로 일치한다. 당시 스크립트에 OpenCore를 설치하는 단계는 없다. 당시 EFI 안의 모든 파일을 나열하거나 해시를 저장한 기록은 찾지 못했다.

두 번째 EFI와 세 번째 Catalina 설치 파티션은 별개다. 12월 22일 01시 10분에 비교한 Apple BaseSystem과 외장 설치 볼륨의 `boot.efi` 해시는 이번에 다시 계산한 값과 일치한다. 12월 23일 추가한 Sequoia 설치 볼륨도 지정된 시동 파일과 설치 표시 파일을 확인했다. 두 볼륨의 실제 시동은 시험하지 않았다.

12월 23일에는 200.0MB였고 12월 27일 14시 27분 A2141 복제 준비 전에는 이미 199.2MB였다. 16시 23분 OpenCore 제거 전후 모두 199,229,440바이트 FAT16이었다. 당시 제거 작업이 바꾼 것은 OpenCore 파일과 그 하위 폴더다. 파티션 크기와 형식이 바뀐 정확한 시각과 실행 명령은 확정하지 못했다.

## 최종 상태

**2026년 12월 27일 16시 23분에 WD 외장하드의 OpenCore를 제거했다.** 원래 EFI 파일 백업이 없어 12월 23일의 파티션 크기나 내부 파일을 복원하지는 않았다. 현재 EFI 파티션은 199,229,440바이트이며, 읽기 전용으로 다시 열어 확인한 결과 빈 `EFI` 폴더만 남았다. [제거 후 목록](WD-EFI-after.json) · [최종 검사](wd-result.json)

제거 직전의 OpenCore 파일 74개를 [작업용 맥의 별도 폴더](</Users/deniallee/Library/Application Support/T2UCRT/WD-EFI-20261227-dgo7_rai>)에 백업했다. 74개 모두 제거 전후에 백업의 SHA-256이 기존 검사 결과와 일치했다. 이 폴더는 OpenCore가 있던 상태의 백업이다.

WD의 파티션 5개는 위치, 크기, 식별자가 그대로다. 두 설치 볼륨의 시동 파일 지정과 시동 파일 해시를 재확인했다. 설치 파일 9개는 제거 전 전체 해시를 비교했고 제거 후에는 크기·수정 시각·파일 번호를 확인했다. WD의 EFI만 마운트 해제했고 나머지 볼륨은 연결해 두었다. 다른 맥이나 펌웨어의 시동 설정은 변경하지 않았다. 실제 시동은 시험하지 않았다.

## 제거 전 조사

2026년 12월 27일 한국 시각 기준. 현재 연결된 WD Elements와 작업용 맥의 EFI는 읽기 전용으로 열어 확인한 뒤 검사에 사용한 임시 마운트만 해제했다. WD의 일반 볼륨은 연결된 상태로 두었다. A2141은 연결하지 않고 두 번의 복제 기록으로 확인했다.

### EFI에서 확인한 내용

**제거 전 WD 외장하드에는 OpenCore가 있었다.** `EFI/BOOT/BOOTx64.efi`, `EFI/OC/OpenCore.efi`, `EFI/OC/config.plist`가 함께 있었고, 드라이버와 도구 폴더도 [OpenCore 공식 문서의 디렉터리 구조](https://github.com/acidanthera/OpenCorePkg/blob/master/Docs/Configuration.tex#L411-L495)와 일치했다. 파일 존재만으로 실제 시동에 쓰였는지, 설정이 유효했는지, 누가 설치했는지 알 수 없다.

| 검사 항목 | WD 외장하드 | 작업용 맥 |
|---|---|---|
| EFI 파일 시스템 | FAT16 | FAT32 |
| SHA-256을 계산한 파일 | 74개 | 148개 |
| OpenCore 실행 파일 및 설정 | 둘 다 있음 | 두 경로 모두 없음 |
| 공통 경로 | `EFI/BOOT/BOOTx64.efi` | 대소문자를 무시하면 같은 경로이나 내용은 다름 |

숨김 관리 폴더와 메타데이터 파일은 검사 대상에서 제외했다. 양쪽에서 검사한 파일 중 SHA-256이 같은 파일은 0개였다. [WD 목록](WD-EFI.json) · [작업용 맥 목록](Host-EFI.json) · [비교 결과](comparison.json)

12월 23일 [외장하드 구성 기록](../Catalina-A2141/Elements-before-sequoia.json)과 비교하면 EFI 시작 위치는 같고 용량이 199,999,488바이트에서 199,229,440바이트로 752KiB 줄었다. 파티션과 볼륨 식별자 조합도 달라졌다. 12월 27일 복제 작업 전에 이미 199.2MB로 표시됐다. WD EFI의 검사 파일 수정 시각은 12월 25일 18시 12분부터 18시 22분 사이다. 수정 시각은 복사 시 보존될 수 있다. 12월 23일 EFI 내부 파일 목록이나 해시가 없어 당시에 OpenCore가 있었는지, 어떤 파일이 바뀌었는지 특정할 수 없다.

## 1TB A2141에 복제한 범위

두 번 모두 작업용 맥의 macOS와 데이터를 A2141의 약 967GB APFS 영역에 복원하고 별도 약 33GB 파티션에 Sequoia 설치 미디어를 만들었다. WD와 작업용 맥의 독립 EFI 파티션을 통째로 복사하는 명령은 없었다. 따라서 복제 기록은 WD에 있는 OpenCore가 A2141로 옮겨졌다는 근거가 되지 않는다.

| 항목 | 12월 23일 | 12월 27일 |
|---|---|---|
| Apple Software Restore 원본 | 실행 중인 작업용 맥의 시동 볼륨 | 업데이트 준비본과 구분해 실행 중인 시동 스냅샷을 지정 |
| 복원한 macOS | Sequoia 15.7.4 (24G517) | Sequoia 15.7.4 (24G517) |
| 당시 원본과 시동 핵심 파일 비교 | [11개 모두 일치](../Catalina-A2141/Replica-boot.json) | [11개 모두 일치](../Sequoia-TDM-1TB-1227/boot-check.json) |
| 실행한 복제 코드 | [첫 번째](../Catalina-A2141/replicate.py) | [두 번째](../Sequoia-TDM-1TB-1227/transfer.py) |

비교된 `boot.efi`는 APFS의 System과 Preboot에 있다. 별도 FAT EFI 파티션의 `BOOTx64.efi`와는 경로와 역할이 다르다. 위 검사는 각각 당시 원본과 대조한 결과다. 두 날짜의 복제본을 서로 직접 비교한 기록은 없다.

최근 [폴더 검사](../Sequoia-TDM-1TB-1227/folders.json)에서는 사용자 폴더 7개와 응용 프로그램 폴더에 있는 숨김 항목을 제외한 최상위 항목 568개의 이름과 유형이 일치했고 비교 가능한 일반 파일의 크기 차이는 0건이었다. 모든 하위 파일의 내용, 현재 A2141의 EFI, 실제 부팅 및 로그인 여부는 확인하지 않았다.

## 외장 설치 미디어

Catalina와 Sequoia 설치 볼륨에는 각각 설치 미디어 표시 파일이 있고 시동 파일이 `System/Library/CoreServices/boot.efi`로 지정돼 있다. 이번에 계산한 두 시동 파일 해시는 [현재 시동 파일 기록](installer-boot.json)에 남겼다. 두 설치 볼륨의 식별자는 12월 23일과 27일 복제 준비 기록에 일치한다.

[설치 파일 SHA-256 대조](verification.json) 결과는 9개 모두 일치했다. Catalina는 [이전 원본 기록](../Catalina-A2141/apple-files.sha256.json)에 있는 8개를 확인했다. Sequoia는 15,653,327,810바이트인 SharedSupport.dmg 전체가 [12월 23일 원본](../Catalina-A2141/Sequoia-24H350-verified.json) 및 [12월 27일 A2141 설치 미디어 기록](../Sequoia-TDM-1TB-1227/media-check.json)과 일치했다.
