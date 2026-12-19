# checkm9 0.1.0 진단 보고서

생성 시각: 2026-12-19T00:48:24.095211+00:00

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

로그 수집: complete · 관련 기록: 140 · 저장 기록: 140

- 오류 기록이 있습니다. 오류 코드와 같은 시각의 메시지를 함께 확인하세요.

|수집원|상태|상세|
|---|---|---|
|system_profiler|ok|2026-12-19 09:47:08.888 system_profiler[94195:854272] SPUSBDevice: IOCreatePlugInInterfaceForService failed 0xe00002be 2026-12-19 09:47:08.889 system_profiler[94195:854272] SPUSBDevice: IOCreatePlugInInterfaceForService failed 0xe00002be 2026-12-19 09:47:08.889 system_profiler[94195:854272] SPUSBDevice: IOCreatePlugInInterfaceForService failed 0xe00002be 2026-12-19 09:47:08.890 system_profiler[94195:854272] SPUSBDevice: IOCreatePlugInInterfaceForService failed 0xe00002be 2026-12-19 09:47:08.890 |
|ioreg|ok||
|macOS unified log|ok|Wall Clock adjustment detected - results might be strange while using --end |

최근 기록 최대 100개입니다. 전체 보관 범위는 report.json에서 확인하세요.

|시각|분류|프로세스|메시지|
|---|---|---|---|
|2026-12-19 00:19:48.699953+0900|phase|MobileDeviceUpdater|Known, supported, and restorable device. Continuing...|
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
|2026-12-19 00:22:00.647539+0900|phase|AMPDevicesAgent|Entered:_AMDFUDeviceConnected, libusbrestore-device:0x0x7ff59af13930|
|2026-12-19 00:22:00.667239+0900|error|AMPDeviceDiscoveryAgent|failed to get productID from DFU mode device|
|2026-12-19 00:22:00.745058+0900|phase|UARPUpdaterServiceDisplay|Entered:_AMDFUDeviceConnected, libusbrestore-device:0x0x7fa8b4b05450|
|2026-12-19 00:22:00.745076+0900|phase|MobileDeviceUpdater|Entered:_AMDFUDeviceConnected, libusbrestore-device:0x0x7fda6be15c80|
|2026-12-19 00:22:00.789368+0900|phase|MobileDeviceUpdater|Discovered a device. Asking if the device is restorable.|
|2026-12-19 00:22:00.798488+0900|phase|MobileDeviceUpdater|Known, supported, and restorable device. Continuing...|
|2026-12-19 00:22:53.227973+0900|phase|AMPDevicesAgent|AMPDevicesAgent: Adding additional restore options|
|2026-12-19 00:22:53.232442+0900|dfu|AMPDevicesAgent|State Machine Dump, status:RUNNING - [state:DFU remaining-cycles:2 (current state)] -&gt; [state:Recovery remaining-cycles:2] -&gt; [state:RestoreOS remaining-cycles:1]|
|2026-12-19 00:22:53.233972+0900|dfu|AMPDevicesAgent|DFU mode device can&#x27;t get board config with NULL device map|
|2026-12-19 00:22:53.234074+0900|error|AMPDevicesAgent|failed to get board config from DFU mode device|
|2026-12-19 00:22:53.234483+0900|error|AMPDevicesAgent|failed to get serial number from DFU mode device|
|2026-12-19 00:22:53.239080+0900|error|AMPDevicesAgent|AMRestorableDeviceCopyPSDProbe: Failure to locate probe for [0x14300000] in IORegistry|
|2026-12-19 00:22:53.300510+0900|error|AMPDevicesAgent|Failed to create recovery OS variant , no recovery variant in options nor restore variant.|
|2026-12-19 00:22:53.331759+0900|phase|AMPDevicesAgent|Couldn&#x27;t find recovery OS variant in the restore variant based on the behavior based variant.|
|2026-12-19 00:22:56.357863+0900|dfu|AMPDevicesAgent|&lt;DFU Device 0x7ff59af13930&gt;: production fused device|
|2026-12-19 00:22:57.463760+0900|disconnection|AMPDevicesAgent|Entered:_AMDFUDeviceDisconnected, libusbrestore-device:0x0x7ff59af13930|
|2026-12-19 00:22:57.463804+0900|disconnection|AMPDeviceDiscoveryAgent|Entered:_AMDFUDeviceDisconnected, libusbrestore-device:0x0x7fd80cc05ce0|
|2026-12-19 00:22:57.463880+0900|disconnection|AMPDeviceDiscoveryAgent|Entered:__thr_AMDFUDeviceDisconnected, libusbrestore-device:0x0x7fd80cc05ce0|
|2026-12-19 00:22:57.463945+0900|disconnection|AMPDevicesAgent|Entered:__thr_AMDFUDeviceDisconnected, libusbrestore-device:0x0x7ff59af13930|
|2026-12-19 00:22:57.463987+0900|disconnection|AMPDeviceDiscoveryAgent|DFU mode device disconnected|
|2026-12-19 00:22:57.464057+0900|disconnection|AMPDevicesAgent|DFU mode device disconnected|
|2026-12-19 00:22:57.464157+0900|error|AMPDeviceDiscoveryAgent|failed to get productID from DFU mode device|
|2026-12-19 00:22:57.488971+0900|disconnection|UARPUpdaterServiceDisplay|Entered:_AMDFUDeviceDisconnected, libusbrestore-device:0x0x7fa8b4b05450|
|2026-12-19 00:22:57.488983+0900|disconnection|MobileDeviceUpdater|Entered:_AMDFUDeviceDisconnected, libusbrestore-device:0x0x7fda6be15c80|
|2026-12-19 00:22:57.489064+0900|disconnection|UARPUpdaterServiceDisplay|Entered:__thr_AMDFUDeviceDisconnected, libusbrestore-device:0x0x7fa8b4b05450|
|2026-12-19 00:22:57.489079+0900|disconnection|MobileDeviceUpdater|Entered:__thr_AMDFUDeviceDisconnected, libusbrestore-device:0x0x7fda6be15c80|
|2026-12-19 00:22:57.489253+0900|disconnection|UARPUpdaterServiceDisplay|DFU mode device disconnected|
|2026-12-19 00:22:57.489269+0900|disconnection|MobileDeviceUpdater|DFU mode device disconnected|
|2026-12-19 00:23:00.728235+0900|phase|MobileDeviceUpdater|Received XPC event - Firmware device was attached: Apple Mobile Device (Recovery Mode) [0x1000019fd]|
|2026-12-19 00:23:00.839960+0900|phase|UARPUpdaterServiceDisplay|Entered:_AMRecoveryDeviceConnected, libusbrestore-device:0x0x7fa8b1707550|
|2026-12-19 00:23:00.840217+0900|phase|UARPUpdaterServiceDisplay|Entered:__thr_AMRecoveryDeviceConnected, libusbrestore-device:0x0x7fa8b1707550|
|2026-12-19 00:23:00.980871+0900|phase|AMPDevicesAgent|Entered:_AMRecoveryDeviceConnected, libusbrestore-device:0x0x7ff59ce9d670|
|2026-12-19 00:23:00.980971+0900|phase|AMPDeviceDiscoveryAgent|Entered:_AMRecoveryDeviceConnected, libusbrestore-device:0x0x7fd80b710cf0|
|2026-12-19 00:23:00.980978+0900|phase|AMPDevicesAgent|Entered:__thr_AMRecoveryDeviceConnected, libusbrestore-device:0x0x7ff59ce9d670|
|2026-12-19 00:23:00.981111+0900|phase|AMPDeviceDiscoveryAgent|Entered:__thr_AMRecoveryDeviceConnected, libusbrestore-device:0x0x7fd80b710cf0|
|2026-12-19 00:23:00.981229+0900|phase|AMPDevicesAgent|Recovery mode device connected|
|2026-12-19 00:23:00.992708+0900|error|AMPDeviceDiscoveryAgent|failed to get productID from recovery mode device|
|2026-12-19 00:23:00.993200+0900|phase|MobileDeviceUpdater|Entered:_AMRecoveryDeviceConnected, libusbrestore-device:0x0x7fda6be15d00|
|2026-12-19 00:23:00.993303+0900|phase|MobileDeviceUpdater|Entered:__thr_AMRecoveryDeviceConnected, libusbrestore-device:0x0x7fda6be15d00|
|2026-12-19 00:23:00.993888+0900|phase|MobileDeviceUpdater|Discovered a device. Asking if the device is restorable.|
|2026-12-19 00:23:01.003962+0900|phase|MobileDeviceUpdater|Known, supported, and restorable device. Continuing...|
|2026-12-19 00:23:01.037304+0900|phase|AMPDevicesAgent|_AMRestoreCopyDeviceMapPlistEntryForHardware: firmwareDirectory not in options|
|2026-12-19 00:23:01.042264+0900|phase|AMPDevicesAgent|_AMRestoreCopyDeviceMapPlistEntryForHardware: firmwareDirectory not in options|
|2026-12-19 00:23:01.044087+0900|phase|AMPDevicesAgent|&lt;Recovery Mode Device 0x7ff59ce9d670&gt;: production fused device|
|2026-12-19 00:23:01.044998+0900|phase|AMPDevicesAgent|_AMRestoreCopyDeviceMapPlistEntryForHardware: firmwareDirectory not in options|
|2026-12-19 00:23:01.048430+0900|phase|AMPDevicesAgent|_AMRestoreCopyDeviceMapPlistEntryForHardware: firmwareDirectory not in options|
|2026-12-19 00:23:01.060228+0900|error|AMPDevicesAgent|Failed to get URL for key: RestoreLogo|
|2026-12-19 00:23:01.061091+0900|phase|AMPDevicesAgent|_AMRestoreCopyDeviceMapPlistEntryForHardware: firmwareDirectory not in options|
|2026-12-19 00:23:01.074087+0900|phase|AMPDevicesAgent|_AMRestoreCopyDeviceMapPlistEntryForHardware: firmwareDirectory not in options|
|2026-12-19 00:23:04.498311+0900|phase|AMPDevicesAgent|_AMRestoreCopyDeviceMapPlistEntryForHardware: firmwareDirectory not in options|
|2026-12-19 00:23:08.100583+0900|disconnection|MobileDeviceUpdater|Entered:_AMRecoveryDeviceDisconnected, libusbrestore-device:0x0x7fda6be15d00|
|2026-12-19 00:23:08.100590+0900|disconnection|AMPDevicesAgent|Entered:_AMRecoveryDeviceDisconnected, libusbrestore-device:0x0x7ff59ce9d670|
|2026-12-19 00:23:08.100629+0900|disconnection|AMPDeviceDiscoveryAgent|Entered:_AMRecoveryDeviceDisconnected, libusbrestore-device:0x0x7fd80b710cf0|
|2026-12-19 00:23:08.100679+0900|disconnection|MobileDeviceUpdater|Entered:__thr_AMRecoveryDeviceDisconnected, libusbrestore-device:0x0x7fda6be15d00|
|2026-12-19 00:23:08.100728+0900|disconnection|AMPDevicesAgent|Entered:__thr_AMRecoveryDeviceDisconnected, libusbrestore-device:0x0x7ff59ce9d670|
|2026-12-19 00:23:08.100792+0900|disconnection|UARPUpdaterServiceDisplay|Entered:_AMRecoveryDeviceDisconnected, libusbrestore-device:0x0x7fa8b1707550|
|2026-12-19 00:23:08.100793+0900|disconnection|AMPDeviceDiscoveryAgent|Entered:__thr_AMRecoveryDeviceDisconnected, libusbrestore-device:0x0x7fd80b710cf0|
|2026-12-19 00:23:08.100943+0900|disconnection|MobileDeviceUpdater|Recovery mode device disconnected|
|2026-12-19 00:23:08.100979+0900|disconnection|UARPUpdaterServiceDisplay|Entered:__thr_AMRecoveryDeviceDisconnected, libusbrestore-device:0x0x7fa8b1707550|
|2026-12-19 00:23:08.101144+0900|disconnection|AMPDeviceDiscoveryAgent|Recovery mode device disconnected|
|2026-12-19 00:23:08.101160+0900|disconnection|AMPDevicesAgent|Recovery mode device disconnected|
|2026-12-19 00:23:08.101482+0900|error|AMPDeviceDiscoveryAgent|failed to get productID from recovery mode device|
|2026-12-19 00:23:08.101603+0900|disconnection|UARPUpdaterServiceDisplay|Recovery mode device disconnected|
|2026-12-19 00:23:10.186933+0900|phase|AMPDevicesAgent|AMPDevicesAgent: Restore-mode device appeared, device 0x7ff59cf30fb0|
|2026-12-19 00:23:10.188547+0900|phase|AMPDevicesAgent|RestoreOS mode device connected|
|2026-12-19 00:23:10.199704+0900|phase|MobileDeviceUpdater|Discovered a device. Asking if the device is restorable.|
|2026-12-19 00:23:10.245679+0900|phase|MobileDeviceUpdater|Known, supported, and restorable device. Continuing...|
|2026-12-19 00:23:12.234749+0900|error|AMPDevicesAgent|_copyDeviceProperty() failed for restore bootargs|
|2026-12-19 00:23:12.236979+0900|phase|AMPDevicesAgent|Can&#x27;t return padding information since it&#x27;s not in the Restore.plist, looking in BuildManifest.plist|
|2026-12-19 00:24:47.750742+0900|disconnection|AMPDevicesAgent|RestoreOS mode device disconnected|
|2026-12-19 00:24:47.750757+0900|disconnection|AMPDeviceDiscoveryAgent|RestoreOS mode device disconnected|
|2026-12-19 00:24:47.750904+0900|disconnection|MobileDeviceUpdater|RestoreOS mode device disconnected|
|2026-12-19 00:24:47.750957+0900|disconnection|UARPUpdaterServiceDisplay|RestoreOS mode device disconnected|
|2026-12-19 00:24:58.525834+0900|phase|MobileDeviceUpdater|Discovered a device. Asking if the device is restorable.|
|2026-12-19 00:24:58.526194+0900|error|MDRemoteServiceSupport|[RestoreService] Failed to get remote device service &#x27;com.apple.RestoreRemoteServices.restoreserviced&#x27; for device with uuid &#x27;[uuid]&#x27;|
|2026-12-19 00:24:58.526297+0900|phase|UARPUpdaterServiceDisplay|mdrsDevice:0x7fa8b1405b00 attached to restorableDevice:0x7fa8b1704cb0, ECID:[redacted]|
|2026-12-19 00:24:58.526402+0900|phase|UARPUpdaterServiceDisplay|Device:0x7fa8b1704cb0 API Availability incoming changes:{     AMRestorableDeviceCopyProperties = Available;     AMRestorableDeviceReboot = Available;     AMRestorableDeviceRebootToRecovery = Available; }|
|2026-12-19 00:24:58.526456+0900|phase|UARPUpdaterServiceDisplay|Device:0x7fa8b1704cb0 Current API Availability:{     AMRestorableDeviceCopyProperties = Available;     AMRestorableDeviceReboot = Available;     AMRestorableDeviceRebootToRecovery = Available; }|
|2026-12-19 00:24:58.527840+0900|error|MDRemoteServiceSupport|[RestoreService] Failed to get remote device service &#x27;com.apple.RestoreRemoteServices.restoreserviced&#x27; for device with uuid &#x27;[uuid]&#x27;|
|2026-12-19 00:24:58.528162+0900|error|MDRemoteServiceSupport|[RestoreService] Failed to get remote device service &#x27;com.apple.RestoreRemoteServices.restoreserviced&#x27; for device with uuid &#x27;[uuid]&#x27;|
|2026-12-19 00:24:58.542336+0900|phase|MobileDeviceUpdater|Known, supported, and restorable device. Continuing...|
|2026-12-19 00:29:08.792184+0900|phase|UARPUpdaterServiceDisplay|mdrsDevice:0x7fa8b1405b00 detached from restorableDevice:0x7fa8b1704cb0, ECID:[redacted]|
|2026-12-19 00:29:08.792328+0900|phase|UARPUpdaterServiceDisplay|Device:0x7fa8b1704cb0 API Availability incoming changes:{     AMRestorableDeviceCopyProperties = &quot;Not Available&quot;;     AMRestorableDeviceReboot = &quot;Not Available&quot;;     AMRestorableDeviceRebootToRecovery = &quot;Not Available&quot;; }|
|2026-12-19 00:29:08.792435+0900|phase|UARPUpdaterServiceDisplay|Device:0x7fa8b1704cb0 Current API Availability:{     AMRestorableDeviceCopyProperties = &quot;Not Available&quot;;     AMRestorableDeviceReboot = &quot;Not Available&quot;;     AMRestorableDeviceRebootToRecovery = &quot;Not Available&quot;; }|

원본 로그·장치 일련번호는 저장하지 않습니다. 자유 형식 메시지의 자동 마스킹에는 한계가 있으므로 외부 공유 전 내용을 확인하세요.

[Apple 공식 Mac 펌웨어 복구 안내](https://support.apple.com/ko-kr/108900) · [USB ID 참고](https://usb-ids.gowdy.us/read/UD/05ac)
