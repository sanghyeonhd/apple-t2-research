# A2141 복원 분석 — 선별 근거

U 번호는 기존 JSON의 0부터 시작하는 events 인덱스, L은 당시 통합 로그 내보내기 행 번호입니다. A 번호는 iBridgeUpdater.log 원본 행 번호입니다. 원본 전체를 복사하지 않고 진단에 필요한 행만 가렸습니다. 시간은 원본의 KST(+09:00) 기준입니다.

## 통합 로그

- **U000 / L15** · 2026-12-18 19:21:09.490471+0900 · MobileDeviceUpdater

    void _NSDisableAutomaticTerminationAndLog(NSString *) Restoring windows

- **U001 / L16** · 2026-12-18 19:21:09.490473+0900 · MobileDeviceUpdater

    -[NSApplication _reopenWindowsAsNecessaryIncludingRestorableState:withFullFidelity:completionHandler:] shouldRestoreState=1 hasPersistentStateToRestore=0 shouldStillRestoreStateAfterPrompting=0

- **U002 / L17** · 2026-12-18 19:21:09.533997+0900 · MobileDeviceUpdater

    void _NSEnableAutomaticTerminationAndLog(NSString *) Restoring windows

- **U003 / L218** · 2026-12-18 19:25:32.305603+0900 · MobileDeviceUpdater

    -[NSApplication _setShouldRestoreStateOnNextLaunch:] shouldRestore=1

- **U004 / L219** · 2026-12-18 19:25:32.305843+0900 · MobileDeviceUpdater

    -[NSApplication _unsetShouldRestoreStateOnNextLaunch]

- **U005 / L220** · 2026-12-18 19:25:32.305912+0900 · MobileDeviceUpdater

    -[NSApplication _setShouldRestoreStateOnNextLaunch:] shouldRestore=1

- **U006 / L221** · 2026-12-18 21:55:19.737212+0900 · MobileDeviceUpdater

    void _NSDisableAutomaticTerminationAndLog(NSString *) Restoring windows

- **U007 / L222** · 2026-12-18 21:55:19.737214+0900 · MobileDeviceUpdater

    -[NSApplication _reopenWindowsAsNecessaryIncludingRestorableState:withFullFidelity:completionHandler:] shouldRestoreState=1 hasPersistentStateToRestore=0 shouldStillRestoreStateAfterPrompting=0

- **U008 / L223** · 2026-12-18 21:55:19.740968+0900 · MobileDeviceUpdater

    void _NSEnableAutomaticTerminationAndLog(NSString *) Restoring windows

- **U009 / L438** · 2026-12-19 00:14:42.287612+0900 · MobileDeviceUpdater

    Discovered a device. Asking if the device is restorable.

- **U010 / L439** · 2026-12-19 00:14:42.290574+0900 · MDRemoteServiceSupport

    [RestoreService] Failed to get remote device service 'com.apple.RestoreRemoteServices.restoreserviced' for device with uuid '[uuid]'

- **U011 / L440** · 2026-12-19 00:14:42.315737+0900 · MobileDeviceUpdater

    Known, supported, and restorable device. Continuing...

- **U012 / L441** · 2026-12-19 00:15:51.267219+0900 · MobileDeviceUpdater

    Received XPC event - Firmware device was attached: Apple Mobile Device (DFU Mode) [0x1000018a6]

- **U013 / L475** · 2026-12-19 00:15:51.341084+0900 · UARPUpdaterServiceDisplay

    Entered:_AMDFUDeviceConnected, libusbrestore-device:0x0x7fa8b0708730

- **U014 / L476** · 2026-12-19 00:15:51.345594+0900 · AMPDeviceDiscoveryAgent

    Entered:_AMDFUDeviceConnected, libusbrestore-device:0x0x7fd80b506c60

- **U015 / L477** · 2026-12-19 00:15:51.384676+0900 · AMPDeviceDiscoveryAgent

    failed to get productID from DFU mode device

- **U016 / L478** · 2026-12-19 00:15:51.523732+0900 · MobileDeviceUpdater

    Entered:_AMDFUDeviceConnected, libusbrestore-device:0x0x7fda69e0c360

- **U017 / L479** · 2026-12-19 00:15:51.538051+0900 · MobileDeviceUpdater

    Discovered a device. Asking if the device is restorable.

- **U018 / L480** · 2026-12-19 00:15:51.549787+0900 · MobileDeviceUpdater

    Known, supported, and restorable device. Continuing...

- **U019 / L598** · 2026-12-19 00:15:53.341292+0900 · AMPDevicesAgent

    Entered:_AMDFUDeviceConnected, libusbrestore-device:0x0x7ff59c926e40

- **U020 / L624** · 2026-12-19 00:18:39.966150+0900 · AMPDevicesAgent

    Entered:_AMDFUDeviceDisconnected, libusbrestore-device:0x0x7ff59c926e40

- **U026 / L630** · 2026-12-19 00:18:39.966955+0900 · AMPDeviceDiscoveryAgent

    failed to get productID from DFU mode device

- **U032 / L636** · 2026-12-19 00:18:39.989794+0900 · MobileDeviceUpdater

    DFU mode device disconnected

- **U033 / L637** · 2026-12-19 00:19:48.092779+0900 · MobileDeviceUpdater

    Received XPC event - Firmware device was attached: Apple Mobile Device (DFU Mode) [0x100001942]

- **U036 / L640** · 2026-12-19 00:19:48.192837+0900 · AMPDeviceDiscoveryAgent

    failed to get productID from DFU mode device

- **U040 / L644** · 2026-12-19 00:19:48.699953+0900 · MobileDeviceUpdater

    Known, supported, and restorable device. Continuing...

- **U041 / L645** · 2026-12-19 00:22:00.316154+0900 · AMPDevicesAgent

    Entered:_AMDFUDeviceDisconnected, libusbrestore-device:0x0x7ff59ce097f0

- **U047 / L651** · 2026-12-19 00:22:00.316708+0900 · AMPDeviceDiscoveryAgent

    failed to get productID from DFU mode device

- **U053 / L657** · 2026-12-19 00:22:00.339505+0900 · UARPUpdaterServiceDisplay

    DFU mode device disconnected

- **U054 / L658** · 2026-12-19 00:22:00.390293+0900 · MobileDeviceUpdater

    Received XPC event - Firmware device was attached: Apple Mobile Device (DFU Mode) [0x1000019a0]

- **U057 / L661** · 2026-12-19 00:22:00.667239+0900 · AMPDeviceDiscoveryAgent

    failed to get productID from DFU mode device

- **U061 / L665** · 2026-12-19 00:22:00.798488+0900 · MobileDeviceUpdater

    Known, supported, and restorable device. Continuing...

- **U062 / L666** · 2026-12-19 00:22:53.227973+0900 · AMPDevicesAgent

    AMPDevicesAgent: Adding additional restore options

- **U063 / L667** · 2026-12-19 00:22:53.232442+0900 · AMPDevicesAgent

    State Machine Dump, status:RUNNING - [state:DFU remaining-cycles:2 (current state)] -> [state:Recovery remaining-cycles:2] -> [state:RestoreOS remaining-cycles:1]

- **U064 / L668** · 2026-12-19 00:22:53.233972+0900 · AMPDevicesAgent

    DFU mode device can't get board config with NULL device map

- **U065 / L669** · 2026-12-19 00:22:53.234074+0900 · AMPDevicesAgent

    failed to get board config from DFU mode device

- **U066 / L670** · 2026-12-19 00:22:53.234483+0900 · AMPDevicesAgent

    failed to get serial number from DFU mode device

- **U067 / L671** · 2026-12-19 00:22:53.239080+0900 · AMPDevicesAgent

    AMRestorableDeviceCopyPSDProbe: Failure to locate probe for [0x14300000] in IORegistry

- **U068 / L672** · 2026-12-19 00:22:53.300510+0900 · AMPDevicesAgent

    Failed to create recovery OS variant , no recovery variant in options nor restore variant.

- **U069 / L673** · 2026-12-19 00:22:53.331759+0900 · AMPDevicesAgent

    Couldn't find recovery OS variant in the restore variant based on the behavior based variant.

- **U071 / L675** · 2026-12-19 00:22:57.463760+0900 · AMPDevicesAgent

    Entered:_AMDFUDeviceDisconnected, libusbrestore-device:0x0x7ff59af13930

- **U077 / L681** · 2026-12-19 00:22:57.464157+0900 · AMPDeviceDiscoveryAgent

    failed to get productID from DFU mode device

- **U083 / L687** · 2026-12-19 00:22:57.489269+0900 · MobileDeviceUpdater

    DFU mode device disconnected

- **U084 / L688** · 2026-12-19 00:23:00.728235+0900 · MobileDeviceUpdater

    Received XPC event - Firmware device was attached: Apple Mobile Device (Recovery Mode) [0x1000019fd]

- **U091 / L695** · 2026-12-19 00:23:00.981229+0900 · AMPDevicesAgent

    Recovery mode device connected

- **U092 / L696** · 2026-12-19 00:23:00.992708+0900 · AMPDeviceDiscoveryAgent

    failed to get productID from recovery mode device

- **U096 / L700** · 2026-12-19 00:23:01.003962+0900 · MobileDeviceUpdater

    Known, supported, and restorable device. Continuing...

- **U102 / L706** · 2026-12-19 00:23:01.060228+0900 · AMPDevicesAgent

    Failed to get URL for key: RestoreLogo

- **U106 / L710** · 2026-12-19 00:23:08.100583+0900 · MobileDeviceUpdater

    Entered:_AMRecoveryDeviceDisconnected, libusbrestore-device:0x0x7fda6be15d00

- **U117 / L721** · 2026-12-19 00:23:08.101482+0900 · AMPDeviceDiscoveryAgent

    failed to get productID from recovery mode device

- **U118 / L722** · 2026-12-19 00:23:08.101603+0900 · UARPUpdaterServiceDisplay

    Recovery mode device disconnected

- **U119 / L723** · 2026-12-19 00:23:10.186933+0900 · AMPDevicesAgent

    AMPDevicesAgent: Restore-mode device appeared, device 0x7ff59cf30fb0

- **U120 / L724** · 2026-12-19 00:23:10.188547+0900 · AMPDevicesAgent

    RestoreOS mode device connected

- **U122 / L726** · 2026-12-19 00:23:10.245679+0900 · MobileDeviceUpdater

    Known, supported, and restorable device. Continuing...

- **U123 / L727** · 2026-12-19 00:23:12.234749+0900 · AMPDevicesAgent

    _copyDeviceProperty() failed for restore bootargs

- **U124 / L728** · 2026-12-19 00:23:12.236979+0900 · AMPDevicesAgent

    Can't return padding information since it's not in the Restore.plist, looking in BuildManifest.plist

- **U125 / L729** · 2026-12-19 00:24:47.750742+0900 · AMPDevicesAgent

    RestoreOS mode device disconnected

- **U128 / L732** · 2026-12-19 00:24:47.750957+0900 · UARPUpdaterServiceDisplay

    RestoreOS mode device disconnected

- **U129 / L733** · 2026-12-19 00:24:58.525834+0900 · MobileDeviceUpdater

    Discovered a device. Asking if the device is restorable.

- **U130 / L734** · 2026-12-19 00:24:58.526194+0900 · MDRemoteServiceSupport

    [RestoreService] Failed to get remote device service 'com.apple.RestoreRemoteServices.restoreserviced' for device with uuid '[uuid]'

- **U134 / L738** · 2026-12-19 00:24:58.527840+0900 · MDRemoteServiceSupport

    [RestoreService] Failed to get remote device service 'com.apple.RestoreRemoteServices.restoreserviced' for device with uuid '[uuid]'

- **U135 / L739** · 2026-12-19 00:24:58.528162+0900 · MDRemoteServiceSupport

    [RestoreService] Failed to get remote device service 'com.apple.RestoreRemoteServices.restoreserviced' for device with uuid '[uuid]'

- **U136 / L740** · 2026-12-19 00:24:58.542336+0900 · MobileDeviceUpdater

    Known, supported, and restorable device. Continuing...

## Apple iBridge 업데이터

날짜는 첫 행의 2026-12-19를 따릅니다. 이후 행은 시각만 표시되며 통합 로그와 수 ms 차이가 있습니다.

- **A0001**

    2026-12-19 00:22:49.000 AMPDevicesAgent[18843:2c2fb]: restore library built Jan 16 2026 at 11:31:15

- **A0002**

    2026-12-19 00:22:49.000 AMPDevicesAgent[18843:2c2fb]: AMPDevicesAgent: 1.5.6.11

- **A0003**

    2026-12-19 00:22:49.000 AMPDevicesAgent[18843:2c2fb]: AMPDevicesAgent: Apple Mobile Device version: 1827.100.17.100.1

- **A0004**

    2026-12-19 00:22:49.000 AMPDevicesAgent[18843:2c2fb]: AMPDevicesAgent: Software payload version: 24P6005

- **A0006**

    [00:22:53.2234] DFU mode device can't get board config with NULL device map

- **A0007**

    [00:22:53.2234] failed to get board config from DFU mode device

- **A0008**

    [00:22:53.2238] failed to get serial number from DFU mode device

- **A0009**

    [00:22:53.2283] AMRestorableDeviceCopyPSDProbe: Failure to locate probe for [0x14300000] in IORegistry

- **A0027**

    [00:22:53.2311] Successfully applied power assertion

- **A0028**

    [00:22:53.2385] requested restore behavior: Erase

- **A0031**

    [00:22:53.2790] amai: AMAuthInstallBundleCopyBuildIdentityForVariant: AMAuthInstallBundleCopyBuildIdentityForVariant: Found variant: Customer Erase Install (IPSW)

- **A0033**

    [00:22:53.2897] Failed to create recovery OS variant , no recovery variant in options nor restore variant.

- **A0037**

    [00:22:53.3143] amai: AMAuthInstallBundleCopyBuildIdentityForVariant: AMAuthInstallBundleCopyBuildIdentityForVariant: Found variant: Customer Erase Install (IPSW)

- **A0038**

    [00:22:53.3209] Couldn't find recovery OS variant in the restore variant based on the behavior based variant.

- **A0039**

    [00:22:53.3220] No recovery variant found in bundle, continue without recovery OS installation.

- **A0089**

    [00:22:55.2803] amai: _AMAuthInstallBundleCreateServerRequestDictionary: entry "RestoreLogo" not part of manifest, skipping

- **A0149**

    [00:22:55.8849] amai: _AMAuthInstallBundlePopulatePersonalizedBundle: no entry in manifest found for "RestoreLogo"

- **A2002**

    [00:22:57.4525] <DFU Device 0x7ff59af13930>: DFU succeeded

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

- **A2018**

    [00:23:01.0064] _AMRUSBDeviceSendDeviceRequestTO_block_invoke: AMRUSBDevice error (-536854449): {

- **A2108**

    [00:23:01.0223] _AMRUSBDeviceSendDeviceRequestTO_block_invoke: AMRUSBDevice error (-536854449): {

- **A2113**

    [00:23:01.0225] _AMRUSBDeviceSendDeviceRequestTO_block_invoke: AMRUSBDevice error (-536870195): {

- **A2128**

    [00:23:01.0321] _AMRUSBDeviceSendDeviceRequestTO_block_invoke: AMRUSBDevice error (-536854449): {

- **A2146**

    [00:23:01.0430] _AMRUSBDeviceSendDeviceRequestTO_block_invoke: AMRUSBDevice error (-536854449): {

- **A2152**

    [00:23:01.0494] Failed to get URL for key: RestoreLogo

- **A2171**

    [00:23:04.4879] _AMRUSBDeviceSendDeviceRequestTO_block_invoke: AMRUSBDevice error (-536854449): {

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

- **A2302**

    [00:23:12.2228] connected to service com.apple.mobile.restored

- **A2305**

    [00:23:12.2230] unable to open device_map.txt: No such file or directory

- **A2306**

    [00:23:12.2233] board config = j152fap

- **A2307**

    [00:23:12.2237] no value returned for BootArgs

- **A2308**

    [00:23:12.2237] _copyDeviceProperty() failed for restore bootargs

- **A2309**

    [00:23:12.2241] no value returned for MarketingPartNumber

- **A2310**

    [00:23:12.2241] _copyDeviceProperty() failed for mpn

- **A2311**

    [00:23:12.2243] requested restore behavior: Erase

- **A2937**

    [00:24:45.5611] device returned success

- **A2954**

    [00:24:45.5679] <Restore Device 0x7ff59fd0a440>: Restore succeeded

- **A2955**

    [00:24:45.5680] Finished RestoreOS Restore Phase: Successful

- **A2957**

    [00:24:45.5682] Changing state from 'Restoring' to 'Success'

- **A2958**

    [00:24:45.5682] Restore was successful

- **A2959**

    [00:24:45.5698] Restore completed, status: 0

- **A2960**

    [00:24:45.5698] Elapsed time (in seconds): 112

- **A2964**

    [00:24:45.5698]  Successfully restored 

## 호스트 전원 기록

명령: `/usr/bin/pmset -g log`. 2026-12-19 00:10–00:29 구간의 Using AC/Batt 행만 추출. 이 기록은 대상 A2141의 전원 기록이 아닙니다.

```text
2026-12-19 00:11:07 +0900 Assertions          	Summary- [System: PrevIdle DeclUser kDisp] Using Batt(Charge: 71)
2026-12-19 00:12:25 +0900 Assertions          	Summary- [System: PrevIdle PrevSleep DeclUser kCPU kDisp] Using AC(Charge: 71)
2026-12-19 00:12:37 +0900 Assertions          	Summary- [System: PrevIdle DeclUser kDisp] Using Batt(Charge: 70)
2026-12-19 00:17:33 +0900 Assertions          	Summary- [System: PrevIdle PrevSleep DeclUser IntPrevDisp kCPU kDisp] Using AC(Charge: 63)
2026-12-19 00:18:14 +0900 Assertions          	Summary- [System: PrevIdle DeclUser IntPrevDisp kDisp] Using Batt(Charge: 66)
2026-12-19 00:18:15 +0900 Assertions          	Summary- [System: PrevIdle PrevSleep DeclUser IntPrevDisp kCPU kDisp] Using AC(Charge: 66)
2026-12-19 00:19:04 +0900 Assertions          	Summary- [System: PrevIdle DeclUser IntPrevDisp kDisp] Using Batt(Charge: 61)
2026-12-19 00:19:04 +0900 Assertions          	Summary- [System: PrevIdle PrevSleep DeclUser IntPrevDisp kCPU kDisp] Using AC(Charge: 61)
2026-12-19 00:19:08 +0900 Assertions          	Summary- [System: PrevIdle DeclUser IntPrevDisp kDisp] Using Batt(Charge: 61)
2026-12-19 00:19:08 +0900 Assertions          	Summary- [System: PrevIdle PrevSleep DeclUser IntPrevDisp kCPU kDisp] Using AC(Charge: 61)
2026-12-19 00:19:13 +0900 Assertions          	Summary- [System: PrevIdle DeclUser IntPrevDisp kDisp] Using Batt(Charge: 61)
2026-12-19 00:19:15 +0900 Assertions          	Summary- [System: PrevIdle PrevSleep DeclUser IntPrevDisp kCPU kDisp] Using AC(Charge: 61)
2026-12-19 00:19:16 +0900 Assertions          	Summary- [System: PrevIdle DeclUser DispWake IntPrevDisp kDisp] Using Batt(Charge: 61)
2026-12-19 00:19:16 +0900 Assertions          	Summary- [System: PrevIdle PrevSleep DeclUser DispWake IntPrevDisp kCPU kDisp] Using AC(Charge: 61)
2026-12-19 00:19:17 +0900 Assertions          	Summary- [System: PrevIdle DeclUser IntPrevDisp kDisp] Using Batt(Charge: 61)
2026-12-19 00:19:19 +0900 Assertions          	Summary- [System: PrevIdle PrevSleep DeclUser IntPrevDisp kCPU kDisp] Using AC(Charge: 61)
2026-12-19 00:19:22 +0900 Assertions          	Summary- [System: PrevIdle DeclUser IntPrevDisp kDisp] Using Batt(Charge: 61)
2026-12-19 00:19:23 +0900 Assertions          	Summary- [System: PrevIdle PrevSleep DeclUser IntPrevDisp kCPU kDisp] Using AC(Charge: 61)
2026-12-19 00:19:26 +0900 Assertions          	Summary- [System: PrevIdle DeclUser IntPrevDisp kDisp] Using Batt(Charge: 61)
2026-12-19 00:19:28 +0900 Assertions          	Summary- [System: PrevIdle PrevSleep DeclUser IntPrevDisp kCPU kDisp] Using AC(Charge: 61)
2026-12-19 00:19:29 +0900 Assertions          	Summary- [System: PrevIdle DeclUser DispWake IntPrevDisp kDisp] Using Batt(Charge: 61)
2026-12-19 00:22:18 +0900 Assertions          	Summary- [System: PrevIdle PrevSleep DeclUser IntPrevDisp kCPU kDisp] Using AC(Charge: 58)
2026-12-19 00:22:21 +0900 Assertions          	Summary- [System: PrevIdle DeclUser IntPrevDisp kDisp] Using Batt(Charge: 57)
2026-12-19 00:22:22 +0900 Assertions          	Summary- [System: PrevIdle PrevSleep DeclUser IntPrevDisp kCPU kDisp] Using AC(Charge: 57)
2026-12-19 00:22:22 +0900 Assertions          	Summary- [System: PrevIdle DeclUser DispWake IntPrevDisp kDisp] Using Batt(Charge: 57)
2026-12-19 00:22:23 +0900 Assertions          	Summary- [System: PrevIdle PrevSleep DeclUser DispWake IntPrevDisp kCPU kDisp] Using AC(Charge: 57)
2026-12-19 00:22:24 +0900 Assertions          	Summary- [System: PrevIdle DeclUser IntPrevDisp kDisp] Using Batt(Charge: 57)
2026-12-19 00:22:26 +0900 Assertions          	Summary- [System: PrevIdle PrevDisp PrevSleep DeclUser IntPrevDisp kCPU kDisp] Using AC(Charge: 57)
2026-12-19 00:22:27 +0900 Assertions          	Summary- [System: PrevIdle DeclUser DispWake IntPrevDisp kDisp] Using Batt(Charge: 57)
2026-12-19 00:22:27 +0900 Assertions          	Summary- [System: PrevIdle PrevSleep DeclUser DispWake IntPrevDisp kCPU kDisp] Using AC(Charge: 57)
2026-12-19 00:22:28 +0900 Assertions          	Summary- [System: PrevIdle DeclUser IntPrevDisp kDisp] Using Batt(Charge: 57)
2026-12-19 00:22:30 +0900 Assertions          	Summary- [System: PrevIdle PrevSleep DeclUser IntPrevDisp kCPU kDisp] Using AC(Charge: 57)
2026-12-19 00:22:31 +0900 Assertions          	Summary- [System: PrevIdle DeclUser DispWake IntPrevDisp kDisp] Using Batt(Charge: 57)
2026-12-19 00:22:34 +0900 Assertions          	Summary- [System: PrevIdle PrevSleep DeclUser IntPrevDisp kCPU kDisp] Using AC(Charge: 57)
2026-12-19 00:22:35 +0900 Assertions          	Summary- [System: PrevIdle DeclUser DispWake IntPrevDisp kDisp] Using Batt(Charge: 57)
2026-12-19 00:22:37 +0900 Assertions          	Summary- [System: PrevIdle PrevDisp PrevSleep DeclUser IntPrevDisp kCPU kDisp] Using AC(Charge: 57)
2026-12-19 00:22:39 +0900 Assertions          	Summary- [System: PrevIdle DeclUser IntPrevDisp kDisp] Using Batt(Charge: 57)
2026-12-19 00:29:33 +0900 Assertions          	Summary- [System: PrevIdle PrevSleep DeclUser IntPrevDisp kCPU kDisp] Using AC(Charge: 54)
```

## 로컬 Apple SDK 오류 상수

- [IOReturn.h:115](/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/System/Library/Frameworks/IOKit.framework/Versions/A/Headers/IOReturn.h:115)

    #define kIOReturnNotOpen         iokit_common_err(0x2cd) // device not open

- [USB.h:390](/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk/System/Library/Frameworks/IOKit.framework/Versions/A/Headers/usb/USB.h:390)

    #define kIOUSBPipeStalled                                   iokit_usb_err(0x4f)     // 0xe000404f  Pipe has stalled, error needs to be cleared

## 시계 경고

기존 통합 로그 수집기는 다음 메시지를 남겼습니다. 시간 차이를 근거로 단독 인과관계를 확정하지 않았습니다.

```text
Wall Clock adjustment detected - results might be strange while using --end
```
