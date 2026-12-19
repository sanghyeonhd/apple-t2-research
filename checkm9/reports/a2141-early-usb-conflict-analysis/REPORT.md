# 00:14:42 USB 접근 충돌 3건과 직후 연결 소실

**ChatGPT와 Chrome의 독점 점유가 다른 프로세스의 USB 열기를 막은 것은 확인됐다. 특히 Chrome은 Apple usbmuxd의 해당 열기 호출을 막았다. 그러나 이 점유가 약 284ms 뒤 USB 연결 소실을 일으켰다는 증거는 확보되지 않았다.**

이번에는 USB 키워드만 선별한 기록 외에 00:14:35–00:14:50의 커널 전체 413건과 관련 Apple 서비스 185건을 대조했다. 호스트 전원은 00:12:20–00:14:50의 관련 기록 8건을 확인했다. 모두 수집 완료·파싱 오류 0·잘림 없음이다. 원래 충돌 3건은 새 조회 결과와 시각·원문이 일치한다.

**대상 사건의 성격**

이 순간 장치는 `Apple T2 Controller`로 인식됐으며, Apple 서비스는 연결 해제 때 `BootedOS mode`라고 분류했다. 이는 00:22 이후의 DFU 펌웨어 복원보다 앞선 장치 탐색 구간이다. 이 BootedOS 표시는 대상 macOS의 설치나 로그인 완료를 증명하지 않는다. 고유 식별자가 가려져 있어 이 초기 T2와 이후 A2141의 동일성은 사용자 확인·작업 흐름 외에 독립적으로 확증할 수 없다. [K0104](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/SOURCE_EXCERPTS.md:7), [S0181](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/SOURCE_EXCERPTS.md:157)

**시간순 대조 — 2026년 12월 19일 KST(+09:00)**

| 시각 | 기록 | 확인되는 의미 |
|---|---|---|
| 00:14:41.863663 | HS03@14300000에서 T2 장치 열거 완료 | 연결 객체가 관찰됨. [K0104](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/SOURCE_EXCERPTS.md:7) |
| 00:14:41.878046 | AppleUSBHostCompositeDevice가 구성 1 선택 | 이 기록의 실행 주체는 Chrome·ChatGPT가 아님. [K0113](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/SOURCE_EXCERPTS.md:11) |
| 00:14:42.141773 | ChatGPT(PID 1839)가 점유, Chrome 열기 실패 | X01: ChatGPT의 점유 때문에 이 Chrome 호출이 거절됨. [K0164](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/SOURCE_EXCERPTS.md:15) |
| 00:14:42.143488 | Chrome(PID 15648)이 점유, ChatGPT 열기 실패 | X02: 약 1.715ms 뒤 관찰에서는 점유자가 달라짐. [K0165](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/SOURCE_EXCERPTS.md:19) |
| 00:14:42.146889 | Chrome 점유, usbmuxd 열기 실패 | X03: Apple 서비스의 열기가 점유 때문에 거절됨. [K0166](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/SOURCE_EXCERPTS.md:23) |
| 00:14:42.147152 | usbmuxd 자체의 kIOReturnExclusiveAccess | 커널 관찰과 대응하는 서비스 오류. [S0004](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/SOURCE_EXCERPTS.md:69) |
| 00:14:42.151840 | usbmuxd의 device connected | 내부 등록·연결 이벤트. 성공한 독점 open 기록과 동일하게 해석하지 않음. [S0005](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/SOURCE_EXCERPTS.md:73) |
| 00:14:42.166738–.177362 | 일반 기기 서비스 연결 거절, DisconnectedError | usbmuxd뿐 아니라 MobileDeviceUpdater·AMPDeviceDiscoveryAgent에서도 서비스 접속 실패. 원인 자체가 독점 점유라는 근거는 없음. [S0008](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/SOURCE_EXCERPTS.md:77), [S0011](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/SOURCE_EXCERPTS.md:81), [S0013](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/SOURCE_EXCERPTS.md:85), [S0025](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/SOURCE_EXCERPTS.md:101), [S0028](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/SOURCE_EXCERPTS.md:105) |
| 00:14:42.290574 | 복원용 원격 서비스 조회 실패 | 서비스 접근 계층의 실패 기록. [S0120](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/SOURCE_EXCERPTS.md:109) |
| 00:14:42.315737 | 지원되고 복원 가능한 기기 판정, 계속 진행 | 앞선 조회 실패만으로 작업을 종료하지 않았음. [S0163](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/SOURCE_EXCERPTS.md:117) |
| **00:14:42.430712** | **커널: hardware connection lost** | **포트의 USB 링크 소실 기록. 원인을 일으킨 앱 PID는 없음.** [K0186](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/SOURCE_EXCERPTS.md:27) |
| 00:14:42.432825 / .433154 | 두 USB 전송이 transaction error로 완료 | 커널 소실 기록보다 약 2.1ms / 2.4ms 뒤. [K0187](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/SOURCE_EXCERPTS.md:31), [K0188](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/SOURCE_EXCERPTS.md:35) |
| 00:14:42.433166 | USB 파이프에서 대기 요청 3개 중단 | 소실 뒤 정리 흐름과 부합. [K0189](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/SOURCE_EXCERPTS.md:39) |
| 00:14:42.435897 | MobileDeviceUpdater의 XPC 연결 취소 | 커널 소실 약 5.2ms 뒤의 Apple 프로세스 동작. Chrome·ChatGPT의 선행 USB 단절 요청이 아님. [S0179](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/SOURCE_EXCERPTS.md:149) |
| 00:14:42.436669 | BootedOS mode device disconnected | 서비스 계층의 후속 연결 해제 통보. [S0181](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/SOURCE_EXCERPTS.md:157) |

전체 연결 객체는 열거 완료부터 커널 연결 소실 기록까지 약 567ms 동안 관찰됐다. usbmuxd 열기 거절부터 커널 연결 소실까지는 약 284ms다. 이것은 로그 시각 사이 간격이며 연속 점유 시간, 실제 전기적 접점 소실 시각, 점유가 유발한 지연을 측정한 값이 아니다.

**입증된 영향과 입증되지 않은 영향**

| 질문 | 판정 | 근거 |
|---|---|---|
| ChatGPT가 Chrome 접근을 막았는가? | 확인 | X01에서 점유자 ChatGPT와 실패 요청자 Chrome이 명시됨 |
| Chrome이 ChatGPT와 Apple 서비스 접근을 막았는가? | 확인 | X02·X03 및 usbmuxd의 ExclusiveAccess 기록이 대응 |
| ChatGPT에서 Chrome으로 점유 관찰이 바뀌었는가? | 확인 | 1.715ms 간격의 두 관찰에서 소유자가 다름. 자발적 해제·재취득·강제 취득 중 경위는 미확인 |
| Chrome이 단절 시각까지 계속 점유했는가? | 미확인 | 마지막 점유 관찰 이후 성공 open/close 전체 이력 없음 |
| 앱이 reset·재열거·분리를 요청했는가? | 보존 기록에서 확인 못 함 | 15초 커널 전체 조회에 해당 요청자·호출 흔적 없음. 미기록 실행까지 배제하는 증거는 아님 |
| 점유 때문에 서비스 연결이 거절됐는가? | 인과관계 미확인 | ExclusiveAccess와 서비스 연결 거절은 별도 오류. 공유 호출 식별자나 직접 원인 설명 없음 |
| 점유 때문에 USB 링크가 끊겼는가? | 인과관계 미확인 | 커널의 사유는 hardware connection lost이며 앱 호출과 연결하는 기록이 없음 |

00:23:09 사건에는 usbmuxd의 명시적 재시도와 뒤이은 제어 접근이 있었지만, 이번 00:14:42 구간에서는 그런 성공한 독점 open 이력을 확인하지 못했다. `device connected`만으로 “usbmuxd가 독점 소유권을 되찾았다”거나 “Chrome이 해제했다”고 결론 내리지 않았다.

**오류 메시지의 순서가 중요한 이유**

서비스는 00:14:42.168769에 이미 `kAMDDeviceDisconnectedError`를 반환했다. 이는 커널의 링크 소실 기록보다 약 262ms 빠르지만, 서비스 수준 오류의 반환 시각을 물리 단절 시각으로 그대로 사용할 수 없다. 연결 거절과 기기 추적 상태 등 여러 계층의 관찰이 섞여 있기 때문이다. [S0013](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/SOURCE_EXCERPTS.md:85), [K0186](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/SOURCE_EXCERPTS.md:27)

반대로 USB 전송 오류 2건, 대기 요청 3개의 중단, MobileDeviceUpdater의 XPC 취소는 모두 커널 링크 소실 기록 뒤에 나타난다. 따라서 이들을 “Chrome이 먼저 통신을 취소해 선을 끊었다”는 근거로 사용하는 것은 부정확하다. 현재 순서는 링크 소실 뒤 진행 중 통신과 서비스가 정리되는 흐름에 더 부합한다. 다만 비동기 로그와 기존 시계 보정 경고가 있어 시간 순서만으로 모든 내부 인과관계를 증명할 수는 없다.

`Can't handle disconnect with invalid ecid`, 기기 매핑 조회 실패도 연결 해제 콜백 뒤에 기록됐다. 이 문구로 기기 식별자가 변조됐다거나 하드웨어가 손상됐다고 판단하지 않았다. [S0169](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/SOURCE_EXCERPTS.md:125), [S0170](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/SOURCE_EXCERPTS.md:129), [S0174](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/SOURCE_EXCERPTS.md:133), [S0175](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/SOURCE_EXCERPTS.md:137), [S0176](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/SOURCE_EXCERPTS.md:141)

**전원 및 다른 포트 관찰**

호스트는 00:12:37에 배터리 전원으로 전환됐고, 사건 약 5초 전인 00:14:37에는 배터리 68%·Batt로 기록됐다. 이 구간에 새 AC/Batt 전환은 없다. 따라서 이 로그는 호스트 전원 소스가 바뀌는 순간 USB가 끊겼다는 설명을 뒷받침하지 않는다. 대상 T2 장치의 자체 전원이나 VBUS 전압은 측정되지 않았다. [P0004](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/SOURCE_EXCERPTS.md:187), [P0007](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/SOURCE_EXCERPTS.md:195)

약 2.85초 뒤 다른 USB 경로 HS04@14400000에 같은 표시 이름·VID/PID의 T2가 나타났다가 약 202ms 만에 다시 사라졌다. 고유 식별자 대조가 없어 같은 물리 기기를 다른 포트로 옮겼는지 확인할 수 없다. 이 사건을 케이블 이동의 증거나 앱을 끈 대조 실험으로 취급하지 않았다. 당시 NoResources 메시지는 그 두 번째 소실 이후에 기록돼, 원인으로 단정하지 않았다. [K0280](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/SOURCE_EXCERPTS.md:47), [K0315](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/SOURCE_EXCERPTS.md:55), [S0183](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/SOURCE_EXCERPTS.md:165), [S0184](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/SOURCE_EXCERPTS.md:169)

**현재 증거로 가능한 결론**

- Chrome·ChatGPT가 짧은 장치 탐색 구간에서 서로의 열기를 방해했고, Chrome은 Apple USB 서비스의 열기도 막았다. 이는 확인된 소프트웨어 접근 충돌이다.
- 링크 소실의 직접 원인은 미확인이다. 앱에 의한 리셋·분리, 케이블 접촉, 대상 장치의 재시작·전원 변화 중 하나를 확정할 자료는 없다.
- 이미 존재하는 로그를 더 세분화해도 기록되지 않은 점유 해제나 단절 요청자를 복원할 수는 없다. 인과관계를 더 확인하려면 향후 정상 진단에서 앱별 성공 open/close·제어 요청 기록과 호스트·대상 연결 상태를 함께 수집하고, 다른 조건을 유지한 비교 관찰이 필요하다.

이번 분석은 기존 로그 읽기와 문서 생성만 수행했다. 앱 종료, USB 요청 전송, 재설정, 복원 재시도, 로깅 설정 변경은 하지 않았다.

[선별 근거](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/SOURCE_EXCERPTS.md) · [시간 대조 JSON](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/analysis.json) · [수집 명령·출처](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-early-usb-conflict-analysis/PROVENANCE.json)
