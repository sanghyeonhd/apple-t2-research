# checkm9 0.1.0 진단 보고서

생성 시각: 2026-12-19T00:45:52.102614+00:00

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

로그 수집: complete · 관련 기록: 0 · 저장 기록: 0

- 선택한 범위에서 관련 기록을 찾지 못했습니다. 복구가 없었다는 의미는 아닙니다.

|수집원|상태|상세|
|---|---|---|
|system_profiler|ok|2026-12-19 09:45:49.042 system_profiler[94030:852915] SPUSBDevice: IOCreatePlugInInterfaceForService failed 0xe00002be 2026-12-19 09:45:49.043 system_profiler[94030:852915] SPUSBDevice: IOCreatePlugInInterfaceForService failed 0xe00002be 2026-12-19 09:45:49.044 system_profiler[94030:852915] SPUSBDevice: IOCreatePlugInInterfaceForService failed 0xe00002be 2026-12-19 09:45:49.044 system_profiler[94030:852915] SPUSBDevice: IOCreatePlugInInterfaceForService failed 0xe00002be 2026-12-19 09:45:49.045 |
|ioreg|ok||
|macOS unified log|ok|Wall Clock adjustment detected - results might be strange while using --end |

최근 기록 최대 100개입니다. 전체 보관 범위는 report.json에서 확인하세요.

|시각|분류|프로세스|메시지|
|---|---|---|---|

원본 로그·장치 일련번호는 저장하지 않습니다. 자유 형식 메시지의 자동 마스킹에는 한계가 있으므로 외부 공유 전 내용을 확인하세요.

[Apple 공식 Mac 펌웨어 복구 안내](https://support.apple.com/ko-kr/108900) · [USB ID 참고](https://usb-ids.gowdy.us/read/UD/05ac)
