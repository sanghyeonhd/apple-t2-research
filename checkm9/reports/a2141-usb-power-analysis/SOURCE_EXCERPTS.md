# USB 요청·전원 상관관계 근거

A: Apple 업데이터 원본 행 번호. K/P/M: 이번 kernel_usb.json, powerd.json, pmset.json의 0부터 시작하는 이벤트 인덱스. 시각은 KST(+09:00). 환경값 조회의 원문 명령 표현은 설명으로 치환했으며 USB 요청 패킷의 매개변수는 포함하지 않았다.

## Apple 업데이터

- **A2003**

    [00:22:57.4527] Finished DFU Restore Phase: Successful

- **A2004**

    [00:22:57.4530] Changing state from 'Restoring' to 'Transitioning'

- **A2007**

    [00:22:57.4533] DFU mode device disconnected

- **A2008**

    [00:22:57.4533] Device disconnected during transition

- **A2009**

    [00:23:00.9714] Recovery mode device connected

- **A2013**

    [00:23:00.9714] Changing state from 'Transitioning' to 'Restoring'

- **A2018**

    [00:23:01.0064] _AMRUSBDeviceSendDeviceRequestTO_block_invoke: AMRUSBDevice error (-536854449): {

- **A2021**

    [00:23:01.0065] environment value query for 'anid' failed: 2008

- **A2022**

    [00:23:01.0065] No anid set, will not set anid in IM4R

- **A2108**

    [00:23:01.0223] _AMRUSBDeviceSendDeviceRequestTO_block_invoke: AMRUSBDevice error (-536854449): {

- **A2111**

    [00:23:01.0223] environment value query for 'ota-uuid' failed: 2008

- **A2112**

    [00:23:01.0223] Failed to copy env variable, error:21

- **A2113**

    [00:23:01.0225] _AMRUSBDeviceSendDeviceRequestTO_block_invoke: AMRUSBDevice error (-536870195): {

- **A2116**

    [00:23:01.0225] error setting interface's alternate setting: 2001 (expected, not fatal).

- **A2117**

    [00:23:01.0248] iBoot build-version = iBoot-13822.120.5

- **A2118**

    [00:23:01.0254] iBoot build-style = RELEASE

- **A2121**

    [00:23:01.0264] found device map entry for 0x00008012 0x0000003a 0x00000001. boardConfig=j152fap platform=t8012

- **A2128**

    [00:23:01.0321] _AMRUSBDeviceSendDeviceRequestTO_block_invoke: AMRUSBDevice error (-536854449): {

- **A2131**

    [00:23:01.0323] environment value query for 'radio-error' failed: 2008

- **A2132**

    [00:23:01.0323] radio-error not set

- **A2146**

    [00:23:01.0430] _AMRUSBDeviceSendDeviceRequestTO_block_invoke: AMRUSBDevice error (-536854449): {

- **A2149**

    [00:23:01.0431] environment value query for 'boot-stage' failed: 2008

- **A2152**

    [00:23:01.0494] Failed to get URL for key: RestoreLogo

- **A2153**

    [00:23:01.0494] Failed to locate boot graphic

- **A2166**

    [00:23:01.0689] <Recovery Mode Device 0x7ff59ce9d670>: operation 5 progress -1

- **A2171**

    [00:23:04.4879] _AMRUSBDeviceSendDeviceRequestTO_block_invoke: AMRUSBDevice error (-536854449): {

- **A2174**

    [00:23:04.4879] environment value query for 'ramdisk-delay' failed: 2008

- **A2175**

    [00:23:06.1476] <Recovery Mode Device 0x7ff59ce9d670>: operation 6 progress -1

- **A2178**

    [00:23:07.1588] <Recovery Mode Device 0x7ff59ce9d670>: operation 6 progress -1

- **A2185**

    [00:23:07.7186] <Recovery Mode Device 0x7ff59ce9d670>: Recovery mode succeeded

- **A2186**

    [00:23:07.7186] Finished Recovery Restore Phase: Successful

- **A2187**

    [00:23:07.7188] Changing state from 'Restoring' to 'Transitioning'

- **A2190**

    [00:23:08.0905] Recovery mode device disconnected

- **A2191**

    [00:23:08.0905] Device disconnected during transition

- **A2192**

    [00:23:10.1791] RestoreOS mode device connected

- **A2194**

    [00:23:10.1791] Transitioning device returned, continuing restore.

- **A2300**

    [00:23:12.2220] device did not return saved USB log

- **A2301**

    [00:23:12.2221] device did not return saved panic log

- **A2937**

    [00:24:45.5611] device returned success

- **A2955**

    [00:24:45.5680] Finished RestoreOS Restore Phase: Successful

- **A2958**

    [00:24:45.5682] Restore was successful

- **A2959**

    [00:24:45.5698] Restore completed, status: 0

- **A2960**

    [00:24:45.5698] Elapsed time (in seconds): 112

## 커널 USB

- **K0000** · 2026-12-19 00:18:39.964069+0900

    HS03@14300000: AppleUSBHostPort::terminateDevice: destroying 0x05ac/1227/0000 (Apple Mobile Device (DFU Mode)): hardware connection lost

- **K0001** · 2026-12-19 00:19:48.089605+0900

    AppleUSBIORequest: AppleUSBIORequest::complete: device 11 (Apple Mobile Device (DFU Mode)@14300000) endpoint 0x00: status 0xe0005000 (pipe stalled): 0 bytes transferred

- **K0003** · 2026-12-19 00:19:48.090123+0900

    HS03@14300000: AppleUSBHostPort::enumerateDeviceComplete_block_invoke: enumerated 0x05ac/1227/0000 (Apple Mobile Device (DFU Mode) / 11) at 480 Mbps

- **K0021** · 2026-12-19 00:22:00.315033+0900

    HS03@14300000: AppleUSBHostPort::terminateDevice: destroying 0x05ac/1227/0000 (Apple Mobile Device (DFU Mode)): hardware connection lost

- **K0022** · 2026-12-19 00:22:00.383079+0900

    AppleUSBIORequest: AppleUSBIORequest::complete: device 12 (Apple Mobile Device (DFU Mode)@14300000) endpoint 0x00: status 0xe0005000 (pipe stalled): 0 bytes transferred

- **K0024** · 2026-12-19 00:22:00.384036+0900

    HS03@14300000: AppleUSBHostPort::enumerateDeviceComplete_block_invoke: enumerated 0x05ac/1227/0000 (Apple Mobile Device (DFU Mode) / 12) at 480 Mbps

- **K0042** · 2026-12-19 00:22:00.647033+0900

    ChatGPT@(null): AppleUSBHostUserClient::openGated: failed to open Apple Mobile Device (DFU Mode)@14300000: provider is already opened for exclusive access by pid 15648, Google Chrome

- **K0043** · 2026-12-19 00:22:57.462987+0900

    HS03@14300000: AppleUSBHostPort::terminateDevice: destroying 0x05ac/1227/0000 (Apple Mobile Device (DFU Mode)): reset API call

- **K0044** · 2026-12-19 00:23:00.722806+0900

    AppleUSBIORequest: AppleUSBIORequest::complete: device 13 (Apple Mobile Device (Recovery Mode)@14300000) endpoint 0x00: status 0xe0005000 (pipe stalled): 0 bytes transferred

- **K0046** · 2026-12-19 00:23:00.723229+0900

    HS03@14300000: AppleUSBHostPort::enumerateDeviceComplete_block_invoke: enumerated 0x05ac/1281/0000 (Apple Mobile Device (Recovery Mode) / 13) at 480 Mbps

- **K0070** · 2026-12-19 00:23:00.980437+0900

    ChatGPT@(null): AppleUSBHostUserClient::openGated: failed to open Apple Mobile Device (Recovery Mode)@14300000: provider is already opened for exclusive access by pid 15648, Google Chrome

- **K0071** · 2026-12-19 00:23:00.980800+0900

    ChatGPT@(null): AppleUSBHostUserClient::openGated: failed to open Apple Mobile Device (Recovery Mode)@14300000: provider is already opened for exclusive access by pid 15648, Google Chrome

- **K0072** · 2026-12-19 00:23:01.017093+0900

    AppleUSBIORequest: AppleUSBIORequest::complete: device 13 (Apple Mobile Device (Recovery Mode)@14300000) endpoint 0x00: status 0xe0005000 (pipe stalled): 12 bytes transferred

- **K0073** · 2026-12-19 00:23:01.032707+0900

    AppleUSBIORequest: AppleUSBIORequest::complete: device 13 (Apple Mobile Device (Recovery Mode)@14300000) endpoint 0x00: status 0xe0005000 (pipe stalled): 16 bytes transferred

- **K0074** · 2026-12-19 00:23:01.033155+0900

    AMPDevicesAgent@(null): AppleUSBHostUserClient::ControlRequest: intercepting manually crafted SET_INTERFACE request

- **K0075** · 2026-12-19 00:23:01.042722+0900

    AppleUSBIORequest: AppleUSBIORequest::complete: device 13 (Apple Mobile Device (Recovery Mode)@14300000) endpoint 0x00: status 0xe0005000 (pipe stalled): 19 bytes transferred

- **K0076** · 2026-12-19 00:23:01.053751+0900

    AppleUSBIORequest: AppleUSBIORequest::complete: device 13 (Apple Mobile Device (Recovery Mode)@14300000) endpoint 0x00: status 0xe0005000 (pipe stalled): 18 bytes transferred

- **K0077** · 2026-12-19 00:23:04.498608+0900

    AppleUSBIORequest: AppleUSBIORequest::complete: device 13 (Apple Mobile Device (Recovery Mode)@14300000) endpoint 0x00: status 0xe0005000 (pipe stalled): 21 bytes transferred

- **K0078** · 2026-12-19 00:23:08.097854+0900

    HS03@14300000: AppleUSBHostPort::terminateDevice: destroying 0x05ac/1281/0000 (Apple Mobile Device (Recovery Mode)): hardware connection lost

- **K0079** · 2026-12-19 00:23:09.653962+0900

    HS03@14300000: AppleUSBHostPort::enumerateDeviceComplete_block_invoke: enumerated 0x05ac/12ac/0201 (Apple T2 Controller / 14) at 480 Mbps

- **K0088** · 2026-12-19 00:23:09.661101+0900

    ChatGPT@(null): AppleUSBHostUserClient::openGated: failed to open Apple T2 Controller@14300000: provider is already opened for exclusive access by pid 15648, Google Chrome

- **K0089** · 2026-12-19 00:23:09.661539+0900

    Google Chrome@(null): AppleUSBHostUserClient::openGated: failed to open Apple T2 Controller@14300000: provider is already opened for exclusive access by pid 1839, ChatGPT

- **K0090** · 2026-12-19 00:23:09.661674+0900

    usbmuxd@(null): AppleUSBHostUserClient::openGated: failed to open Apple T2 Controller@14300000: provider is already opened for exclusive access by pid 1839, ChatGPT

- **K0115** · 2026-12-19 00:24:47.749777+0900

    AppleUSBIORequest: AppleUSBIORequest::complete: device 14 (Apple T2 Controller@14300000) endpoint 0x81: status 0xe00002ed (transaction error): 0 bytes transferred

- **K0117** · 2026-12-19 00:24:47.752057+0900

    AppleUSBIORequest: AppleUSBIORequest::complete: device 14 (Apple T2 Controller@14300000) endpoint 0x83: status 0xe00002ed (transaction error): 0 bytes transferred

- **K0120** · 2026-12-19 00:24:47.753354+0900

    AppleUSBIORequest: AppleUSBIORequest::complete: device 14 (Apple T2 Controller@14300000) endpoint 0x00: status 0xe00002ed (transaction error): 0 bytes transferred

- **K0121** · 2026-12-19 00:24:47.853662+0900

    HS03@14300000: AppleUSBHostPort::terminateDevice: destroying 0x05ac/12ac/0201 (Apple T2 Controller): hardware connection lost

- **K0122** · 2026-12-19 00:24:47.855834+0900

    AppleUSBIORequest: AppleUSBIORequest::complete: device 14 (Apple T2 Controller@14300000) endpoint 0x83: status 0xe00002ed (transaction error): 0 bytes transferred

- **K0125** · 2026-12-19 00:24:53.691198+0900

    HS03@14300000: AppleUSBHostPort::enumerateDeviceComplete_block_invoke: enumerated 0x05ac/8600/0201 (Apple T2 Controller / 15) at 480 Mbps

- **K0157** · 2026-12-19 00:24:53.949897+0900

    Google Chrome@(null): AppleUSBHostUserClient::openGated: failed to open Apple T2 Controller@14300000: provider is already opened for exclusive access by pid 1839, ChatGPT

- **K0160** · 2026-12-19 00:24:54.018468+0900

    Google Chrome@(null): AppleUSBHostUserClient::openGated: failed to open Apple T2 Controller@14300000: provider is already opened for exclusive access by pid 172, usbmuxd

- **K0161** · 2026-12-19 00:24:54.018515+0900

    ChatGPT@(null): AppleUSBHostUserClient::openGated: failed to open Apple T2 Controller@14300000: provider is already opened for exclusive access by pid 172, usbmuxd

## 전원 소스 변경 및 배터리

- **P0014** · 2026-12-19 00:17:33.493458+0900

    Power Source change. Source:AC

- **P0192** · 2026-12-19 00:18:14.841646+0900

    Power Source change. Source:Batt

- **P0225** · 2026-12-19 00:18:15.816472+0900

    Power Source change. Source:AC

- **P0420** · 2026-12-19 00:18:39.820586+0900

    Battery capacity change posted(0x9003e). Capacity:62 Source:AC

- **P0508** · 2026-12-19 00:19:04.873725+0900

    Power Source change. Source:Batt

- **P0535** · 2026-12-19 00:19:04.958280+0900

    Power Source change. Source:AC

- **P0590** · 2026-12-19 00:19:08.849257+0900

    Power Source change. Source:Batt

- **P0619** · 2026-12-19 00:19:08.975920+0900

    Power Source change. Source:AC

- **P0692** · 2026-12-19 00:19:13.854055+0900

    Power Source change. Source:Batt

- **P0731** · 2026-12-19 00:19:15.858656+0900

    Power Source change. Source:AC

- **P0769** · 2026-12-19 00:19:16.846542+0900

    Power Source change. Source:Batt

- **P0794** · 2026-12-19 00:19:16.940504+0900

    Power Source change. Source:AC

- **P0828** · 2026-12-19 00:19:17.845739+0900

    Power Source change. Source:Batt

- **P0857** · 2026-12-19 00:19:19.855640+0900

    Power Source change. Source:AC

- **P0911** · 2026-12-19 00:19:22.833943+0900

    Power Source change. Source:Batt

- **P0940** · 2026-12-19 00:19:23.872038+0900

    Power Source change. Source:AC

- **P0991** · 2026-12-19 00:19:26.846361+0900

    Power Source change. Source:Batt

- **P1020** · 2026-12-19 00:19:28.885386+0900

    Power Source change. Source:AC

- **P1058** · 2026-12-19 00:19:29.844706+0900

    Power Source change. Source:Batt

- **P1161** · 2026-12-19 00:22:18.974672+0900

    Power Source change. Source:AC

- **P1211** · 2026-12-19 00:22:21.862436+0900

    Power Source change. Source:Batt

- **P1248** · 2026-12-19 00:22:22.829824+0900

    Power Source change. Source:AC

- **P1280** · 2026-12-19 00:22:22.911763+0900

    Power Source change. Source:Batt

- **P1305** · 2026-12-19 00:22:23.854462+0900

    Power Source change. Source:AC

- **P1340** · 2026-12-19 00:22:24.853763+0900

    Power Source change. Source:Batt

- **P1371** · 2026-12-19 00:22:26.884017+0900

    Power Source change. Source:AC

- **P1418** · 2026-12-19 00:22:27.878737+0900

    Power Source change. Source:Batt

- **P1443** · 2026-12-19 00:22:27.949936+0900

    Power Source change. Source:AC

- **P1478** · 2026-12-19 00:22:28.829398+0900

    Power Source change. Source:Batt

- **P1515** · 2026-12-19 00:22:30.858379+0900

    Power Source change. Source:AC

- **P1549** · 2026-12-19 00:22:31.842685+0900

    Power Source change. Source:Batt

- **P1597** · 2026-12-19 00:22:34.856781+0900

    Power Source change. Source:AC

- **P1633** · 2026-12-19 00:22:35.850505+0900

    Power Source change. Source:Batt

- **P1677** · 2026-12-19 00:22:37.840744+0900

    Power Source change. Source:AC

- **P1724** · 2026-12-19 00:22:39.831230+0900

    Battery capacity change posted(0x80039). Capacity:57 Source:Batt

- **P1725** · 2026-12-19 00:22:39.831243+0900

    Power Source change. Source:Batt

- **P1796** · 2026-12-19 00:23:40.041597+0900

    Battery capacity change posted(0x80037). Capacity:55 Source:Batt

- **P1822** · 2026-12-19 00:24:40.043099+0900

    Battery capacity change posted(0x80036). Capacity:54 Source:Batt

## 호스트 전원 관리

- **M0020**

    2026-12-19 00:18:14 +0900 Assertions          	Summary- [System: PrevIdle DeclUser IntPrevDisp kDisp] Using Batt(Charge: 66)          

- **M0021**

    2026-12-19 00:18:15 +0900 Assertions          	Summary- [System: PrevIdle PrevSleep DeclUser IntPrevDisp kCPU kDisp] Using AC(Charge: 66)          

- **M0063**

    2026-12-19 00:19:26 +0900 Assertions          	PID 18843(AMPDevicesAgent) Released PreventUserIdleSystemSleep "com.apple.AMPDevicesAgent.download" 00:01:34  id:0x0x100008a24 [System: PrevIdle PrevSleep DeclUser IntPrevDisp kCPU kDisp]          

- **M0154**

    2026-12-19 00:22:39 +0900 Assertions          	Summary- [System: PrevIdle DeclUser IntPrevDisp kDisp] Using Batt(Charge: 57)          

- **M0167**

    2026-12-19 00:22:53 +0900 Assertions          	PID 18843(AMPDevicesAgent) Created NetworkClientActive "Restoring" 00:00:00  id:0x0x1100008aa0 [System: PrevIdle DeclUser IntPrevDisp NetAcc kDisp]          

- **M0188**

    2026-12-19 00:24:45 +0900 Assertions          	PID 18843(AMPDevicesAgent) Released NetworkClientActive "Restoring" 00:01:52  id:0x0x1100008aa0 [System: PrevIdle DeclUser IntPrevDisp kDisp]          

- **M0195**

    2026-12-19 00:24:57 +0900 Assertions          	PID 18843(AMPDevicesAgent) Released PreventUserIdleSystemSleep "com.apple.AMPDevicesAgent.common" 00:02:07  id:0x0x100008a9d [System: PrevIdle PrevDisp DeclUser IntPrevDisp kDisp]          

- **M0202**

    2026-12-19 00:25:09 +0900 Assertions          	PID 18948(caffeinate) ClientDied PreventUserIdleSystemSleep "caffeinate command-line tool" 00:08:28  id:0x0x100008a19 [System: PrevIdle DeclUser IntPrevDisp kDisp]          

## 로컬 SDK 정의

- [USB.h:390](/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/System/Library/Frameworks/IOKit.framework/Versions/A/Headers/usb/USB.h:390)

    #define kIOUSBPipeStalled                                   iokit_usb_err(0x4f)     // 0xe000404f  Pipe has stalled, error needs to be cleared

- [USB.h:408](/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/System/Library/Frameworks/IOKit.framework/Versions/A/Headers/usb/USB.h:408)

    #define kIOUSBTransactionTimeout                            iokit_usb_err(0x51)     // 0xe0004051  Transaction timed out

- [USB.h:411](/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/System/Library/Frameworks/IOKit.framework/Versions/A/Headers/usb/USB.h:411)

    #define kIOUSBTransactionTimeout                            kIOReturnTimeout

- [USB.h:424](/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/System/Library/Frameworks/IOKit.framework/Versions/A/Headers/usb/USB.h:424)

       4                       kIOUSBPipeStalled           Endpoint returned a STALL PID

- [USB.h:439](/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/System/Library/Frameworks/IOKit.framework/Versions/A/Headers/usb/USB.h:439)

    #define kIOUSBCRCErr            iokit_usb_err(0x01)             // 0xe0004001 Pipe stall, bad CRC

- [IOReturn.h:100](/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/System/Library/Frameworks/IOKit.framework/Versions/A/Headers/IOReturn.h:100)

    #define kIOReturnNoDevice        iokit_common_err(0x2c0) // no such device

- [IOReturn.h:115](/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/System/Library/Frameworks/IOKit.framework/Versions/A/Headers/IOReturn.h:115)

    #define kIOReturnNotOpen         iokit_common_err(0x2cd) // device not open

- [IOReturn.h:124](/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/System/Library/Frameworks/IOKit.framework/Versions/A/Headers/IOReturn.h:124)

    #define kIOReturnTimeout         iokit_common_err(0x2d6) // I/O Timeout

- [IOReturn.h:139](/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/System/Library/Frameworks/IOKit.framework/Versions/A/Headers/IOReturn.h:139)

    #define kIOReturnNoPower         iokit_common_err(0x2e3) // no power to device

- [IOReturn.h:149](/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/System/Library/Frameworks/IOKit.framework/Versions/A/Headers/IOReturn.h:149)

    #define kIOReturnNotResponding   iokit_common_err(0x2ed) // device not responding

- [IOUSBHostFamilyDefinitions.h:70](/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/System/Library/Frameworks/IOKit.framework/Versions/A/Headers/usb/IOUSBHostFamilyDefinitions.h:70)

    #define kUSBHostReturnPipeStalled                   iokit_usbhost_err(0x0)  // 0xe0005000  Pipe has issued a STALL handshake.  Use clearStall to clear this condition.

## 수집 범위와 결과

| 수집 | 상태 | 메시지 수 | 파싱 오류 |
|---|---|---:|---:|
| kernel_usb | ok | 185 | 0 |
| powerd | ok | 1854 | 0 |
| pmset | ok | 203 | 0 |
| power_delivery | ok | 0 | 0 |

통합 로그 조회 범위는 2026-12-19 00:17:00–00:25:30이며 pmset 발췌는 00:17:00–00:25:59이다. power_delivery는 HPM, VBUS, USB-C 전력 협상·과전류·저전압 관련 조건의 추가 조회다. 0건은 해당 조회에서 확보된 메시지가 없다는 뜻이며 전기적 이상이 없었다는 증명이 아니다. 상세 명령은 각 JSON의 command 필드에 보존했다.
