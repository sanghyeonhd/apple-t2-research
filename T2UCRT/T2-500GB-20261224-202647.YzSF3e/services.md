# remotectl 서비스 전체 목록

[dumpstate 원문](raw/05-dumpstate.out) · [show localbridge 원문](raw/07-show.out) · [grep 행 번호](raw/06-sections.out)

원문에서 T2가 제공하는 목록의 제목은 `Found localbridge` 아래의 `Services:`다. 바로 뒤의 `Local Services:`는 Mac 쪽 목록이다. 맨 위 `Local device`도 따로 수록했다. 표의 행은 dumpstate 기준이고 빈칸은 해당 속성 표시가 없다는 뜻이다.

## macOS · Local device / Services · 14개 (시작 45행)

| 행 | 서비스 | 버전 | UsesRemoteXPC | UsesBridgeXPC | EncryptSocketData |
| ---: | --- | ---: | --- | --- | --- |
| 46 | `com.apple.CSCSupportd` |  |  |  |  |
| 47 | `com.apple.testmanagerd.remote.automation` |  |  |  |  |
| 48 | `com.apple.security.cryptexd.remote` |  |  |  |  |
| 49 | `com.apple.mobile.storage_mounter_proxy.bridge` |  |  |  |  |
| 50 | `com.apple.osanalytics.logTransfer` |  |  |  |  |
| 51 | `com.apple.osanalytics.logRelay` |  |  |  |  |
| 52 | `com.apple.remote.installcoordination_proxy` |  |  |  |  |
| 53 | `com.apple.dt.remoteFetchSymbols` |  |  |  |  |
| 54 | `com.apple.corecaptured.remoteservice` |  |  |  |  |
| 55 | `com.apple.sysdiagnose.remote.trusted` |  |  |  |  |
| 56 | `com.apple.mobile.notification_proxy.remote` |  |  |  |  |
| 57 | `com.apple.sysdiagnose.remote` |  |  |  |  |
| 58 | `com.apple.mobile.storage_mounter_proxy.bridge.macOS` |  |  |  |  |
| 59 | `ssh` |  |  |  |  |

## T2 · Found localbridge / Services · 30개 (시작 122행)

| 행 | 서비스 | 버전 | UsesRemoteXPC | UsesBridgeXPC | EncryptSocketData |
| ---: | --- | ---: | --- | --- | --- |
| 123 | `com.apple.eos.LASecureIO` |  |  |  | false |
| 127 | `com.apple.CSCRemoteSupportd` | 4 | true |  | false |
| 134 | `com.apple.recoverylogd.bridge` | 1 | true |  | false |
| 141 | `com.apple.sysdiagnose.remote` |  | true |  | false |
| 146 | `com.apple.bridgeOSUpdated` |  | true |  | false |
| 151 | `com.apple.powerchime.remote` |  | true |  | false |
| 156 | `com.apple.nfcd.relay.uart` |  |  | false | false |
| 161 | `com.apple.CoreKDL.remoteXPC` |  |  |  | false |
| 165 | `com.apple.videoprocessingd.encode.remote` |  | true |  | false |
| 170 | `com.apple.instruments.dtservicehub` |  |  |  | false |
| 178 | `com.apple.RestoreRemoteServices.restoreserviced` | 2 | true |  | false |
| 185 | `com.apple.eos.BiometricKit` |  | false |  | false |
| 190 | `com.apple.aveservice` |  | true |  | false |
| 195 | `com.apple.corespeech.xpc.remote.control` |  | true |  | false |
| 200 | `com.apple.xpc.remote.mobile_obliteration` |  | true |  | false |
| 205 | `com.apple.corecaptured.remoteservice` |  | true |  | false |
| 210 | `com.apple.private.avvc.xpc.remote` |  | true |  | false |
| 215 | `com.apple.osanalytics.logTransfer` |  | true |  | false |
| 220 | `com.apple.TrustedAccessoryController` |  | true |  | false |
| 225 | `com.apple.xpc.remote.multiboot` |  | true |  | false |
| 230 | `com.apple.nfcd.relay.control` |  |  | false | false |
| 235 | `com.apple.mobile.storage_mounter_proxy.bridge` | 1 | true |  | false |
| 242 | `com.apple.sysdiagnose.remote.trusted` |  | true |  | false |
| 247 | `com.apple.icloud.findmydeviced.bridge` | 1 | true |  | false |
| 254 | `com.apple.mobileactivationd.bridge` | 1 | true |  | false |
| 261 | `com.apple.lskdd` |  | 1 |  | false |
| 266 | `com.apple.corespeech.xpc.remote.record` |  | true |  | false |
| 271 | `com.apple.internal.xpc.remote.kext_audit` |  | true |  | false |
| 276 | `com.apple.multiverse.remote.bridgetime` |  |  |  | false |
| 280 | `com.apple.mobile.storage_mounter_proxy.bridge.macOS` | 1 | true |  | false |

## macOS · Found localbridge / Local Services · 14개 (시작 287행)

| 행 | 서비스 | 버전 | UsesRemoteXPC | UsesBridgeXPC | EncryptSocketData |
| ---: | --- | ---: | --- | --- | --- |
| 288 | `com.apple.dt.remoteFetchSymbols` |  |  |  |  |
| 289 | `com.apple.osanalytics.logTransfer` |  |  |  |  |
| 290 | `com.apple.sysdiagnose.remote` |  |  |  |  |
| 291 | `com.apple.mobile.notification_proxy.remote` |  |  |  |  |
| 292 | `com.apple.security.cryptexd.remote` |  |  |  |  |
| 293 | `com.apple.remote.installcoordination_proxy` |  |  |  |  |
| 294 | `com.apple.mobile.storage_mounter_proxy.bridge` |  |  |  |  |
| 295 | `com.apple.sysdiagnose.remote.trusted` |  |  |  |  |
| 296 | `com.apple.testmanagerd.remote.automation` |  |  |  |  |
| 297 | `com.apple.corecaptured.remoteservice` |  |  |  |  |
| 298 | `com.apple.mobile.storage_mounter_proxy.bridge.macOS` |  |  |  |  |
| 299 | `com.apple.testmanagerd.control` |  |  |  |  |
| 300 | `com.apple.osanalytics.logRelay` |  |  |  |  |
| 301 | `com.apple.CSCSupportd` |  |  |  |  |

## 이름 대조

두 local 목록에는 각각 14개가 있다. `ssh`는 맨 위에만, `com.apple.testmanagerd.control`은 맨 아래에만 있다. `grep -i Services`가 함께 잡은 178행은 `RestoreRemoteServices.restoreserviced`라는 서비스 이름이다.

T2의 activation 항목은 `com.apple.mobileactivationd.bridge`다. 진단·로그 관련 이름은 `com.apple.sysdiagnose.remote`, `com.apple.sysdiagnose.remote.trusted`, `com.apple.osanalytics.logTransfer`, `com.apple.recoverylogd.bridge`, `com.apple.corecaptured.remoteservice` 등이 있다. `storage_mounter_proxy` 두 항목이 보인다. 이름에 `file`이나 `echo`가 들어간 서비스는 세 목록 모두 0개다. 다른 이름의 동일 기능을 입증하는 정보도 없다. `com.apple.dt.profile`은 서비스명이 아닌 `Features` 값이다.
