# checkm9 0.1.0 진단 보고서

생성 시각: 2026-12-19T00:45:20.554275+00:00

현재 USB 스냅샷과 선택한 범위의 과거 로그를 각각 표시합니다. 기기 모델과 최종 복구 성공은 자동 확정하지 않습니다.

USB 수집: complete · DFU 후보: 0 · 호스트 내부 장치: 7

|장치|VID:PID|분류|연결 구분|근거|
|---|---|---|---|---|
|Ambient Light Sensor|0x05ac:0x8262|host_internal|host_internal|호스트 내부 버스 또는 Built-In 속성|
|Apple Internal Keyboard / Trackpad|0x05ac:0x027c|host_internal|host_internal|호스트 내부 버스 또는 Built-In 속성|
|Apple T2 Controller|0x05ac:0x8233|host_internal|host_internal|호스트 내부 버스 또는 Built-In 속성|
|FaceTime HD Camera (Built-in)|0x05ac:0x8514|host_internal|host_internal|호스트 내부 버스 또는 Built-In 속성|
|Headset|0x05ac:0x8103|host_internal|host_internal|호스트 내부 버스 또는 Built-In 속성|
|Touch Bar Backlight|0x05ac:0x8102|host_internal|host_internal|호스트 내부 버스 또는 Built-In 속성|
|Touch Bar Display|0x05ac:0x8302|host_internal|host_internal|호스트 내부 버스 또는 Built-In 속성|

로그 수집: partial · 관련 기록: 46 · 저장 기록: 46

- 오류 기록이 있습니다. 오류 코드와 같은 시각의 메시지를 함께 확인하세요.
- 수집이 일부 제한됐습니다. 시간 초과·접근 실패·잘림 상태를 확인하세요.

|수집원|상태|상세|
|---|---|---|
|system_profiler|ok|2026-12-19 09:44:35.395 system_profiler[93851:851712] SPUSBDevice: IOCreatePlugInInterfaceForService failed 0xe00002be 2026-12-19 09:44:35.396 system_profiler[93851:851712] SPUSBDevice: IOCreatePlugInInterfaceForService failed 0xe00002be 2026-12-19 09:44:35.396 system_profiler[93851:851712] SPUSBDevice: IOCreatePlugInInterfaceForService failed 0xe00002be 2026-12-19 09:44:35.397 system_profiler[93851:851712] SPUSBDevice: IOCreatePlugInInterfaceForService failed 0xe00002be 2026-12-19 09:44:35.397 |
|ioreg|ok||
|macOS unified log|timeout|Wall Clock adjustment detected - results might be strange while using --end |

최근 기록 최대 100개입니다. 전체 보관 범위는 report.json에서 확인하세요.

|시각|분류|프로세스|메시지|
|---|---|---|---|
|2026-12-18 19:21:09.490473+0900|phase|MobileDeviceUpdater|-[NSApplication _reopenWindowsAsNecessaryIncludingRestorableState:withFullFidelity:completionHandler:] shouldRestoreState=1 hasPersistentStateToRestore=0 shouldStillRestoreStateAfterPrompting=0|
|2026-12-18 19:25:32.305603+0900|phase|MobileDeviceUpdater|-[NSApplication _setShouldRestoreStateOnNextLaunch:] shouldRestore=1|
|2026-12-18 19:25:32.305843+0900|phase|MobileDeviceUpdater|-[NSApplication _unsetShouldRestoreStateOnNextLaunch]|
|2026-12-18 19:25:32.305912+0900|phase|MobileDeviceUpdater|-[NSApplication _setShouldRestoreStateOnNextLaunch:] shouldRestore=1|
|2026-12-18 21:55:19.737214+0900|phase|MobileDeviceUpdater|-[NSApplication _reopenWindowsAsNecessaryIncludingRestorableState:withFullFidelity:completionHandler:] shouldRestoreState=1 hasPersistentStateToRestore=0 shouldStillRestoreStateAfterPrompting=0|
|2026-12-19 00:14:42.290574+0900|error|MDRemoteServiceSupport|[RestoreService] Failed to get remote device service &#x27;com.apple.RestoreRemoteServices.restoreserviced&#x27; for device with uuid &#x27;[uuid]&#x27;|
|2026-12-19 00:15:51.267219+0900|dfu|MobileDeviceUpdater|Received XPC event - Firmware device was attached: Apple Mobile Device (DFU Mode) [0x1000018a6]|
|2026-12-19 00:15:51.341084+0900|phase|UARPUpdaterServiceDisplay|Entered:_AMDFUDeviceConnected, libusbrestore-device:0x0x7fa8b0708730|
|2026-12-19 00:15:51.345594+0900|phase|AMPDeviceDiscoveryAgent|Entered:_AMDFUDeviceConnected, libusbrestore-device:0x0x7fd80b506c60|
|2026-12-19 00:15:51.384676+0900|error|AMPDeviceDiscoveryAgent|failed to get productID from DFU mode device|
|2026-12-19 00:15:51.523732+0900|phase|MobileDeviceUpdater|Entered:_AMDFUDeviceConnected, libusbrestore-device:0x0x7fda69e0c360|
|2026-12-19 00:15:53.341292+0900|phase|AMPDevicesAgent|Entered:_AMDFUDeviceConnected, libusbrestore-device:0x0x7ff59c926e40|
|2026-12-19 00:18:39.966150+0900|disconnection|AMPDevicesAgent|Entered:_AMDFUDeviceDisconnected, libusbrestore-device:0x0x7ff59c926e40|
|2026-12-19 00:18:39.966168+0900|disconnection|AMPDeviceDiscoveryAgent|Entered:_AMDFUDeviceDisconnected, libusbrestore-device:0x0x7fd80b506c60|
|2026-12-19 00:18:39.966241+0900|disconnection|AMPDevicesAgent|Entered:__thr_AMDFUDeviceDisconnected, libusbrestore-device:0x0x7ff59c926e40|
|2026-12-19 00:18:39.966265+0900|disconnection|AMPDeviceDiscoveryAgent|Entered:__thr_AMDFUDeviceDisconnected, libusbrestore-device:0x0x7fd80b506c60|
|2026-12-19 00:18:39.966432+0900|disconnection|AMPDevicesAgent|DFU mode device disconnected|
|2026-12-19 00:18:39.966463+0900|disconnection|AMPDeviceDiscoveryAgent|DFU mode device disconnected|
|2026-12-19 00:18:39.966955+0900|error|AMPDeviceDiscoveryAgent|failed to get productID from DFU mode device|
|2026-12-19 00:18:39.989252+0900|disconnection|UARPUpdaterServiceDisplay|Entered:_AMDFUDeviceDisconnected, libusbrestore-device:0x0x7fa8b0708730|
|2026-12-19 00:18:39.989254+0900|disconnection|MobileDeviceUpdater|Entered:_AMDFUDeviceDisconnected, libusbrestore-device:0x0x7fda69e0c360|
|2026-12-19 00:18:39.989458+0900|disconnection|UARPUpdaterServiceDisplay|Entered:__thr_AMDFUDeviceDisconnected, libusbrestore-device:0x0x7fa8b0708730|
|2026-12-19 00:18:39.989530+0900|disconnection|MobileDeviceUpdater|Entered:__thr_AMDFUDeviceDisconnected, libusbrestore-device:0x0x7fda69e0c360|
|2026-12-19 00:18:39.989692+0900|disconnection|UARPUpdaterServiceDisplay|DFU mode device disconnected|
|2026-12-19 00:18:39.989794+0900|disconnection|MobileDeviceUpdater|DFU mode device disconnected|
|2026-12-19 00:19:48.092779+0900|dfu|MobileDeviceUpdater|Received XPC event - Firmware device was attached: Apple Mobile Device (DFU Mode) [0x100001942]|
|2026-12-19 00:19:48.169676+0900|phase|AMPDeviceDiscoveryAgent|Entered:_AMDFUDeviceConnected, libusbrestore-device:0x0x7fd80ca0a010|
|2026-12-19 00:19:48.190762+0900|phase|UARPUpdaterServiceDisplay|Entered:_AMDFUDeviceConnected, libusbrestore-device:0x0x7fa8b4c0cdc0|
|2026-12-19 00:19:48.192837+0900|error|AMPDeviceDiscoveryAgent|failed to get productID from DFU mode device|
|2026-12-19 00:19:48.347542+0900|phase|AMPDevicesAgent|Entered:_AMDFUDeviceConnected, libusbrestore-device:0x0x7ff59ce097f0|
|2026-12-19 00:19:48.592095+0900|phase|MobileDeviceUpdater|Entered:_AMDFUDeviceConnected, libusbrestore-device:0x0x7fda6bc12c50|
|2026-12-19 00:22:00.316154+0900|disconnection|AMPDevicesAgent|Entered:_AMDFUDeviceDisconnected, libusbrestore-device:0x0x7ff59ce097f0|
|2026-12-19 00:22:00.316161+0900|disconnection|AMPDeviceDiscoveryAgent|Entered:_AMDFUDeviceDisconnected, libusbrestore-device:0x0x7fd80ca0a010|
|2026-12-19 00:22:00.316229+0900|disconnection|AMPDevicesAgent|Entered:__thr_AMDFUDeviceDisconnected, libusbrestore-device:0x0x7ff59ce097f0|
|2026-12-19 00:22:00.316248+0900|disconnection|AMPDeviceDiscoveryAgent|Entered:__thr_AMDFUDeviceDisconnected, libusbrestore-device:0x0x7fd80ca0a010|
|2026-12-19 00:22:00.316471+0900|disconnection|AMPDeviceDiscoveryAgent|DFU mode device disconnected|
|2026-12-19 00:22:00.316511+0900|disconnection|AMPDevicesAgent|DFU mode device disconnected|
|2026-12-19 00:22:00.316708+0900|error|AMPDeviceDiscoveryAgent|failed to get productID from DFU mode device|
|2026-12-19 00:22:00.339166+0900|disconnection|UARPUpdaterServiceDisplay|Entered:_AMDFUDeviceDisconnected, libusbrestore-device:0x0x7fa8b4c0cdc0|
|2026-12-19 00:22:00.339177+0900|disconnection|MobileDeviceUpdater|Entered:_AMDFUDeviceDisconnected, libusbrestore-device:0x0x7fda6bc12c50|
|2026-12-19 00:22:00.339273+0900|disconnection|MobileDeviceUpdater|Entered:__thr_AMDFUDeviceDisconnected, libusbrestore-device:0x0x7fda6bc12c50|
|2026-12-19 00:22:00.339280+0900|disconnection|UARPUpdaterServiceDisplay|Entered:__thr_AMDFUDeviceDisconnected, libusbrestore-device:0x0x7fa8b4c0cdc0|
|2026-12-19 00:22:00.339456+0900|disconnection|MobileDeviceUpdater|DFU mode device disconnected|
|2026-12-19 00:22:00.339505+0900|disconnection|UARPUpdaterServiceDisplay|DFU mode device disconnected|
|2026-12-19 00:22:00.390293+0900|dfu|MobileDeviceUpdater|Received XPC event - Firmware device was attached: Apple Mobile Device (DFU Mode) [0x1000019a0]|
|2026-12-19 00:22:00.646518+0900|phase|AMPDeviceDiscoveryAgent|Entered:_AMDFUDeviceConnected, libusbrestore-device:0x0x7fd80cc05ce0|

원본 로그·장치 일련번호는 저장하지 않습니다. 자유 형식 메시지의 자동 마스킹에는 한계가 있으므로 외부 공유 전 내용을 확인하세요.

[Apple 공식 Mac 펌웨어 복구 안내](https://support.apple.com/ko-kr/108900) · [USB ID 참고](https://usb-ids.gowdy.us/read/UD/05ac)
