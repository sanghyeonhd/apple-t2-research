# 500GB MacBook Pro의 T2 활성화 상태

2026년 12월 24일 20시 26분 KST 진단 기준 · MacBookPro15,1 · APPLE SSD AP0512M 500.3GB · macOS 15.7.4 (24G517) · iBridge2,3 / J680AP · bridgeOS 11.0.1 (24P6010)

**T2의 mobileactivationd가 production UCRT를 검증하고 활성화 상태를 `Activated`로 기록했다.** 같은 프로세스가 시작할 때 기록한 `should_hactivate`는 `false`다. macOS에서 활성화 잠금은 `Disabled`로 표시됐다. `data_ark` plist 원문은 확보하지 못했다.

[핵심 원문과 행 번호](evidence.txt) · [비교용 JSON](comparison.json) · [서비스 전체 목록](services.md) · [명령별 출력 및 오류](commands.md) · [과거 시작 기록 TSV](startup-history.tsv)

## 타겟과 대조할 값

| 항목 | 이 Mac에서 확인한 값 | 근거와 한계 |
| --- | --- | --- |
| ActivationState | **Activated** | [T2 로그 216행](raw/sysdiagnose/bridgeOS/mobileactivationd.log.2)과 [macOS 로그 448행](raw/10-activation-log.out)이 일치한다. |
| UCRT 종류 | **production** | T2 로그 215행에 검증 성공이 명시돼 있다. 인증서 원문이나 지문은 판정하지 않았다. |
| BuildVersion | **24P6010** | T2 로그 199행과 [기기 속성](raw/15-device-BuildVersion.out)이 일치한다. [BridgeVersion](raw/15-device-BridgeVersion.out)은 `24.16.6010.0.0,0`이다. |
| hactivationEnabled | 미확인 | T2 로그 209행의 시작 시점 판단은 `should_hactivate: false`다. plist 키와 같은 값인지는 확인할 수 없다. |
| BrickState | 미확인 | 해당 키나 값이 나오지 않았다. 부팅 성공만으로 값을 정하지 않았다. |
| uuidString | 미확인 | 부팅 세션, 서비스 기기 ID, 시스템 컨테이너 경로의 UUID는 서로 다른 식별자다. 어느 것도 이 키의 값으로 사용하지 않았다. |
| Activation Lock | **Disabled** | [시스템 정보](raw/18-system-lock.out)와 [NVRAM 읽기 결과](raw/23-local-lock-flag.out) `fm-activation-locked = NO`가 일치한다. 기기의 활성화 여부와 잠금 여부는 구분했다. |

비교용 JSON은 T2 데몬 관측값과 plist 직접 확인값을 분리했다. `data_ark` 아래의 `null`은 미확인을 뜻한다.

## 현재 기록을 식별한 근거

1. [bridgeOS 진단의 taskinfo.txt·ps.txt와 스택 대조](raw/52-archive-checks.out)에서 수집 시점의 `mobileactivationd`는 PID 939였다. 실시간 조회, macOS 진단, T2 진단에서 T2의 BootSessionUUID, 기기 ID, 모델 및 빌드가 일치했다. [T2 통합 로그](raw/48-bridge-log-show.out)에서도 이 데몬의 PID는 939였다.
2. [T2의 mobileactivationd.log.2](raw/sysdiagnose/bridgeOS/mobileactivationd.log.2) 198–216행에서 같은 PID의 빌드, 모델, 활성화 결과를 읽었다. 로그 원문 시각은 `Wed Dec 23 21:59:43 2026`이다. 이 파일 뒤쪽과 다음 두 파일에서 더 새로운 시작 기록은 발견되지 않았다.
3. [macOS의 통합 로그](raw/25-activation-details.out) 30–31행과 71행, [macOS 진단 아카이브](raw/58-host-archive-status.out) 160–162행에도 12월 24일 19시 48분 11초 KST에 bridgeOS 사용 가능, 빌드 24P6010, Activated가 함께 나온다.

```text
MA: main: should_hactivate: false
MA: dealwith_activation: Successfully validated production UCRT.
MA: dealwith_activation: Activation State: Activated
```

**이전 기록과 구분할 점** · [5개 파일의 시작 기록 43건](startup-history.tsv)을 파일 순서대로 대조했다. 24P6010에서 상태가 기록된 11건 중 앞선 10건은 Unactivated였고 마지막 PID 939는 Activated였다. [과거 로그](raw/sysdiagnose/bridgeOS/mobileactivationd.log.3) 281–300행의 `should_hactivate: true`와 Hactivation 메시지는 빌드 21P4222, 기기 유형 iFPGA_XGSC0, PID 103에서 나왔다. 이력에는 1970년 시각과 시간 역행이 있으며 `log show`도 시계 조정 경고를 냈다. 이 때문에 로그 시각에만 의존하지 않고 파일 순서, 빌드, 프로세스와 수집 시점의 스택을 대조했다. TSV의 빈칸은 해당 기록에 명시된 값이 없다는 뜻이다.

**UCRT 재발급 기록** · [최근 1시간 로그](raw/10-activation-log.out) 698·772·1505·1794행에 `findmydeviced`의 `activationLock = true` UCRT 요청 실패가 4건 있다. 오류는 MobileActivation −5, 하위 ServerErrorDomain 403이다. 이는 진단 전 macOS가 요청한 잠금 상태다. 이미 검증된 production UCRT의 잠금 속성이나 서버의 현재 등록 상태는 여기서 확정할 수 없다. DCRT·SDCRT 관련 오류도 별도로 관측됐다. 이번 조사에서 재발급이나 잠금 변경을 요청하지 않았다.

## 요청별 실행 결과

| 조회 | 결과 |
| --- | --- |
| 1. dumpstate / browse | [원문](raw/05-dumpstate.out)의 45행에 Mac 서비스 14개, 122행에 T2 서비스 30개, 287행에 브리지 연결용 Local Services 14개가 있다. [browse -t 10](raw/11-browse.out)은 localbridge를 표시하고 10초 후 종료했다. 서비스명은 [전체 표](services.md)와 [TSV](services.tsv)에 정리했다. 기존 /tmp/rd.txt는 그대로 두었다. |
| 2. netcat / relay / nc | activation과 sysdiagnose에 대한 netcat, activation에 대한 127.0.0.1 한정 relay가 모두 코드 69로 종료됐다. [remoted 로그](raw/34-remotectl-log.out) 43·58·73행에 클라이언트 권한 부족이 명시됐다. 리스너가 열리지 않았고 [nc](raw/51-localhost-nc.err)도 연결 거부로 끝났다. 서비스에 요청 본문을 보내지 않았다. |
| 2. trampoline | [usage](raw/17-trampoline-usage.err)를 확인했다. 인수 없는 호출과 `-h`는 모두 코드 64였다. 이 빌드의 구문은 서비스명과 실행 명령을 받으며 기기 UUID를 지정하는 조회 형식이 없다. 읽기 전용 범위에서 실행할 조회 명령을 확인할 수 없어 서비스에 명령을 붙여 실행하지 않았다. |
| 3. show / get-property | [show](raw/07-show.out)와 dumpstate의 T2 목록이 일치했다. `com.apple.mobileactivationd.bridge`는 ServiceVersion 1, UsesRemoteXPC true, EncryptSocketData false다. 기기에서 BuildVersion을 읽었다. 서비스 범위의 BuildVersion과 양쪽의 ActivationState·BrickState·hactivationEnabled·uuidString·UCRT·UCRTType은 `No such property`(66)였다. |
| 4. sysdiagnose | 승인 후 확인한 결과 [이미 root로 실행 중이던 수집](raw/12-sysdiag-running.out)이 데스크탑에 저장됐다. 같은 명령을 다시 실행하지 않았다. 기존 프로세스의 콘솔 출력과 종료 코드는 수집하지 못했다. macOS와 내부 bridgeOS 압축 파일은 각각 목차 및 통합 로그 조회를 완료했다. |
| 5. macOS 파일과 로그 | [var/db 이름 검색](raw/08-activation-paths.out)의 유일한 결과는 DuetActivityScheduler다. [lsof](raw/09-lsof.out) 5행은 앱 프레임워크 등의 이름이었다. 추가 파일 검색에서 [이전 T2 진단 보고서](raw/19-named-files.out)를 찾았으나 [읽기 거부](raw/21-mobileactivationd-ips.err)가 발생했다. [접근 제한 경로](raw/19-named-files.err)도 기록했다. 별도 sudo는 실행하지 않았다. |
| 6. echo-file | 세 목록에서 이름에 echo 또는 file이 들어가는 서비스는 0개다. [echo](raw/27-echo.err)와 [get-property](raw/16-com.apple.internal.xpc.remote.echo.err)도 서비스 미발견으로 끝났다. 다른 이름으로 제공된다는 근거는 없다. 파일 전송은 재시도하지 않았다. |

## 진단 원본과 검색 범위

데스크탑 원본은 `sysdiagnose_2026.12.24_20-26-24+0900_macOS_MacBookPro15-1_24G517.tar.gz`다. 내부에 `bridge_sysdiagnose_2026.12.24_11-26-24+0000_Bridge-OS_Bridge_24P6010.tar.gz`가 있다. [macOS 목차](raw/41-diagnosis-inventory.out) · [bridgeOS 목차](raw/45-bridge-inventory.out) · [브리지 관련 파일](raw/46-bridge-names.out)

- [키워드 집계](raw/49-key-scan.out)는 별도 압축 파일과 통합 로그를 제외하고 macOS 1,565개, bridgeOS 150개 파일의 바이트 문자열을 대조한 결과다. 양쪽 통합 로그는 별도로 `log show`로 조회했다. 현재 권한과 진단에 수록된 범위에서만 판단했다.
- T2 쪽의 MobileActivation 로그 5개와 요청 안의 ActivationInfoXML을 확인했다. 요청에 들어 있는 `ActivationLockIntended`는 의도한 상태다. 응답이나 `data_ark`의 저장값으로 해석하지 않았다. 별도 저장된 `ucrt_oob_su_request.txt`의 빌드는 구버전 21P4222였다.
- 검색된 macOS `UUIDString` 3건은 Spotlight 진단에, `activation_state` 2건은 launchctl 알림 이름에 있었다. T2 로그의 `GetActivationStateRequest` 90건과 `GetActivationLockStateRequest` 20건은 요청 이름이다. [집계 및 교차 확인](raw/59-comparison-checks.out)
- [원문 출력 폴더](raw/)와 데스크탑 진단 파일에는 기기 식별값, 로그, 인증 관련 요청 데이터가 포함된다. 외부 공유용으로는 식별값을 뺀 비교용 JSON을 권장한다. 원본 진단과 기존 파일은 수정하지 않았다. 재부팅, DFU, 설정 변경, NVRAM 쓰기는 하지 않았다.

[원본 경로와 SHA-256 대조 결과](provenance.json) · [수집 및 분석에 사용한 코드 보관본](methods.zip)
