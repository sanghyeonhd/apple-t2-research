# USB 독점 접근 분석 — 선별 근거

N: 이번 kernel_access.json의 이벤트 인덱스. M: usbmuxd.json의 이벤트 인덱스. A: iBridgeUpdater.log 원본 행 번호. 기존 보고서 K 인덱스와의 대응은 analysis.json 및 CONFLICTS_9.csv에 기록했다. 시각은 KST(+09:00). 계정·장치 고유 식별자는 가렸다.

## 커널 관찰

- **N0000** · 2026-12-19 00:14:41.863663+0900

    HS03@14300000: AppleUSBHostPort::enumerateDeviceComplete_block_invoke: enumerated 0x05ac/8600/0201 (Apple T2 Controller / 1) at 480 Mbps

- **N0009** · 2026-12-19 00:14:41.878046+0900

    Apple T2 Controller@14300000: IOUSBHostDevice::setConfigurationGated: AppleUSBHostCompositeDevice selected configuration 1

- **N0032** · 2026-12-19 00:14:42.141773+0900

    Google Chrome@(null): AppleUSBHostUserClient::openGated: failed to open Apple T2 Controller@14300000: provider is already opened for exclusive access by pid 1839, ChatGPT

- **N0033** · 2026-12-19 00:14:42.143488+0900

    ChatGPT@(null): AppleUSBHostUserClient::openGated: failed to open Apple T2 Controller@14300000: provider is already opened for exclusive access by pid 15648, Google Chrome

- **N0034** · 2026-12-19 00:14:42.146889+0900

    usbmuxd@(null): AppleUSBHostUserClient::openGated: failed to open Apple T2 Controller@14300000: provider is already opened for exclusive access by pid 15648, Google Chrome

- **N0035** · 2026-12-19 00:14:42.430712+0900

    HS03@14300000: AppleUSBHostPort::terminateDevice: destroying 0x05ac/8600/0201 (Apple T2 Controller): hardware connection lost

- **N0041** · 2026-12-19 00:14:45.281152+0900

    HS04@14400000: AppleUSBHostPort::enumerateDeviceComplete_block_invoke: enumerated 0x05ac/8600/0201 (Apple T2 Controller / 1) at 480 Mbps

- **N0071** · 2026-12-19 00:14:45.482768+0900

    HS04@14400000: AppleUSBHostPort::terminateDevice: destroying 0x05ac/8600/0201 (Apple T2 Controller): hardware connection lost

- **N0111** · 2026-12-19 00:15:51.264590+0900

    HS03@14300000: AppleUSBHostPort::enumerateDeviceComplete_block_invoke: enumerated 0x05ac/1227/0000 (Apple Mobile Device (DFU Mode) / 10) at 480 Mbps

- **N0129** · 2026-12-19 00:18:39.964069+0900

    HS03@14300000: AppleUSBHostPort::terminateDevice: destroying 0x05ac/1227/0000 (Apple Mobile Device (DFU Mode)): hardware connection lost

- **N0132** · 2026-12-19 00:19:48.090123+0900

    HS03@14300000: AppleUSBHostPort::enumerateDeviceComplete_block_invoke: enumerated 0x05ac/1227/0000 (Apple Mobile Device (DFU Mode) / 11) at 480 Mbps

- **N0150** · 2026-12-19 00:22:00.315033+0900

    HS03@14300000: AppleUSBHostPort::terminateDevice: destroying 0x05ac/1227/0000 (Apple Mobile Device (DFU Mode)): hardware connection lost

- **N0153** · 2026-12-19 00:22:00.384036+0900

    HS03@14300000: AppleUSBHostPort::enumerateDeviceComplete_block_invoke: enumerated 0x05ac/1227/0000 (Apple Mobile Device (DFU Mode) / 12) at 480 Mbps

- **N0171** · 2026-12-19 00:22:00.647033+0900

    ChatGPT@(null): AppleUSBHostUserClient::openGated: failed to open Apple Mobile Device (DFU Mode)@14300000: provider is already opened for exclusive access by pid 15648, Google Chrome

- **N0172** · 2026-12-19 00:22:57.462987+0900

    HS03@14300000: AppleUSBHostPort::terminateDevice: destroying 0x05ac/1227/0000 (Apple Mobile Device (DFU Mode)): reset API call

- **N0175** · 2026-12-19 00:23:00.723229+0900

    HS03@14300000: AppleUSBHostPort::enumerateDeviceComplete_block_invoke: enumerated 0x05ac/1281/0000 (Apple Mobile Device (Recovery Mode) / 13) at 480 Mbps

- **N0199** · 2026-12-19 00:23:00.980437+0900

    ChatGPT@(null): AppleUSBHostUserClient::openGated: failed to open Apple Mobile Device (Recovery Mode)@14300000: provider is already opened for exclusive access by pid 15648, Google Chrome

- **N0200** · 2026-12-19 00:23:00.980800+0900

    ChatGPT@(null): AppleUSBHostUserClient::openGated: failed to open Apple Mobile Device (Recovery Mode)@14300000: provider is already opened for exclusive access by pid 15648, Google Chrome

- **N0203** · 2026-12-19 00:23:01.033155+0900

    AMPDevicesAgent@(null): AppleUSBHostUserClient::ControlRequest: intercepting manually crafted SET_INTERFACE request

- **N0207** · 2026-12-19 00:23:08.097854+0900

    HS03@14300000: AppleUSBHostPort::terminateDevice: destroying 0x05ac/1281/0000 (Apple Mobile Device (Recovery Mode)): hardware connection lost

- **N0208** · 2026-12-19 00:23:09.653962+0900

    HS03@14300000: AppleUSBHostPort::enumerateDeviceComplete_block_invoke: enumerated 0x05ac/12ac/0201 (Apple T2 Controller / 14) at 480 Mbps

- **N0217** · 2026-12-19 00:23:09.661101+0900

    ChatGPT@(null): AppleUSBHostUserClient::openGated: failed to open Apple T2 Controller@14300000: provider is already opened for exclusive access by pid 15648, Google Chrome

- **N0218** · 2026-12-19 00:23:09.661539+0900

    Google Chrome@(null): AppleUSBHostUserClient::openGated: failed to open Apple T2 Controller@14300000: provider is already opened for exclusive access by pid 1839, ChatGPT

- **N0219** · 2026-12-19 00:23:09.661674+0900

    usbmuxd@(null): AppleUSBHostUserClient::openGated: failed to open Apple T2 Controller@14300000: provider is already opened for exclusive access by pid 1839, ChatGPT

- **N0220** · 2026-12-19 00:23:09.886296+0900

    Apple T2 Controller@14300000: IOUSBHostDevice::setConfigurationGated: pid 172, usbmuxd selected configuration 1

- **N0250** · 2026-12-19 00:24:47.853662+0900

    HS03@14300000: AppleUSBHostPort::terminateDevice: destroying 0x05ac/12ac/0201 (Apple T2 Controller): hardware connection lost

- **N0254** · 2026-12-19 00:24:53.691198+0900

    HS03@14300000: AppleUSBHostPort::enumerateDeviceComplete_block_invoke: enumerated 0x05ac/8600/0201 (Apple T2 Controller / 15) at 480 Mbps

- **N0286** · 2026-12-19 00:24:53.949897+0900

    Google Chrome@(null): AppleUSBHostUserClient::openGated: failed to open Apple T2 Controller@14300000: provider is already opened for exclusive access by pid 1839, ChatGPT

- **N0287** · 2026-12-19 00:24:54.013443+0900

    Apple T2 Controller@14300000: IOUSBHostDevice::setConfigurationGated: pid 172, usbmuxd selected configuration 0

- **N0289** · 2026-12-19 00:24:54.018468+0900

    Google Chrome@(null): AppleUSBHostUserClient::openGated: failed to open Apple T2 Controller@14300000: provider is already opened for exclusive access by pid 172, usbmuxd

- **N0290** · 2026-12-19 00:24:54.018515+0900

    ChatGPT@(null): AppleUSBHostUserClient::openGated: failed to open Apple T2 Controller@14300000: provider is already opened for exclusive access by pid 172, usbmuxd

- **N0291** · 2026-12-19 00:24:54.018570+0900

    Apple T2 Controller@14300000: IOUSBHostDevice::setConfigurationGated: pid 172, usbmuxd selected configuration 1

## usbmuxd 서비스 관찰

- **M000** · 2026-12-19 00:14:42.147152+0900

    USBDeviceOpen @0x14300000 failed: kIOReturnExclusiveAccess: exclusive access and device already open

- **M001** · 2026-12-19 00:14:42.151840+0900

    device connected: [device-id]@0x14300000

- **M007** · 2026-12-19 00:14:42.166972+0900

    USBMuxConnectByPort failed to connect to the device <private> on port 62078: Connection refused

- **M009** · 2026-12-19 00:14:42.168769+0900

    Could not connect to lockdown port (62078) on device 1 - <private>: 0xe8000084 (kAMDDeviceDisconnectedError)

- **M010** · 2026-12-19 00:14:42.169296+0900

    Failed to connect to lockdownd (device 1): 0xe8000084 (kAMDDeviceDisconnectedError).

- **M014** · 2026-12-19 00:14:42.432895+0900

    MuxReceivedUSBData device disconnected: [device-id]@0x14300000

- **M016** · 2026-12-19 00:14:45.539163+0900

    Ignored device, IOCreatePlugInInterfaceForService failed: kIOReturnNoResources: resource shortage

- **M017** · 2026-12-19 00:14:45.539569+0900

    Ignored interface, IOCreatePlugInInterfaceForService failed: kIOReturnNoResources: resource shortage

- **M018** · 2026-12-19 00:23:09.661713+0900

    USBDeviceOpen @0x14300000 failed: kIOReturnExclusiveAccess: exclusive access and device already open (retrying... retries left: 10)

- **M019** · 2026-12-19 00:23:10.170999+0900

    device connected: [device-id]@0x14300000

- **M021** · 2026-12-19 00:23:10.177929+0900

    Device @0x14300000 is not a device this instance is tracking (is actually <private>). Move along, move along.

- **M022** · 2026-12-19 00:23:10.177987+0900

    Failed to connect to lockdownd (device 2): 0xe8000028 (kAMDWrongDroidError).

- **M024** · 2026-12-19 00:24:47.749870+0900

    MuxReceivedUSBData device disconnected: [device-id]@0x14300000

- **M026** · 2026-12-19 00:24:54.030002+0900

    Ignored interface, IOCreatePlugInInterfaceForService failed: kIOReturnNoResources: resource shortage

- **M027** · 2026-12-19 00:24:54.040290+0900

    device connected: [device-id]@0x14300000

- **M032** · 2026-12-19 00:24:54.045746+0900

    USBMuxConnectByPort failed to connect to the device <private> on port 62078: Connection refused

- **M033** · 2026-12-19 00:24:54.046223+0900

    Could not connect to lockdown port (62078) on device 3 - <private>: 0xe8000084 (kAMDDeviceDisconnectedError)

- **M034** · 2026-12-19 00:24:54.046228+0900

    Failed to connect to lockdownd (device 3): 0xe8000084 (kAMDDeviceDisconnectedError).

## 업데이터 단계 및 결과

- **A2003**

    [00:22:57.4527] Finished DFU Restore Phase: Successful

- **A2008**

    [00:22:57.4533] Device disconnected during transition

- **A2113**

    [00:23:01.0225] _AMRUSBDeviceSendDeviceRequestTO_block_invoke: AMRUSBDevice error (-536870195): {

- **A2116**

    [00:23:01.0225] error setting interface's alternate setting: 2001 (expected, not fatal).

- **A2117**

    [00:23:01.0248] iBoot build-version = iBoot-13822.120.5

- **A2186**

    [00:23:07.7186] Finished Recovery Restore Phase: Successful

- **A2191**

    [00:23:08.0905] Device disconnected during transition

- **A2192**

    [00:23:10.1791] RestoreOS mode device connected

- **A2194**

    [00:23:10.1791] Transitioning device returned, continuing restore.

- **A2937**

    [00:24:45.5611] device returned success

- **A2959**

    [00:24:45.5698] Restore completed, status: 0

- **A2960**

    [00:24:45.5698] Elapsed time (in seconds): 112

## 수집 결과

| 조회 | 기간 | 상태 | 메시지 |
|---|---|---|---:|
| kernel_access | 2026-12-19 00:14:30–00:25:30 | ok | 314 |
| usbmuxd | 2026-12-19 00:14:30–00:25:30 | ok | 40 |
| app_usb | 2026-12-19 00:14:30–00:25:30 | ok | 0 |

Chrome·ChatGPT 앱 자체의 USB 관련 보존 메시지는 0건이다. 이는 USB 접근이 없었다는 뜻이 아니다. 커널에서 해당 프로세스의 접근 충돌을 직접 기록했다. 이번 수집에서 성공한 open/close 호출의 완전한 이력은 확보되지 않았다.
