# 00:14:42 USB 접근 충돌 — 선별 근거

K/S/P는 이번 kernel_window.json, apple_services.json, power_context.json의 0부터 시작하는 이벤트 인덱스다. 시각은 KST(+09:00). 고유 식별자는 가렸고 원본 로그를 수정하지 않았다.

## 커널

- **K0104** · 2026-12-19 00:14:41.863663+0900 · kernel

    HS03@14300000: AppleUSBHostPort::enumerateDeviceComplete_block_invoke: enumerated 0x05ac/8600/0201 (Apple T2 Controller / 1) at 480 Mbps

- **K0113** · 2026-12-19 00:14:41.878046+0900 · kernel

    Apple T2 Controller@14300000: IOUSBHostDevice::setConfigurationGated: AppleUSBHostCompositeDevice selected configuration 1

- **K0164** · 2026-12-19 00:14:42.141773+0900 · kernel

    Google Chrome@(null): AppleUSBHostUserClient::openGated: failed to open Apple T2 Controller@14300000: provider is already opened for exclusive access by pid 1839, ChatGPT

- **K0165** · 2026-12-19 00:14:42.143488+0900 · kernel

    ChatGPT@(null): AppleUSBHostUserClient::openGated: failed to open Apple T2 Controller@14300000: provider is already opened for exclusive access by pid 15648, Google Chrome

- **K0166** · 2026-12-19 00:14:42.146889+0900 · kernel

    usbmuxd@(null): AppleUSBHostUserClient::openGated: failed to open Apple T2 Controller@14300000: provider is already opened for exclusive access by pid 15648, Google Chrome

- **K0186** · 2026-12-19 00:14:42.430712+0900 · kernel

    HS03@14300000: AppleUSBHostPort::terminateDevice: destroying 0x05ac/8600/0201 (Apple T2 Controller): hardware connection lost

- **K0187** · 2026-12-19 00:14:42.432825+0900 · kernel

    AppleUSBIORequest: AppleUSBIORequest::complete: device 1 (Apple T2 Controller@14300000) endpoint 0x81: status 0xe00002ed (transaction error): 0 bytes transferred

- **K0188** · 2026-12-19 00:14:42.433154+0900 · kernel

    AppleUSBIORequest: AppleUSBIORequest::complete: device 1 (Apple T2 Controller@14300000) endpoint 0x83: status 0xe00002ed (transaction error): 0 bytes transferred

- **K0189** · 2026-12-19 00:14:42.433166+0900 · kernel

    AppleUSBXHCIPipe: IOUSBHostPipe::abortGated: device 1 (Apple T2 Controller@14300000) endpoint 0x83: aborting 3 requests

- **K0190** · 2026-12-19 00:14:42.434753+0900 · kernel

    IOTimeSyncgPTPManager Interface "en16" terminated

- **K0280** · 2026-12-19 00:14:45.281152+0900 · kernel

    HS04@14400000: AppleUSBHostPort::enumerateDeviceComplete_block_invoke: enumerated 0x05ac/8600/0201 (Apple T2 Controller / 1) at 480 Mbps

- **K0289** · 2026-12-19 00:14:45.285344+0900 · kernel

    Apple T2 Controller@14400000: IOUSBHostDevice::setConfigurationGated: AppleUSBHostCompositeDevice selected configuration 1

- **K0315** · 2026-12-19 00:14:45.482768+0900 · kernel

    HS04@14400000: AppleUSBHostPort::terminateDevice: destroying 0x05ac/8600/0201 (Apple T2 Controller): hardware connection lost

## Apple 서비스

- **S0001** · 2026-12-19 00:14:41.901973+0900 · MobileDeviceUpdater

    Received XPC event - Mux device was attached: Apple T2 Controller [0x100001865]

- **S0002** · 2026-12-19 00:14:42.101508+0900 · MobileDeviceUpdater

    Received XPC event - NCM device was attached: Apple T2 Controller [0x100001869]

- **S0004** · 2026-12-19 00:14:42.147152+0900 · usbmuxd

    USBDeviceOpen @0x14300000 failed: kIOReturnExclusiveAccess: exclusive access and device already open

- **S0005** · 2026-12-19 00:14:42.151840+0900 · usbmuxd

    device connected: [device-id]@0x14300000

- **S0008** · 2026-12-19 00:14:42.166738+0900 · usbmuxd

    Log from [device-id]@0x14300000: handleConnectResult new session to port 62078 failed: 61

- **S0011** · 2026-12-19 00:14:42.166972+0900 · usbmuxd

    USBMuxConnectByPort failed to connect to the device <private> on port 62078: Connection refused

- **S0013** · 2026-12-19 00:14:42.168769+0900 · usbmuxd

    Could not connect to lockdown port (62078) on device 1 - <private>: 0xe8000084 (kAMDDeviceDisconnectedError)

- **S0014** · 2026-12-19 00:14:42.169296+0900 · usbmuxd

    Failed to connect to lockdownd (device 1): 0xe8000084 (kAMDDeviceDisconnectedError).

- **S0021** · 2026-12-19 00:14:42.176993+0900 · usbmuxd

    Log from [device-id]@0x14300000: handleConnectResult new session to port 62078 failed: 61

- **S0022** · 2026-12-19 00:14:42.177116+0900 · usbmuxd

    Log from [device-id]@0x14300000: handleConnectResult new session to port 62078 failed: 61

- **S0025** · 2026-12-19 00:14:42.177294+0900 · MobileDeviceUpdater

    sock  -1: connecting to [usbmux_1]:62078 failed: Connection refused (61)

- **S0028** · 2026-12-19 00:14:42.177362+0900 · AMPDeviceDiscoveryAgent

    sock  -1: connecting to [usbmux_1]:62078 failed: Connection refused (61)

- **S0120** · 2026-12-19 00:14:42.290574+0900 · MDRemoteServiceSupport

    [RestoreService] Failed to get remote device service 'com.apple.RestoreRemoteServices.restoreserviced' for device with uuid '[uuid]'

- **S0162** · 2026-12-19 00:14:42.315598+0900 · MobileDeviceUpdater

    Unexpected backing device for booted OS proxy

- **S0163** · 2026-12-19 00:14:42.315737+0900 · MobileDeviceUpdater

    Known, supported, and restorable device. Continuing...

- **S0164** · 2026-12-19 00:14:42.432895+0900 · usbmuxd

    MuxReceivedUSBData device disconnected: [device-id]@0x14300000

- **S0169** · 2026-12-19 00:14:42.433324+0900 · MobileDeviceUpdater

    Entered:_AMMuxedDeviceDisconnected, mux-device:1

- **S0170** · 2026-12-19 00:14:42.433387+0900 · AMPDeviceDiscoveryAgent

    Entered:_AMMuxedDeviceDisconnected, mux-device:1

- **S0174** · 2026-12-19 00:14:42.433676+0900 · MobileDeviceUpdater

    Can't handle disconnect with invalid ecid

- **S0175** · 2026-12-19 00:14:42.433712+0900 · AMPDeviceDiscoveryAgent

    Mux ID not found in mapping dictionary

- **S0176** · 2026-12-19 00:14:42.433756+0900 · AMPDeviceDiscoveryAgent

    Can't handle disconnect with invalid ecid

- **S0178** · 2026-12-19 00:14:42.435887+0900 · MobileDeviceUpdater

    bridge-01> Error on device connection: <private>

- **S0179** · 2026-12-19 00:14:42.435897+0900 · MobileDeviceUpdater

    [0x7fda69f0d710] invalidated because the current process cancelled the connection by calling xpc_connection_cancel()

- **S0180** · 2026-12-19 00:14:42.436118+0900 · MobileDeviceUpdater

    bridge-01> Error on device connection: <private>

- **S0181** · 2026-12-19 00:14:42.436669+0900 · MobileDeviceUpdater

    BootedOS mode device disconnected

- **S0182** · 2026-12-19 00:14:45.293277+0900 · MobileDeviceUpdater

    Received XPC event - Mux device was attached: Apple T2 Controller [0x100001887]

- **S0183** · 2026-12-19 00:14:45.539163+0900 · usbmuxd

    Ignored device, IOCreatePlugInInterfaceForService failed: kIOReturnNoResources: resource shortage

- **S0184** · 2026-12-19 00:14:45.539569+0900 · usbmuxd

    Ignored interface, IOCreatePlugInInterfaceForService failed: kIOReturnNoResources: resource shortage

## 호스트 전원

- **P0000** · 2026-12-19 00:12:24.995225+0900 · powerd

    Battery capacity change posted(0x90048). Capacity:72 Source:AC

- **P0001** · 2026-12-19 00:12:24.995237+0900 · powerd

    Power Source change. Source:AC

- **P0003** · 2026-12-19 00:12:37.906365+0900 · powerd

    Battery capacity change posted(0x80046). Capacity:70 Source:Batt

- **P0004** · 2026-12-19 00:12:37.906366+0900 · powerd

    Power Source change. Source:Batt

- **P0006** · 2026-12-19 00:13:37.104114+0900 · powerd

    Battery capacity change posted(0x80048). Capacity:72 Source:Batt

- **P0007** · 2026-12-19 00:14:37.031838+0900 · powerd

    Battery capacity change posted(0x80044). Capacity:68 Source:Batt

## 보존 기록 검색 한계

15초 구간의 커널 전체 기록에서 아래 문자열을 검색했다. 검색 결과가 없다는 사실은 호출 자체가 없었다는 증거가 아니다. 현재 로그 수준에서 기록되지 않았거나 다른 경로로 실행됐을 수 있다.

| 문자열 | 발견 수 |
|---|---:|
| `reset API call` | 0 |
| `resetDevice` | 0 |
| `ControlRequest` | 0 |
| `closeGated` | 0 |
| `overcurrent` | 0 |
| `undervoltage` | 0 |
| `VBUS` | 0 |
| `HPM` | 0 |
| `USBDeviceReEnumerate` | 0 |

기존의 더 넓은 Chrome·ChatGPT USB 필터 조회에서도 앱 자체 메시지가 없었다. 앱별 성공 open/close 및 USB 요청의 완전한 추적 기록이 없어 취득·해제 시각이나 단절 요청자를 확정하지 않는다.
