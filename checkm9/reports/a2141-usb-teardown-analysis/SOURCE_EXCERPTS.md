# USB 전송 오류·연결 정리 근거

D/R/N은 이번 USB 상세·remoted·네트워크 JSON의 0부터 시작하는 인덱스, S는 앞선 apple_services.json의 인덱스다. 모든 시각은 KST(+09:00)다. 주소·고유 식별자는 가렸으며 원본 시스템 로그는 변경하지 않았다.

## 커널 USB 완료 및 링크 상태

- **D0005** · 2026-12-19 00:14:42.106447+0900 · kernel

    en16: attached

- **D0007** · 2026-12-19 00:14:42.120393+0900 · kernel

    008390.917465 AppleUSBNCMData::updateLinkStatus: linkStatus 1

- **D0026** · 2026-12-19 00:14:42.430712+0900 · kernel

    HS03@14300000: AppleUSBHostPort::terminateDevice: destroying 0x05ac/8600/0201 (Apple T2 Controller): hardware connection lost

- **D0027** · 2026-12-19 00:14:42.432825+0900 · kernel

    AppleUSBIORequest: AppleUSBIORequest::complete: device 1 (Apple T2 Controller@14300000) endpoint 0x81: status 0xe00002ed (transaction error): 0 bytes transferred

    metadata: {"threadID": 179880, "activityIdentifier": 0, "parentActivityIdentifier": 0, "traceID": 2039800262037508}

- **D0028** · 2026-12-19 00:14:42.433154+0900 · kernel

    AppleUSBIORequest: AppleUSBIORequest::complete: device 1 (Apple T2 Controller@14300000) endpoint 0x83: status 0xe00002ed (transaction error): 0 bytes transferred

    metadata: {"threadID": 179880, "activityIdentifier": 0, "parentActivityIdentifier": 0, "traceID": 2039800262037508}

- **D0029** · 2026-12-19 00:14:42.433166+0900 · kernel

    AppleUSBXHCIPipe: IOUSBHostPipe::abortGated: device 1 (Apple T2 Controller@14300000) endpoint 0x83: aborting 3 requests

    metadata: {"threadID": 179880, "activityIdentifier": 0, "parentActivityIdentifier": 0, "traceID": 2023994782388228}

- **D0034** · 2026-12-19 00:14:42.434933+0900 · kernel

    008391.232005 AppleUSBNCMData::updateLinkStatus: linkStatus 0

- **D0035** · 2026-12-19 00:14:42.435041+0900 · kernel

    en16 detaching

- **D0040** · 2026-12-19 00:14:42.435550+0900 · kernel

    ifnet_ioctl_async:3874 en16 Failed for ioctl 2149607730 as interface is not attached

- **D0041** · 2026-12-19 00:14:42.435837+0900 · kernel

    en16 detached

## 네트워크 인터페이스 경로

- **N0000** · 2026-12-19 00:14:42.106468+0900 · configd

    Process interface attach: en16

- **N0001** · 2026-12-19 00:14:42.110781+0900 · configd

    New interface named
      path = IOService:/AppleACPIPlatformExpert/PCI0@0/AppleACPIPCI/XHC1@14/XHC1@14000000/HS03@14300000/Apple T2 Controller@14300000/NCM Data@2/AppleUSBNCMData/IOEthernetInterface
      unit = 16

- **N0004** · 2026-12-19 00:14:42.120890+0900 · configd

    Process interface link status active: en16

- **N0005** · 2026-12-19 00:14:42.435687+0900 · configd

    Process interface link status inactive: en16

- **N0006** · 2026-12-19 00:14:42.438080+0900 · configd

    Process interface detaching: en16

- **N0007** · 2026-12-19 00:14:42.439488+0900 · configd

    Process interface detach: en16

## remoted 상태 전환

- **R0003** · 2026-12-19 00:14:42.122242+0900 · remoted

    [0x7fce4ba075b0][<private>][14300000] Got lifecycle event 'link active' in state 'waiting for link'

- **R0004** · 2026-12-19 00:14:42.122243+0900 · remoted

    [0x7fce4ba075b0][<private>][14300000] Changing device state from 'waiting for link' to 'useable'

- **R0006** · 2026-12-19 00:14:42.122465+0900 · remoted

    bridge-01> Attached

- **R0022** · 2026-12-19 00:14:42.126582+0900 · remoted

    bridge-01> No listener for "<private>"

- **R0032** · 2026-12-19 00:14:42.126619+0900 · remoted

    bridge-01> No listener for "<private>"

- **R0041** · 2026-12-19 00:14:42.128071+0900 · remoted

    nw_flow_connected [C3 IPv6#[redacted]%en16.59602 in_progress socket-flow (satisfied (Path is satisfied), interface: en16, scoped)] Transport protocol connected (socket)

- **R0044** · 2026-12-19 00:14:42.128392+0900 · remoted

    [C3 IPv6#[redacted]%en16.59602 ready socket-flow (satisfied (Path is satisfied), viable, interface: en16, scoped)] event: flow:finish_connect @0.000s

- **R0057** · 2026-12-19 00:14:42.225142+0900 · remoted

    bridge-01> Handshake complete.

- **R0162** · 2026-12-19 00:14:42.435102+0900 · remoted

    [0x7fce4ba075b0][<private>][14300000] kIONetworkLinkStateInactive

- **R0163** · 2026-12-19 00:14:42.435106+0900 · remoted

    [0x7fce4ba075b0][<private>][14300000] Got lifecycle event 'link inactive' in state 'useable'

- **R0164** · 2026-12-19 00:14:42.435118+0900 · remoted

    [0x7fce4ba075b0][<private>][14300000] kIOMessageServiceIsTerminated

- **R0165** · 2026-12-19 00:14:42.435119+0900 · remoted

    [0x7fce4ba075b0][<private>][14300000] Got lifecycle event 'link terminated' in state 'useable'

- **R0166** · 2026-12-19 00:14:42.435120+0900 · remoted

    [0x7fce4ba075b0][<private>][14300000] Changing device state from 'useable' to 'detached'

- **R0167** · 2026-12-19 00:14:42.435150+0900 · remoted

    Got detach event!

- **R0168** · 2026-12-19 00:14:42.435165+0900 · remoted

    [0x7fce4a50ab90] Connection Canceled (state: connected)

- **R0172** · 2026-12-19 00:14:42.435291+0900 · remoted

    [0x7fce4a70a7b0] invalidated because the current process cancelled the connection by calling xpc_connection_cancel()

- **R0175** · 2026-12-19 00:14:42.435520+0900 · remoted

    [0x7fce4a106440] invalidated because the current process cancelled the connection by calling xpc_connection_cancel()

- **R0178** · 2026-12-19 00:14:42.435868+0900 · remoted

    [C3 [uuid] IPv6#[redacted]%en16.59602 tcp, local: [ipv6]%en16.52101, definite, attribution: developer, prohibit joining] cancelled
    	[C3 [uuid] [ipv6]%18.52101<->IPv6#[redacted]%en16.59602]
    	Connected Path: satisfied (Path is satisfied), viable, interface: en16, scoped
    	Privacy Stance: Not Eligible
    	Duration: 0.307s, TCP @0.000s took 0.000s
    	bytes in/out: 2173/2049, packets in/out: 7/4, rtt: 0.002s, retransmitted bytes: 0, out-of-order bytes: 0
    	ecn packets sent/acked/marked/lost: 4/4/0/0

- **R0185** · 2026-12-19 00:14:42.436184+0900 · remoted

    [C4 [uuid] IPv6#[redacted]%en16.59602 tcp, local: [ipv6]%en16.52101, definite, attribution: developer, prohibit joining] cancelled
    	[C4 [uuid] [ipv6]%18.52101<->IPv6#[redacted]%en16.59602]
    	Connected Path: satisfied (Path is satisfied), viable, interface: en16, scoped
    	Privacy Stance: Not Eligible
    	Duration: 0.307s, TCP @0.000s took 0.000s
    	bytes in/out: 2173/2049, packets in/out: 7/4, rtt: 0.002s, retransmitted bytes: 0, out-of-order bytes: 0
    	ecn packets sent/acked/marked/lost: 4/4/0/0

- **R0190** · 2026-12-19 00:14:42.436321+0900 · remoted

    [0x7fce4a50ab90] Cancel complete, delivering XPC_ERROR_CONNECTION_INVALID

## MobileDeviceUpdater XPC 객체

- **S0003** · 2026-12-19 00:14:42.123100+0900 · MobileDeviceUpdater

    [updater-xpc-1] activating connection: mach=false listener=false peer=false name=(anonymous)

- **S0177** · 2026-12-19 00:14:42.435612+0900 · MobileDeviceUpdater

    [updater-xpc-1] Re-initialization successful; calling out to event handler with XPC_ERROR_CONNECTION_INTERRUPTED

- **S0178** · 2026-12-19 00:14:42.435887+0900 · MobileDeviceUpdater

    bridge-01> Error on device connection: <private>

- **S0179** · 2026-12-19 00:14:42.435897+0900 · MobileDeviceUpdater

    [updater-xpc-1] invalidated because the current process cancelled the connection by calling xpc_connection_cancel()

- **S0180** · 2026-12-19 00:14:42.436118+0900 · MobileDeviceUpdater

    bridge-01> Error on device connection: <private>

- **S0181** · 2026-12-19 00:14:42.436669+0900 · MobileDeviceUpdater

    BootedOS mode device disconnected

## Apple SDK 코드·방향 정의

- [IOReturn.h:100](/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/System/Library/Frameworks/IOKit.framework/Versions/A/Headers/IOReturn.h:100)

    #define kIOReturnNoDevice        iokit_common_err(0x2c0) // no such device

- [IOReturn.h:124](/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/System/Library/Frameworks/IOKit.framework/Versions/A/Headers/IOReturn.h:124)

    #define kIOReturnTimeout         iokit_common_err(0x2d6) // I/O Timeout

- [IOReturn.h:139](/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/System/Library/Frameworks/IOKit.framework/Versions/A/Headers/IOReturn.h:139)

    #define kIOReturnNoPower         iokit_common_err(0x2e3) // no power to device

- [IOReturn.h:147](/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/System/Library/Frameworks/IOKit.framework/Versions/A/Headers/IOReturn.h:147)

    #define kIOReturnAborted         iokit_common_err(0x2eb) // operation aborted

- [IOReturn.h:149](/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/System/Library/Frameworks/IOKit.framework/Versions/A/Headers/IOReturn.h:149)

    #define kIOReturnNotResponding   iokit_common_err(0x2ed) // device not responding

- [USBSpec.h:500](/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/System/Library/Frameworks/IOKit.framework/Versions/A/Headers/usb/USBSpec.h:500)

        kUSBbEndpointAddressMask   = 0x0f,

- [USBSpec.h:501](/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/System/Library/Frameworks/IOKit.framework/Versions/A/Headers/usb/USBSpec.h:501)

        kUSBbEndpointDirectionBit  = kIOUSBEndpointDescriptorDirectionPhase,

- [USBSpec.h:502](/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/System/Library/Frameworks/IOKit.framework/Versions/A/Headers/usb/USBSpec.h:502)

        kUSBbEndpointDirectionMask = kIOUSBEndpointDescriptorDirection,

- [USBSpec.h:503](/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/System/Library/Frameworks/IOKit.framework/Versions/A/Headers/usb/USBSpec.h:503)

        kUSBEndpointDirectionOut   = kIOUSBEndpointDescriptorDirectionOut,

- [USBSpec.h:504](/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/System/Library/Frameworks/IOKit.framework/Versions/A/Headers/usb/USBSpec.h:504)

        kUSBEndpointDirectionIn    = kIOUSBEndpointDescriptorDirectionIn,

- [AppleUSBDefinitions.h:319](/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/System/Library/Frameworks/IOKit.framework/Versions/A/Headers/usb/AppleUSBDefinitions.h:319)

        kIOUSBEndpointDescriptorDirection               = IOUSBBit(7),

- [AppleUSBDefinitions.h:320](/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/System/Library/Frameworks/IOKit.framework/Versions/A/Headers/usb/AppleUSBDefinitions.h:320)

        kIOUSBEndpointDescriptorDirectionPhase          = IOUSBBitRangePhase(7, 7),

- [AppleUSBDefinitions.h:322](/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/System/Library/Frameworks/IOKit.framework/Versions/A/Headers/usb/AppleUSBDefinitions.h:322)

        kIOUSBEndpointDescriptorDirectionIn             = IOUSBBit(7),

## 수집 결과

| 조회 | 상태 | 건수 |
|---|---|---:|
| usb_completion_detail | ok | 42 |
| remote_service_detail | ok | 195 |
| network_detail | ok | 8 |

조회 범위는 2026-12-19 00:14:41–00:14:44이다. remoted/ReportCrash 조회에서 remoted 195건, ReportCrash 0건이며 remoted의 PID는 146으로 기록된다. 보존 로그 부재만으로 모든 충돌·재시작 가능성을 배제하지 않는다.
