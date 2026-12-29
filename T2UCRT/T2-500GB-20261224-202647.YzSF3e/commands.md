# 진단 명령 및 원문 출력

기록 90건 · 시각은 한국 시간 · RC는 각 명령의 종료 코드다. 번호는 항목을 구분하며 일부 조회는 동시에 진행했다.

각 명령 아래에서 표준 출력, 표준 오류, 실행 시각과 종료 코드가 담긴 JSON을 열 수 있다. 0 B는 빈 파일이다. 긴 출력과 식별값이 있는 파일은 원문 링크로 제공한다. 접근 권한이 있는 사용자만 열람하는 것이 좋다.

명령은 결과 폴더 기준으로 기록했다. 파이프라인은 zsh의 pipefail을 켰다. 임시 압축 해제 경로는 .analysis이고 추출이 끝난 중간 복사본은 정리했다. 실제 진단 원본은 데스크탑에 있다. 진단 자료를 생성한 기존 sysdiagnose 프로세스는 12번에서 확인했다. 이 기록에는 직접 실행한 조회만 포함했다.

사용자가 알려 준 이전 echo-file 오류는 아래와 같다. 파일을 보내는 재시도는 하지 않았다.

```text
Sending ... to localbridge. remotectl: Service com.apple.internal.xpc.remote.echo not found.
```

## 01-host

20:26:48–20:26:48 · RC 0 · 완료

```sh
sw_vers; sysctl -n hw.model; diskutil info / | grep -E 'Device Identifier|APFS Physical Store|Disk Size'; diskutil info disk0 | grep -E 'Device Identifier|Device / Media Name|Disk Size|Device Location'; system_profiler SPiBridgeDataType
```

[stdout · 636 B](raw/01-host.out) · [stderr · 0 B](raw/01-host.err) · [실행 정보](raw/01-host.json)

## 02-usage

20:26:48–20:26:48 · RC 64 · 인수 없이 사용법만 출력했다.

```sh
/usr/libexec/remotectl
```

[stdout · 0 B](raw/02-usage.out) · [stderr · 936 B](raw/02-usage.err) · [실행 정보](raw/02-usage.json)

```text
usage: remotectl list
usage: remotectl show (type|name|uuid|trait)
usage: remotectl get-property (type|name|uuid|trait) [service] property
usage: remotectl dumpstate
usage: remotectl browse [-d (type|name|uuid)] [-t timeout]
usage: remotectl echo [-v service_version] [-d (type|name|uuid|trait)]
usage: remotectl echo-file (type|name|uuid|trait) path
usage: remotectl eos-echo
usage: remotectl netcat (type|name|uuid|trait) service
usage: remotectl relay [-b address] [-p port] [-s] (type|name|uuid|trait) service
usage: remotectl convert-bridge-version plist-in-path bin-out-path
usage: remotectl heartbeat (type|name|uuid|trait)
usage: remotectl trampoline [-2 fd] service_name command args ... [ -- [-2 fd] service_name command args ... ]
usage: remotectl reset (type|name|uuid|trait)
usage: remotectl alias (type|name|uuid|trait) alias
usage: remotectl synctime (type|name|uuid|trait)
usage: remotectl identity (show|create|delete)
```

## 03-list

20:26:48–20:26:48 · RC 0 · 완료

```sh
/usr/libexec/remotectl list
```

[stdout · 112 B](raw/03-list.out) · [stderr · 0 B](raw/03-list.err) · [실행 정보](raw/03-list.json)

```text
E0E57F47-36BA-4435-9046-96E9213A90FD localbridge      iBridge2,3   J680AP   11.0.1 (24P6010/24.16.6010.0.0,0) -
```

## 04-old-rd

20:26:48–20:26:49 · RC 0 · 완료

```sh
ls -ld /tmp/rd.txt
```

[stdout · 62 B](raw/04-old-rd.out) · [stderr · 0 B](raw/04-old-rd.err) · [실행 정보](raw/04-old-rd.json)

```text
-rw-r--r--@ 1 deniallee  wheel  7992 Dec 24 20:22 /tmp/rd.txt
```

## 05-dumpstate

20:26:49–20:26:49 · RC 0 · 기존 /tmp/rd.txt를 보존하기 위해 이 명령의 stdout을 새 파일에 저장했다.

```sh
/usr/libexec/remotectl dumpstate
```

[stdout · 8,049 B](raw/05-dumpstate.out) · [stderr · 0 B](raw/05-dumpstate.err) · [실행 정보](raw/05-dumpstate.json)

## 06-sections

20:26:49–20:26:49 · RC 0 · 완료

```sh
grep -n -i 'Services' raw/05-dumpstate.out
```

[stdout · 104 B](raw/06-sections.out) · [stderr · 0 B](raw/06-sections.err) · [실행 정보](raw/06-sections.json)

```text
45:	Services:
122:	Services:
178:		com.apple.RestoreRemoteServices.restoreserviced
287:	Local Services:
```

## 07-show

20:26:49–20:26:49 · RC 0 · 완료

```sh
/usr/libexec/remotectl show localbridge
```

[stdout · 3,463 B](raw/07-show.out) · [stderr · 0 B](raw/07-show.err) · [실행 정보](raw/07-show.json)

## 08-activation-paths

20:26:49–20:26:49 · RC 0 · 완료

```sh
ls /private/var/db/ | grep -i activ
```

[stdout · 22 B](raw/08-activation-paths.out) · [stderr · 0 B](raw/08-activation-paths.err) · [실행 정보](raw/08-activation-paths.json)

```text
DuetActivityScheduler
```

## 09-lsof

20:26:49–20:26:55 · RC 0 · 완료

```sh
/usr/sbin/lsof | grep -i -E 'activation|bridge'
```

[stdout · 1,025 B](raw/09-lsof.out) · [stderr · 0 B](raw/09-lsof.err) · [실행 정보](raw/09-lsof.json)

## 10-activation-log

20:26:55–20:29:00 · RC 0 · 완료. 시계 조정 경고가 있어 로그 순서와 PID도 대조했다.

```sh
/usr/bin/log show --last 1h --predicate 'eventMessage CONTAINS[c] "activation"'
```

[stdout · 878,340 B](raw/10-activation-log.out) · [stderr · 76 B](raw/10-activation-log.err) · [실행 정보](raw/10-activation-log.json)

```text
Wall Clock adjustment detected - results might be strange while using --end
```

## 11-browse

20:29:00–20:29:10 · RC 0 · localbridge 연결 표시 후 10초 탐색 종료. 종료 코드 0.

```sh
/usr/libexec/remotectl browse -t 10
```

[stdout · 95 B](raw/11-browse.out) · [stderr · 0 B](raw/11-browse.err) · [실행 정보](raw/11-browse.json)

```text
CONNECT          localbridge (E0E57F47-36BA-4435-9046-96E9213A90FD)
Browse Complete: timed out
```

## 12-sysdiag-running

20:27:11–20:27:11 · RC 0 · 기존 관리자 수집 프로세스 관찰. 해당 프로세스의 자체 콘솔 출력과 종료 코드는 확보하지 못했다.

```sh
ps -axo pid,uid,etime,stat,command | grep -E ' (sudo )?(/usr/bin/)?sysdiagnose( |$)' | grep -v grep
ls -ld /private/var/tmp/*sysdiagnose*(N) ~/Desktop/*sysdiagnose*(N)
```

[stdout · 211 B](raw/12-sysdiag-running.out) · [stderr · 0 B](raw/12-sysdiag-running.err) · [실행 정보](raw/12-sysdiag-running.json)

## 13-sysdiag-man

20:27:11–20:27:11 · RC 0 · 완료

```sh
man sysdiagnose | col -bx
```

[stdout · 4,361 B](raw/13-sysdiag-man.out) · [stderr · 0 B](raw/13-sysdiag-man.err) · [실행 정보](raw/13-sysdiag-man.json)

## 14-show-uuid

20:27:11–20:27:11 · RC 0 · 완료

```sh
/usr/libexec/remotectl show E0E57F47-36BA-4435-9046-96E9213A90FD
```

[stdout · 3,463 B](raw/14-show-uuid.out) · [stderr · 0 B](raw/14-show-uuid.err) · [실행 정보](raw/14-show-uuid.json)

## 15-activation-ActivationLockEnabled

20:27:12–20:27:12 · RC 66 · 해당 범위에서 속성 미제공. 값이 false인지는 판단할 수 없다.

```sh
/usr/libexec/remotectl get-property E0E57F47-36BA-4435-9046-96E9213A90FD com.apple.mobileactivationd.bridge ActivationLockEnabled
```

[stdout · 0 B](raw/15-activation-ActivationLockEnabled.out) · [stderr · 102 B](raw/15-activation-ActivationLockEnabled.err) · [실행 정보](raw/15-activation-ActivationLockEnabled.json)

```text
remotectl: No such property "ActivationLockEnabled" on localbridge/com.apple.mobileactivationd.bridge
```

## 15-activation-ActivationLockStatus

20:27:12–20:27:12 · RC 66 · 해당 범위에서 속성 미제공. 값이 false인지는 판단할 수 없다.

```sh
/usr/libexec/remotectl get-property E0E57F47-36BA-4435-9046-96E9213A90FD com.apple.mobileactivationd.bridge ActivationLockStatus
```

[stdout · 0 B](raw/15-activation-ActivationLockStatus.out) · [stderr · 101 B](raw/15-activation-ActivationLockStatus.err) · [실행 정보](raw/15-activation-ActivationLockStatus.json)

```text
remotectl: No such property "ActivationLockStatus" on localbridge/com.apple.mobileactivationd.bridge
```

## 15-activation-ActivationState

20:27:12–20:27:12 · RC 66 · 해당 범위에서 속성 미제공. 값이 false인지는 판단할 수 없다.

```sh
/usr/libexec/remotectl get-property E0E57F47-36BA-4435-9046-96E9213A90FD com.apple.mobileactivationd.bridge ActivationState
```

[stdout · 0 B](raw/15-activation-ActivationState.out) · [stderr · 96 B](raw/15-activation-ActivationState.err) · [실행 정보](raw/15-activation-ActivationState.json)

```text
remotectl: No such property "ActivationState" on localbridge/com.apple.mobileactivationd.bridge
```

## 15-activation-ActivationStateAcknowledged

20:27:12–20:27:12 · RC 66 · 해당 범위에서 속성 미제공. 값이 false인지는 판단할 수 없다.

```sh
/usr/libexec/remotectl get-property E0E57F47-36BA-4435-9046-96E9213A90FD com.apple.mobileactivationd.bridge ActivationStateAcknowledged
```

[stdout · 0 B](raw/15-activation-ActivationStateAcknowledged.out) · [stderr · 108 B](raw/15-activation-ActivationStateAcknowledged.err) · [실행 정보](raw/15-activation-ActivationStateAcknowledged.json)

```text
remotectl: No such property "ActivationStateAcknowledged" on localbridge/com.apple.mobileactivationd.bridge
```

## 15-activation-BrickState

20:27:12–20:27:12 · RC 66 · 해당 범위에서 속성 미제공. 값이 false인지는 판단할 수 없다.

```sh
/usr/libexec/remotectl get-property E0E57F47-36BA-4435-9046-96E9213A90FD com.apple.mobileactivationd.bridge BrickState
```

[stdout · 0 B](raw/15-activation-BrickState.out) · [stderr · 91 B](raw/15-activation-BrickState.err) · [실행 정보](raw/15-activation-BrickState.json)

```text
remotectl: No such property "BrickState" on localbridge/com.apple.mobileactivationd.bridge
```

## 15-activation-BuildVersion

20:27:12–20:27:12 · RC 66 · 해당 범위에서 속성 미제공. 값이 false인지는 판단할 수 없다.

```sh
/usr/libexec/remotectl get-property E0E57F47-36BA-4435-9046-96E9213A90FD com.apple.mobileactivationd.bridge BuildVersion
```

[stdout · 0 B](raw/15-activation-BuildVersion.out) · [stderr · 93 B](raw/15-activation-BuildVersion.err) · [실행 정보](raw/15-activation-BuildVersion.json)

```text
remotectl: No such property "BuildVersion" on localbridge/com.apple.mobileactivationd.bridge
```

## 15-activation-EncryptSocketData

20:27:12–20:27:12 · RC 0 · 완료

```sh
/usr/libexec/remotectl get-property E0E57F47-36BA-4435-9046-96E9213A90FD com.apple.mobileactivationd.bridge EncryptSocketData
```

[stdout · 6 B](raw/15-activation-EncryptSocketData.out) · [stderr · 0 B](raw/15-activation-EncryptSocketData.err) · [실행 정보](raw/15-activation-EncryptSocketData.json)

```text
false
```

## 15-activation-ServiceVersion

20:27:12–20:27:12 · RC 0 · 완료

```sh
/usr/libexec/remotectl get-property E0E57F47-36BA-4435-9046-96E9213A90FD com.apple.mobileactivationd.bridge ServiceVersion
```

[stdout · 2 B](raw/15-activation-ServiceVersion.out) · [stderr · 0 B](raw/15-activation-ServiceVersion.err) · [실행 정보](raw/15-activation-ServiceVersion.json)

```text
1
```

## 15-activation-UCRT

20:27:12–20:27:12 · RC 66 · 해당 범위에서 속성 미제공. 값이 false인지는 판단할 수 없다.

```sh
/usr/libexec/remotectl get-property E0E57F47-36BA-4435-9046-96E9213A90FD com.apple.mobileactivationd.bridge UCRT
```

[stdout · 0 B](raw/15-activation-UCRT.out) · [stderr · 85 B](raw/15-activation-UCRT.err) · [실행 정보](raw/15-activation-UCRT.json)

```text
remotectl: No such property "UCRT" on localbridge/com.apple.mobileactivationd.bridge
```

## 15-activation-UCRTType

20:27:12–20:27:12 · RC 66 · 해당 범위에서 속성 미제공. 값이 false인지는 판단할 수 없다.

```sh
/usr/libexec/remotectl get-property E0E57F47-36BA-4435-9046-96E9213A90FD com.apple.mobileactivationd.bridge UCRTType
```

[stdout · 0 B](raw/15-activation-UCRTType.out) · [stderr · 89 B](raw/15-activation-UCRTType.err) · [실행 정보](raw/15-activation-UCRTType.json)

```text
remotectl: No such property "UCRTType" on localbridge/com.apple.mobileactivationd.bridge
```

## 15-activation-UsesRemoteXPC

20:27:12–20:27:12 · RC 0 · 완료

```sh
/usr/libexec/remotectl get-property E0E57F47-36BA-4435-9046-96E9213A90FD com.apple.mobileactivationd.bridge UsesRemoteXPC
```

[stdout · 5 B](raw/15-activation-UsesRemoteXPC.out) · [stderr · 0 B](raw/15-activation-UsesRemoteXPC.err) · [실행 정보](raw/15-activation-UsesRemoteXPC.json)

```text
true
```

## 15-activation-hactivationEnabled

20:27:12–20:27:12 · RC 66 · 해당 범위에서 속성 미제공. 값이 false인지는 판단할 수 없다.

```sh
/usr/libexec/remotectl get-property E0E57F47-36BA-4435-9046-96E9213A90FD com.apple.mobileactivationd.bridge hactivationEnabled
```

[stdout · 0 B](raw/15-activation-hactivationEnabled.out) · [stderr · 99 B](raw/15-activation-hactivationEnabled.err) · [실행 정보](raw/15-activation-hactivationEnabled.json)

```text
remotectl: No such property "hactivationEnabled" on localbridge/com.apple.mobileactivationd.bridge
```

## 15-activation-uuidString

20:27:12–20:27:12 · RC 66 · 해당 범위에서 속성 미제공. 값이 false인지는 판단할 수 없다.

```sh
/usr/libexec/remotectl get-property E0E57F47-36BA-4435-9046-96E9213A90FD com.apple.mobileactivationd.bridge uuidString
```

[stdout · 0 B](raw/15-activation-uuidString.out) · [stderr · 91 B](raw/15-activation-uuidString.err) · [실행 정보](raw/15-activation-uuidString.json)

```text
remotectl: No such property "uuidString" on localbridge/com.apple.mobileactivationd.bridge
```

## 15-device-ActivationLockEnabled

20:27:11–20:27:11 · RC 66 · 해당 범위에서 속성 미제공. 값이 false인지는 판단할 수 없다.

```sh
/usr/libexec/remotectl get-property E0E57F47-36BA-4435-9046-96E9213A90FD ActivationLockEnabled
```

[stdout · 0 B](raw/15-device-ActivationLockEnabled.out) · [stderr · 67 B](raw/15-device-ActivationLockEnabled.err) · [실행 정보](raw/15-device-ActivationLockEnabled.json)

```text
remotectl: No such property "ActivationLockEnabled" on localbridge
```

## 15-device-ActivationLockStatus

20:27:11–20:27:11 · RC 66 · 해당 범위에서 속성 미제공. 값이 false인지는 판단할 수 없다.

```sh
/usr/libexec/remotectl get-property E0E57F47-36BA-4435-9046-96E9213A90FD ActivationLockStatus
```

[stdout · 0 B](raw/15-device-ActivationLockStatus.out) · [stderr · 66 B](raw/15-device-ActivationLockStatus.err) · [실행 정보](raw/15-device-ActivationLockStatus.json)

```text
remotectl: No such property "ActivationLockStatus" on localbridge
```

## 15-device-ActivationState

20:27:11–20:27:11 · RC 66 · 해당 범위에서 속성 미제공. 값이 false인지는 판단할 수 없다.

```sh
/usr/libexec/remotectl get-property E0E57F47-36BA-4435-9046-96E9213A90FD ActivationState
```

[stdout · 0 B](raw/15-device-ActivationState.out) · [stderr · 61 B](raw/15-device-ActivationState.err) · [실행 정보](raw/15-device-ActivationState.json)

```text
remotectl: No such property "ActivationState" on localbridge
```

## 15-device-ActivationStateAcknowledged

20:27:11–20:27:11 · RC 66 · 해당 범위에서 속성 미제공. 값이 false인지는 판단할 수 없다.

```sh
/usr/libexec/remotectl get-property E0E57F47-36BA-4435-9046-96E9213A90FD ActivationStateAcknowledged
```

[stdout · 0 B](raw/15-device-ActivationStateAcknowledged.out) · [stderr · 73 B](raw/15-device-ActivationStateAcknowledged.err) · [실행 정보](raw/15-device-ActivationStateAcknowledged.json)

```text
remotectl: No such property "ActivationStateAcknowledged" on localbridge
```

## 15-device-AppleInternal

20:27:12–20:27:12 · RC 0 · 완료

```sh
/usr/libexec/remotectl get-property E0E57F47-36BA-4435-9046-96E9213A90FD AppleInternal
```

[stdout · 6 B](raw/15-device-AppleInternal.out) · [stderr · 0 B](raw/15-device-AppleInternal.err) · [실행 정보](raw/15-device-AppleInternal.json)

```text
false
```

## 15-device-BootSessionUUID

20:27:12–20:27:12 · RC 0 · 완료

```sh
/usr/libexec/remotectl get-property E0E57F47-36BA-4435-9046-96E9213A90FD BootSessionUUID
```

[stdout · 37 B](raw/15-device-BootSessionUUID.out) · [stderr · 0 B](raw/15-device-BootSessionUUID.err) · [실행 정보](raw/15-device-BootSessionUUID.json)

```text
241B85CA-D4F9-46A7-8309-09B4821A0309
```

## 15-device-BrickState

20:27:11–20:27:11 · RC 66 · 해당 범위에서 속성 미제공. 값이 false인지는 판단할 수 없다.

```sh
/usr/libexec/remotectl get-property E0E57F47-36BA-4435-9046-96E9213A90FD BrickState
```

[stdout · 0 B](raw/15-device-BrickState.out) · [stderr · 56 B](raw/15-device-BrickState.err) · [실행 정보](raw/15-device-BrickState.json)

```text
remotectl: No such property "BrickState" on localbridge
```

## 15-device-BridgeVersion

20:27:12–20:27:12 · RC 0 · 완료

```sh
/usr/libexec/remotectl get-property E0E57F47-36BA-4435-9046-96E9213A90FD BridgeVersion
```

[stdout · 17 B](raw/15-device-BridgeVersion.out) · [stderr · 0 B](raw/15-device-BridgeVersion.err) · [실행 정보](raw/15-device-BridgeVersion.json)

```text
24.16.6010.0.0,0
```

## 15-device-BuildVersion

20:27:11–20:27:11 · RC 0 · 완료

```sh
/usr/libexec/remotectl get-property E0E57F47-36BA-4435-9046-96E9213A90FD BuildVersion
```

[stdout · 8 B](raw/15-device-BuildVersion.out) · [stderr · 0 B](raw/15-device-BuildVersion.err) · [실행 정보](raw/15-device-BuildVersion.json)

```text
24P6010
```

## 15-device-DeviceSupportsLockdown

20:27:12–20:27:12 · RC 0 · 완료

```sh
/usr/libexec/remotectl get-property E0E57F47-36BA-4435-9046-96E9213A90FD DeviceSupportsLockdown
```

[stdout · 6 B](raw/15-device-DeviceSupportsLockdown.out) · [stderr · 0 B](raw/15-device-DeviceSupportsLockdown.err) · [실행 정보](raw/15-device-DeviceSupportsLockdown.json)

```text
false
```

## 15-device-OSVersion

20:27:11–20:27:12 · RC 0 · 완료

```sh
/usr/libexec/remotectl get-property E0E57F47-36BA-4435-9046-96E9213A90FD OSVersion
```

[stdout · 7 B](raw/15-device-OSVersion.out) · [stderr · 0 B](raw/15-device-OSVersion.err) · [실행 정보](raw/15-device-OSVersion.json)

```text
11.0.1
```

## 15-device-UCRT

20:27:11–20:27:11 · RC 66 · 해당 범위에서 속성 미제공. 값이 false인지는 판단할 수 없다.

```sh
/usr/libexec/remotectl get-property E0E57F47-36BA-4435-9046-96E9213A90FD UCRT
```

[stdout · 0 B](raw/15-device-UCRT.out) · [stderr · 50 B](raw/15-device-UCRT.err) · [실행 정보](raw/15-device-UCRT.json)

```text
remotectl: No such property "UCRT" on localbridge
```

## 15-device-UCRTType

20:27:11–20:27:11 · RC 66 · 해당 범위에서 속성 미제공. 값이 false인지는 판단할 수 없다.

```sh
/usr/libexec/remotectl get-property E0E57F47-36BA-4435-9046-96E9213A90FD UCRTType
```

[stdout · 0 B](raw/15-device-UCRTType.out) · [stderr · 54 B](raw/15-device-UCRTType.err) · [실행 정보](raw/15-device-UCRTType.json)

```text
remotectl: No such property "UCRTType" on localbridge
```

## 15-device-hactivationEnabled

20:27:11–20:27:11 · RC 66 · 해당 범위에서 속성 미제공. 값이 false인지는 판단할 수 없다.

```sh
/usr/libexec/remotectl get-property E0E57F47-36BA-4435-9046-96E9213A90FD hactivationEnabled
```

[stdout · 0 B](raw/15-device-hactivationEnabled.out) · [stderr · 64 B](raw/15-device-hactivationEnabled.err) · [실행 정보](raw/15-device-hactivationEnabled.json)

```text
remotectl: No such property "hactivationEnabled" on localbridge
```

## 15-device-uuidString

20:27:11–20:27:11 · RC 66 · 해당 범위에서 속성 미제공. 값이 false인지는 판단할 수 없다.

```sh
/usr/libexec/remotectl get-property E0E57F47-36BA-4435-9046-96E9213A90FD uuidString
```

[stdout · 0 B](raw/15-device-uuidString.out) · [stderr · 56 B](raw/15-device-uuidString.err) · [실행 정보](raw/15-device-uuidString.json)

```text
remotectl: No such property "uuidString" on localbridge
```

## 16-com.apple.internal.xpc.remote.echo

20:27:12–20:27:12 · RC 65 · echo 서비스 미발견.

```sh
/usr/libexec/remotectl get-property E0E57F47-36BA-4435-9046-96E9213A90FD com.apple.internal.xpc.remote.echo UsesRemoteXPC
```

[stdout · 0 B](raw/16-com.apple.internal.xpc.remote.echo.out) · [stderr · 71 B](raw/16-com.apple.internal.xpc.remote.echo.err) · [실행 정보](raw/16-com.apple.internal.xpc.remote.echo.json)

```text
remotectl: Unable to find service "com.apple.internal.xpc.remote.echo"
```

## 16-com.apple.osanalytics.logTransfer

20:27:12–20:27:12 · RC 0 · 완료

```sh
/usr/libexec/remotectl get-property E0E57F47-36BA-4435-9046-96E9213A90FD com.apple.osanalytics.logTransfer UsesRemoteXPC
```

[stdout · 5 B](raw/16-com.apple.osanalytics.logTransfer.out) · [stderr · 0 B](raw/16-com.apple.osanalytics.logTransfer.err) · [실행 정보](raw/16-com.apple.osanalytics.logTransfer.json)

```text
true
```

## 16-com.apple.recoverylogd.bridge

20:27:12–20:27:12 · RC 0 · 완료

```sh
/usr/libexec/remotectl get-property E0E57F47-36BA-4435-9046-96E9213A90FD com.apple.recoverylogd.bridge UsesRemoteXPC
```

[stdout · 5 B](raw/16-com.apple.recoverylogd.bridge.out) · [stderr · 0 B](raw/16-com.apple.recoverylogd.bridge.err) · [실행 정보](raw/16-com.apple.recoverylogd.bridge.json)

```text
true
```

## 16-com.apple.sysdiagnose.remote

20:27:12–20:27:12 · RC 0 · 완료

```sh
/usr/libexec/remotectl get-property E0E57F47-36BA-4435-9046-96E9213A90FD com.apple.sysdiagnose.remote UsesRemoteXPC
```

[stdout · 5 B](raw/16-com.apple.sysdiagnose.remote.out) · [stderr · 0 B](raw/16-com.apple.sysdiagnose.remote.err) · [실행 정보](raw/16-com.apple.sysdiagnose.remote.json)

```text
true
```

## 16-com.apple.sysdiagnose.remote.trusted

20:27:12–20:27:12 · RC 0 · 완료

```sh
/usr/libexec/remotectl get-property E0E57F47-36BA-4435-9046-96E9213A90FD com.apple.sysdiagnose.remote.trusted UsesRemoteXPC
```

[stdout · 5 B](raw/16-com.apple.sysdiagnose.remote.trusted.out) · [stderr · 0 B](raw/16-com.apple.sysdiagnose.remote.trusted.err) · [실행 정보](raw/16-com.apple.sysdiagnose.remote.trusted.json)

```text
true
```

## 17-trampoline-usage

20:27:12–20:27:12 · RC 64 · 인수 없이 사용법만 출력했다.

```sh
/usr/libexec/remotectl trampoline
```

[stdout · 0 B](raw/17-trampoline-usage.out) · [stderr · 936 B](raw/17-trampoline-usage.err) · [실행 정보](raw/17-trampoline-usage.json)

```text
usage: remotectl list
usage: remotectl show (type|name|uuid|trait)
usage: remotectl get-property (type|name|uuid|trait) [service] property
usage: remotectl dumpstate
usage: remotectl browse [-d (type|name|uuid)] [-t timeout]
usage: remotectl echo [-v service_version] [-d (type|name|uuid|trait)]
usage: remotectl echo-file (type|name|uuid|trait) path
usage: remotectl eos-echo
usage: remotectl netcat (type|name|uuid|trait) service
usage: remotectl relay [-b address] [-p port] [-s] (type|name|uuid|trait) service
usage: remotectl convert-bridge-version plist-in-path bin-out-path
usage: remotectl heartbeat (type|name|uuid|trait)
usage: remotectl trampoline [-2 fd] service_name command args ... [ -- [-2 fd] service_name command args ... ]
usage: remotectl reset (type|name|uuid|trait)
usage: remotectl alias (type|name|uuid|trait) alias
usage: remotectl synctime (type|name|uuid|trait)
usage: remotectl identity (show|create|delete)
```

## 18-system-lock

20:27:12–20:27:13 · RC 0 · 완료

```sh
system_profiler SPHardwareDataType | grep -iE '활성화|잠금|Activation Lock|System Firmware|시스템 펌웨어|OS Loader'
```

[stdout · 147 B](raw/18-system-lock.out) · [stderr · 0 B](raw/18-system-lock.err) · [실행 정보](raw/18-system-lock.json)

```text
      System Firmware Version: 2103.160.2.0.0 (iBridge: 24.16.6010.0.0,0)
      OS Loader Version: 583~2317
      Activation Lock Status: Disabled
```

## 19-named-files

20:27:13–20:27:14 · RC 1 · 일부 경로에 접근할 수 없음. 63개 오류는 stderr에 보존했다.

```sh
find /private/var/db /Library/Logs /Library/Preferences /Library/Apple/System/Library/Preferences /private/var/log /Library/Application\ Support /private/var/root/Library/Lockdown -iname '*data_ark*' -o -iname '*data-ark*' -o -iname '*mobileactivation*' -o -iname '*ucrt*' -o -iname '*activation_record*' -o -iname '*ibridge*' -o -iname '*bridgeos*'
```

[stdout · 101 B](raw/19-named-files.out) · [stderr · 3,899 B](raw/19-named-files.err) · [실행 정보](raw/19-named-files.json)

```text
/Library/Logs/DiagnosticReports/ProxiedDevice-Bridge/Retired/mobileactivationd-2026-12-23-215751.ips
```

## 20-bridge-diag-files

20:27:45–20:27:45 · RC 0 · 완료

```sh
ls -la /Library/Logs/DiagnosticReports/ProxiedDevice-Bridge /Library/Logs/DiagnosticReports/ProxiedDevice-Bridge/Retired
```

[stdout · 2,043 B](raw/20-bridge-diag-files.out) · [stderr · 0 B](raw/20-bridge-diag-files.err) · [실행 정보](raw/20-bridge-diag-files.json)

## 21-mobileactivationd-ips

20:27:45–20:27:45 · RC 1 · root 소유 파일 읽기 거부. 추가 sudo 미사용.

```sh
cat /Library/Logs/DiagnosticReports/ProxiedDevice-Bridge/Retired/mobileactivationd-2026-12-23-215751.ips
```

[stdout · 0 B](raw/21-mobileactivationd-ips.out) · [stderr · 125 B](raw/21-mobileactivationd-ips.err) · [실행 정보](raw/21-mobileactivationd-ips.json)

```text
cat: /Library/Logs/DiagnosticReports/ProxiedDevice-Bridge/Retired/mobileactivationd-2026-12-23-215751.ips: Permission denied
```

## 22-bridge-meta

20:27:45–20:27:45 · RC 0 · 완료

```sh
plutil -p /Library/Logs/DiagnosticReports/ProxiedDevice-Bridge/deviceMetadata.proxy
```

[stdout · 417 B](raw/22-bridge-meta.out) · [stderr · 0 B](raw/22-bridge-meta.err) · [실행 정보](raw/22-bridge-meta.json)

## 23-local-lock-flag

20:27:45–20:27:45 · RC 0 · 완료

```sh
/usr/sbin/nvram fm-activation-locked
```

[stdout · 24 B](raw/23-local-lock-flag.out) · [stderr · 0 B](raw/23-local-lock-flag.err) · [실행 정보](raw/23-local-lock-flag.json)

```text
fm-activation-locked	NO
```

## 24-existing-archives

20:27:45–20:27:45 · RC 0 · 완료

```sh
find "$HOME/Desktop" /private/var/tmp -maxdepth 1 -iname '*sysdiagnose*' -exec ls -ld {} +
```

[stdout · 144 B](raw/24-existing-archives.out) · [stderr · 0 B](raw/24-existing-archives.err) · [실행 정보](raw/24-existing-archives.json)

## 25-activation-details

20:27:45–20:31:42 · RC 0 · 완료. 시계 조정 경고가 있어 로그 순서와 PID도 대조했다.

```sh
/usr/bin/log show --last 80m --info --debug --style compact --predicate 'process == "mobileactivationd" OR subsystem BEGINSWITH[c] "com.apple.mobileactivation" OR eventMessage CONTAINS[c] "data_ark" OR eventMessage CONTAINS[c] "BrickState" OR eventMessage CONTAINS[c] "hactivationEnabled" OR eventMessage CONTAINS[c] "UCRT" OR eventMessage CONTAINS[c] "activation lock status"'
```

[stdout · 1,951,238 B](raw/25-activation-details.out) · [stderr · 76 B](raw/25-activation-details.err) · [실행 정보](raw/25-activation-details.json)

```text
Wall Clock adjustment detected - results might be strange while using --end
```

## 26-netcat-echo

20:28:05–20:28:05 · RC 65 · echo 서비스 미발견.

```sh
/usr/libexec/remotectl netcat E0E57F47-36BA-4435-9046-96E9213A90FD com.apple.internal.xpc.remote.echo
```

[stdout · 0 B](raw/26-netcat-echo.out) · [stderr · 106 B](raw/26-netcat-echo.err) · [실행 정보](raw/26-netcat-echo.json)

```text
remotectl: Unable to find service E0E57F47-36BA-4435-9046-96E9213A90FD/com.apple.internal.xpc.remote.echo
```

## 27-echo

20:28:05–20:28:05 · RC 1 · echo 서비스 미발견.

```sh
/usr/libexec/remotectl echo -d E0E57F47-36BA-4435-9046-96E9213A90FD
```

[stdout · 0 B](raw/27-echo.out) · [stderr · 54 B](raw/27-echo.err) · [실행 정보](raw/27-echo.json)

```text
Service com.apple.internal.xpc.remote.echo not found.
```

## 28-netcat-activation

20:28:05–20:28:06 · RC 69 · remoted가 클라이언트 권한 부족을 기록했다. 34번 출력 참조.

```sh
/usr/libexec/remotectl netcat E0E57F47-36BA-4435-9046-96E9213A90FD com.apple.mobileactivationd.bridge
```

[stdout · 0 B](raw/28-netcat-activation.out) · [stderr · 104 B](raw/28-netcat-activation.err) · [실행 정보](raw/28-netcat-activation.json)

```text
remotectl: Unable to connect to E0E57F47-36BA-4435-9046-96E9213A90FD/com.apple.mobileactivationd.bridge
```

## 28-netcat-diagnosis

20:28:06–20:28:07 · RC 69 · remoted가 클라이언트 권한 부족을 기록했다. 34번 출력 참조.

```sh
/usr/libexec/remotectl netcat E0E57F47-36BA-4435-9046-96E9213A90FD com.apple.sysdiagnose.remote
```

[stdout · 0 B](raw/28-netcat-diagnosis.out) · [stderr · 98 B](raw/28-netcat-diagnosis.err) · [실행 정보](raw/28-netcat-diagnosis.json)

```text
remotectl: Unable to connect to E0E57F47-36BA-4435-9046-96E9213A90FD/com.apple.sysdiagnose.remote
```

## 29-local-port-before

20:28:07–20:28:07 · RC 1 · 해당 조건에서 수신 대기 중인 소켓을 찾지 못했다.

```sh
/usr/sbin/lsof -nP -iTCP:23456 -sTCP:LISTEN
```

[stdout · 0 B](raw/29-local-port-before.out) · [stderr · 0 B](raw/29-local-port-before.err) · [실행 정보](raw/29-local-port-before.json)

## 30-relay

20:28:07–20:28:08 · RC 69 · remoted가 클라이언트 권한 부족을 기록했다. 34번 출력 참조.

```sh
/usr/libexec/remotectl relay -b 127.0.0.1 -p 23456 E0E57F47-36BA-4435-9046-96E9213A90FD com.apple.mobileactivationd.bridge
```

[stdout · 0 B](raw/30-relay.out) · [stderr · 104 B](raw/30-relay.err) · [실행 정보](raw/30-relay.json)

```text
remotectl: Unable to connect to E0E57F47-36BA-4435-9046-96E9213A90FD/com.apple.mobileactivationd.bridge
```

## 31-relay-listener

20:28:08–20:28:08 · RC 1 · 해당 조건에서 수신 대기 중인 소켓을 찾지 못했다.

```sh
/usr/sbin/lsof -nP -iTCP:23456 -sTCP:LISTEN -a -p 13239
```

[stdout · 0 B](raw/31-relay-listener.out) · [stderr · 0 B](raw/31-relay-listener.err) · [실행 정보](raw/31-relay-listener.json)

## 33-local-port-after

20:28:08–20:28:08 · RC 1 · 해당 조건에서 수신 대기 중인 소켓을 찾지 못했다.

```sh
/usr/sbin/lsof -nP -iTCP:23456 -sTCP:LISTEN
```

[stdout · 0 B](raw/33-local-port-after.out) · [stderr · 0 B](raw/33-local-port-after.err) · [실행 정보](raw/33-local-port-after.json)

## 34-remotectl-log

20:28:18–20:28:21 · RC 0 · 완료

```sh
/usr/bin/log show --start '2026-12-24 20:28:01' --end '2026-12-24 20:28:11' --info --debug --style compact --predicate 'process == "remotectl" OR process == "remoted" OR (eventMessage CONTAINS[c] "remotectl" AND process == "kernel")'
```

[stdout · 12,979 B](raw/34-remotectl-log.out) · [stderr · 0 B](raw/34-remotectl-log.err) · [실행 정보](raw/34-remotectl-log.json)

## 35-browse-bridge

20:28:21–20:28:21 · RC 0 · 완료

```sh
/usr/libexec/remotectl browse -d localbridge -t 10
```

[stdout · 136 B](raw/35-browse-bridge.out) · [stderr · 0 B](raw/35-browse-bridge.err) · [실행 정보](raw/35-browse-bridge.json)

```text
Browse for device: localbridge
CONNECT          localbridge (E0E57F47-36BA-4435-9046-96E9213A90FD)
Browse Complete: target device found
```

## 36-trampoline-help

20:28:56–20:28:56 · RC 64 · 이 버전의 trampoline에서 -h가 지원되지 않아 사용법이 출력됐다.

```sh
/usr/libexec/remotectl trampoline -h
```

[stdout · 0 B](raw/36-trampoline-help.out) · [stderr · 968 B](raw/36-trampoline-help.err) · [실행 정보](raw/36-trampoline-help.json)

```text
trampoline: illegal option -- h
usage: remotectl list
usage: remotectl show (type|name|uuid|trait)
usage: remotectl get-property (type|name|uuid|trait) [service] property
usage: remotectl dumpstate
usage: remotectl browse [-d (type|name|uuid)] [-t timeout]
usage: remotectl echo [-v service_version] [-d (type|name|uuid|trait)]
usage: remotectl echo-file (type|name|uuid|trait) path
usage: remotectl eos-echo
usage: remotectl netcat (type|name|uuid|trait) service
usage: remotectl relay [-b address] [-p port] [-s] (type|name|uuid|trait) service
usage: remotectl convert-bridge-version plist-in-path bin-out-path
usage: remotectl heartbeat (type|name|uuid|trait)
usage: remotectl trampoline [-2 fd] service_name command args ... [ -- [-2 fd] service_name command args ... ]
usage: remotectl reset (type|name|uuid|trait)
usage: remotectl alias (type|name|uuid|trait) alias
usage: remotectl synctime (type|name|uuid|trait)
usage: remotectl identity (show|create|delete)
```

## 37-remotectl-man

20:28:56–20:28:57 · RC 1 · remotectl 매뉴얼 페이지 없음.

```sh
man remotectl | col -bx
```

[stdout · 1 B](raw/37-remotectl-man.out) · [stderr · 30 B](raw/37-remotectl-man.err) · [실행 정보](raw/37-remotectl-man.json)

```text

```

```text
No manual entry for remotectl
```

## 38-bridge-names

20:28:57–20:28:57 · RC 0 · 완료

```sh
grep -nEi 'activation|file|diagnos|logTransfer|recoverylogd|logRelay|echo|storage_mounter|corecaptured' raw/05-dumpstate.out
```

[stdout · 990 B](raw/38-bridge-names.out) · [stderr · 0 B](raw/38-bridge-names.err) · [실행 정보](raw/38-bridge-names.json)

## 39-echo-check

20:28:57–20:28:57 · RC 1 · 지정한 검색어와 일치하는 행이 없다.

```sh
grep -ni 'echo' raw/05-dumpstate.out raw/07-show.out
```

[stdout · 0 B](raw/39-echo-check.out) · [stderr · 0 B](raw/39-echo-check.err) · [실행 정보](raw/39-echo-check.json)

## 40-diagnosis-file

20:29:09–20:29:09 · RC 0 · 완료

```sh
ls -lT /Users/deniallee/Desktop/sysdiagnose_2026.12.24_20-26-24+0900_macOS_MacBookPro15-1_24G517.tar.gz
```

[stdout · 160 B](raw/40-diagnosis-file.out) · [stderr · 0 B](raw/40-diagnosis-file.err) · [실행 정보](raw/40-diagnosis-file.json)

## 41-diagnosis-inventory

20:29:09–20:29:12 · RC 0 · 완료

```sh
/usr/bin/tar -tzf /Users/deniallee/Desktop/sysdiagnose_2026.12.24_20-26-24+0900_macOS_MacBookPro15-1_24G517.tar.gz
```

[stdout · 284,791 B](raw/41-diagnosis-inventory.out) · [stderr · 0 B](raw/41-diagnosis-inventory.err) · [실행 정보](raw/41-diagnosis-inventory.json)

## 42-diagnosis-names

20:29:12–20:29:12 · RC 0 · 완료

```sh
grep -iE 'bridgeos|ibridge|mobileactivation|data[-_]?ark|ucrt|activation[_-]?record|activationlock|proxieddevice.bridge|remotectl|(^|/)bridge([./_-]|$)' raw/41-diagnosis-inventory.out
```

[stdout · 855 B](raw/42-diagnosis-names.out) · [stderr · 0 B](raw/42-diagnosis-names.err) · [실행 정보](raw/42-diagnosis-names.json)

## 43-diagnosis-subarchives

20:29:12–20:29:12 · RC 0 · 완료

```sh
grep -iE '([.]tar[.](gz|bz2|xz)|[.]tgz|[.]tar|[.]yaa|[.]zip|[.]logarchive/?)$' raw/41-diagnosis-inventory.out
```

[stdout · 1,819 B](raw/43-diagnosis-subarchives.out) · [stderr · 0 B](raw/43-diagnosis-subarchives.err) · [실행 정보](raw/43-diagnosis-subarchives.json)

## 44-collect-host

20:29:28–20:29:31 · RC 0 · 완료

```sh
/usr/local/bin/python3 extract.py host
```

[stdout · 385 B](raw/44-collect-host.out) · [stderr · 0 B](raw/44-collect-host.err) · [실행 정보](raw/44-collect-host.json)

## 45-bridge-inventory

20:29:31–20:29:31 · RC 0 · 완료

```sh
/usr/bin/tar -tzf .analysis/bridge.tar.gz
```

[stdout · 25,345 B](raw/45-bridge-inventory.out) · [stderr · 0 B](raw/45-bridge-inventory.err) · [실행 정보](raw/45-bridge-inventory.json)

## 46-bridge-names

20:29:31–20:29:31 · RC 0 · 완료

```sh
grep -iE 'activation|data[-_]?ark|ucrt|dcrt|findmy|mobilegestalt|remotectl|lockdown|fmd|\.tar\.gz$' raw/45-bridge-inventory.out
```

[stdout · 1,293 B](raw/46-bridge-names.out) · [stderr · 0 B](raw/46-bridge-names.err) · [실행 정보](raw/46-bridge-names.json)

## 47-collect-bridge

20:29:38–20:29:39 · RC 0 · 완료

```sh
/usr/local/bin/python3 extract.py bridge
```

[stdout · 7,032 B](raw/47-collect-bridge.out) · [stderr · 0 B](raw/47-collect-bridge.err) · [실행 정보](raw/47-collect-bridge.json)

## 48-bridge-log-show

20:29:39–20:30:48 · RC 0 · 완료. 시계 조정 경고가 있어 로그 순서와 PID도 대조했다.

```sh
/usr/bin/log show --archive .analysis/system_logs.logarchive --info --debug --timezone UTC --style compact --predicate 'process == "mobileactivationd" OR subsystem BEGINSWITH[c] "com.apple.mobileactivation" OR eventMessage CONTAINS[c] "data_ark" OR eventMessage CONTAINS[c] "BrickState" OR eventMessage CONTAINS[c] "hactivationEnabled" OR eventMessage CONTAINS[c] "UCRT" OR eventMessage CONTAINS[c] "activation state" OR eventMessage CONTAINS[c] "activationlock"'
```

[stdout · 1,697,986 B](raw/48-bridge-log-show.out) · [stderr · 76 B](raw/48-bridge-log-show.err) · [실행 정보](raw/48-bridge-log-show.json)

```text
Wall Clock adjustment detected - results might be strange while using --end
```

## 49-key-scan

20:30:49–20:30:56 · RC 0 · 개별 파일의 키워드 횟수와 요청 plist의 선별 필드. 통합 로그는 48·58번에 별도로 기록했다.

```sh
/usr/local/bin/python3 scan.py
```

[stdout · 19,830 B](raw/49-key-scan.out) · [stderr · 0 B](raw/49-key-scan.err) · [실행 정보](raw/49-key-scan.json)

## 50-listener-check

20:31:24–20:31:24 · RC 1 · 해당 조건에서 수신 대기 중인 소켓을 찾지 못했다.

```sh
/usr/sbin/lsof -nP -iTCP:23456 -sTCP:LISTEN
```

[stdout · 0 B](raw/50-listener-check.out) · [stderr · 0 B](raw/50-listener-check.err) · [실행 정보](raw/50-listener-check.json)

## 51-localhost-nc

20:31:24–20:31:24 · RC 1 · 루프백 연결 거부. relay가 수신 대기 전에 종료됐다.

```sh
/usr/bin/nc -v -w 2 127.0.0.1 23456
```

[stdout · 0 B](raw/51-localhost-nc.out) · [stderr · 70 B](raw/51-localhost-nc.err) · [실행 정보](raw/51-localhost-nc.json)

```text
nc: connectx to 127.0.0.1 port 23456 (tcp) failed: Connection refused
```

## 52-archive-checks

20:31:24–20:31:28 · RC 0 · 완료

```sh
/usr/local/bin/python3 confirm.py
```

[stdout · 1,775 B](raw/52-archive-checks.out) · [stderr · 0 B](raw/52-archive-checks.err) · [실행 정보](raw/52-archive-checks.json)

## 53-bridge-fields

20:31:28–20:31:28 · RC 0 · 완료

```sh
grep -anEi 'MA: main: (build_version|should_hactivate|product_type|hardware_model|device_class):|MA: dealwith_activation: (Successfully validated .*UCRT|Activation State:|Hactivation is enabled)' raw/sysdiagnose/bridgeOS/mobileactivationd.log.{4,3,2,1,0}
```

[stdout · 37,592 B](raw/53-bridge-fields.out) · [stderr · 0 B](raw/53-bridge-fields.err) · [실행 정보](raw/53-bridge-fields.json)

## 54-host-fields

20:31:28–20:31:28 · RC 0 · 완료

```sh
grep -nEi 'mobileactivationd:daemon.*(Activation State:|Build Version:|bridgeOS available:)|Could not get UCRT with activationLock|Client lacks privilege to interact|Unable to find service with name' raw/10-activation-log.out raw/34-remotectl-log.out
```

[stdout · 3,950 B](raw/54-host-fields.out) · [stderr · 0 B](raw/54-host-fields.err) · [실행 정보](raw/54-host-fields.json)

## 55-bridge-keys

20:31:28–20:31:28 · RC 1 · 지정한 검색어와 일치하는 행이 없다.

```sh
grep -aniE 'data[ _-]?ark|brick[ _-]?state|hactivationEnabled|uuidString|ucrtType' raw/sysdiagnose/bridgeOS/mobileactivationd.log.* raw/48-bridge-log-show.out
```

[stdout · 0 B](raw/55-bridge-keys.out) · [stderr · 0 B](raw/55-bridge-keys.err) · [실행 정보](raw/55-bridge-keys.json)

## 56-bridge-current

20:31:28–20:31:28 · RC 0 · 완료

```sh
/usr/libexec/remotectl show localbridge
```

[stdout · 3,463 B](raw/56-bridge-current.out) · [stderr · 0 B](raw/56-bridge-current.err) · [실행 정보](raw/56-bridge-current.json)

## 57-host-log-extract

20:31:52–20:31:56 · RC 0 · 완료

```sh
/usr/local/bin/python3 hostarchive.py
```

[stdout · 56 B](raw/57-host-log-extract.out) · [stderr · 0 B](raw/57-host-log-extract.err) · [실행 정보](raw/57-host-log-extract.json)

```text
Extracted 1133 files, 491278051 bytes in .analysis/host
```

## 58-host-archive-status

20:31:56–20:32:08 · RC 0 · 완료. 시계 조정 경고가 있어 로그 순서와 PID도 대조했다.

```sh
/usr/bin/log show --archive .analysis/host/system_logs.logarchive --info --debug --style compact --timezone Asia/Seoul --predicate '(process == "mobileactivationd" OR process == "findmydeviced") AND (eventMessage CONTAINS[c] "activation state" OR eventMessage CONTAINS[c] "data_ark" OR eventMessage CONTAINS[c] "BrickState" OR eventMessage CONTAINS[c] "hactivation" OR eventMessage CONTAINS[c] "uuidString" OR eventMessage CONTAINS[c] "UCRT" OR eventMessage CONTAINS[c] "activationlock" OR eventMessage CONTAINS[c] "Build Version:" OR eventMessage CONTAINS[c] "bridgeOS available")'
```

[stdout · 44,119 B](raw/58-host-archive-status.out) · [stderr · 76 B](raw/58-host-archive-status.err) · [실행 정보](raw/58-host-archive-status.json)

```text
Wall Clock adjustment detected - results might be strange while using --end
```

## 59-comparison-checks

20:32:34–20:32:34 · RC 0 · 완료

```sh
/usr/local/bin/python3 baseline.py
```

[stdout · 1,061 B](raw/59-comparison-checks.out) · [stderr · 0 B](raw/59-comparison-checks.err) · [실행 정보](raw/59-comparison-checks.json)

