# USB 전송 오류 2건과 MobileDeviceUpdater 취소 분석

**추가 기록은 두 USB 전송 오류와 MobileDeviceUpdater의 XPC 취소가 장치 연결 소실에 따른 후속 처리였다는 해석을 강화한다.** 같은 T2 장치 아래의 USB 네트워크 인터페이스 en16도 종료됐고, remoted는 `link terminated` 이벤트를 받은 뒤 장치 상태를 `useable`에서 `detached`로 변경하고 연결을 취소했다. 단순한 메시지 시각 비교에 더해, 해당 상태 전환을 직접 확인했다. [N0001](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md:59), [R0165](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md:127), [R0166](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md:131), [R0168](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md:139)

원인 추적 범위는 USB 장치·링크가 사라진 최초 사건으로 좁혀진다. 다만 케이블·포트 접촉, 대상 전원·재시작, 호스트 컨트롤러의 미기록 동작 중 무엇이 최초 사건을 만들었는지는 여전히 미확인이다. 이번 자료로 특정 하드웨어의 고장이나 Chrome·ChatGPT의 단절 요청을 확정할 수 없다.

**이번 추가 조사**

2026년 12월 19일 00:14:41–00:14:44 KST의 USB 완료 상세 42건, remoted 195건, en16 관련 네트워크 관리 기록 8건을 읽었다. 모두 시간 초과·잘림·파싱 오류 없이 수집됐다. 앞서 읽은 커널·Apple 서비스 기록과 같은 메시지임을 대조했다. 로그의 추가 메타데이터와 로컬 Apple SDK 정의도 확인했다.

**두 USB 전송 오류의 정확한 의미**

| 항목 | 첫 번째 완료 기록 | 두 번째 완료 기록 |
|---|---|---|
| 시각 | 00:14:42.432825 | 00:14:42.433154 |
| USB 장치 경로 | Apple T2 Controller@14300000 | 동일 |
| 엔드포인트 주소 | 0x81 | 0x83 |
| 주소에서 확인되는 방향 | 장치 → 호스트(IN), 번호 1 | 장치 → 호스트(IN), 번호 3 |
| 상태 | 0xe00002ed, kIOReturnNotResponding | 동일 |
| 해당 완료 기록의 전송량 | 0 bytes | 0 bytes |
| 커널 링크 소실 기록 이후 간격 | 약 2.113ms | 약 2.442ms |
| 근거 | [D0027](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md:19) | [D0028](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md:25) |

로컬 SDK에서 `0xe00002ed`는 장치 응답 없음에 해당한다. 이 코드는 이전 분석의 `NotOpen`이나 `PipeStalled`와 다르고, 전원 부족·CRC 오류를 특정하는 값도 아니다. 따라서 이 숫자만으로 전원 차단·케이블 불량·앱 점유를 원인으로 지목할 수 없다. 엔드포인트 주소의 방향·번호는 SDK 비트 정의로 확인했다.

주소만으로 전송 유형이 bulk인지 interrupt인지, 어느 인터페이스·앱이 요청했는지까지는 알 수 없다. 당시 장치 아래에 USB Multiplexor 및 NCM 인터페이스가 있었지만, 이 자료에는 엔드포인트별 디스크립터 연결 정보가 없다. **0x81을 usbmuxd, 0x83을 NCM이라고 임의로 대응시키지 않았다.**

추가 메타데이터에서 두 오류와 뒤의 요청 중단은 같은 커널 스레드에 기록됐고, activityIdentifier·parentActivityIdentifier는 모두 0이었다. 두 완료 기록의 traceID도 같다. 이를 원래 요청을 제출한 앱이나 서로 다른 요청 ID로 사용할 수는 없다. 현재 자료에서 요청 제출 프로세스와 전체 요청 이력을 복원할 수 없다. [D0027](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md:19), [D0028](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md:25), [D0029](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md:31)

**대기 요청 3개 중단과의 관계**

00:14:42.433166에 엔드포인트 0x83에서 `aborting 3 requests`가 기록됐다. 이는 파이프의 대기 요청 수다. 완료 오류 2건과 어떤 요청이 겹치는지는 요청별 식별 정보가 없어 알 수 없다. 따라서 이를 합쳐 5번의 독립된 USB 장애나 5차례 케이블 단절로 세지 않는다. 세 기록 모두 포트의 링크 소실 기록 이후에 나와, 연결 종료에 따른 완료 통보·큐 정리 흐름에 부합한다. [D0029](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md:31)

**새로 확인한 연결 종료의 전파 순서**

기준 시각은 커널의 00:14:42.430712 `hardware connection lost`다. 아래 간격은 로그 관찰 차이이며 각 동작의 실행 시간이나 원인 기여 시간을 측정한 값이 아니다.

| 기준 이후 | 기록 | 해석 |
|---:|---|---|
| 0ms | USB 포트가 T2 연결 소실 기록 | 현재 확보한 가장 앞선 USB 포트 종료 기록. [D0026](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md:15) |
| +2.113 / +2.442ms | 엔드포인트 0x81·0x83 오류 완료 | 두 수신 요청의 실패 결과. [D0027](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md:19), [D0028](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md:25) |
| +2.454ms | 엔드포인트 0x83 대기 요청 3개 중단 | 파이프 정리. [D0029](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md:31) |
| +4.221ms | AppleUSBNCMData의 linkStatus 0 | USB 네트워크 링크가 내려감. [D0034](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md:37) |
| +4.394 / +4.407ms | remoted가 link inactive / link terminated 수신 | 장치 연결 수명 주기 이벤트를 직접 수신. [R0163](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md:119), [R0165](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md:127) |
| +4.408ms | remoted: useable → detached | 같은 장치 경로의 상태가 분리로 바뀜. [R0166](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md:131) |
| +4.453ms | remoted: Connection Canceled | 상태 전환 직후 연결 취소. [R0168](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md:139) |
| +4.579ms | remoted의 XPC 취소 | 관련 연결 객체 정리. [R0172](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md:143) |
| +4.900ms | MobileDeviceUpdater의 XPC interrupted | 앞서 활성화된 같은 앱 내 객체에서 오류 통지. [S0003](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md:177), [S0177](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md:181) |
| +5.185ms | MobileDeviceUpdater의 XPC 취소 | 원래 질문의 취소 기록. [S0179](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md:189) |
| +5.957ms | BootedOS mode device disconnected | 상위 서비스의 연결 해제 통보. [S0181](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md:197) |

configd가 기록한 en16의 경로는 `HS03@14300000/Apple T2 Controller@14300000/NCM Data@2` 아래였다. 따라서 en16 종료가 우연히 같은 시각 발생한 별도 Wi-Fi 문제인 것으로 취급하지 않았다. 커널뿐 아니라 configd도 링크 비활성화와 인터페이스 분리를 확인한다. [N0001](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md:59), [N0005](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md:69), [N0006](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md:73), [N0007](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md:77)

remoted가 명시적으로 `link terminated`를 받은 뒤 `detached`로 상태를 바꾼 점은 후속 정리라는 해석을 강화한다. 다만 각 프로세스 사이에 공유된 요청 ID가 없어 remoted의 특정 XPC 객체와 MobileDeviceUpdater 객체를 호출 단위로 완전히 연결한 것은 아니다. 기존 시계 보정 경고와 비동기 로깅 특성도 고려했다.

**MobileDeviceUpdater가 무엇을 취소했는가**

취소한 주체는 당시 PID 645의 MobileDeviceUpdater다. 해당 프로세스 안에서 같은 XPC 객체가 00:14:42.123100에 활성화되고 .435612에 interruption을 받은 뒤 .435897에 취소됐다. 근거 파일에서는 동일한 객체 주소를 `updater-xpc-1`로 표시했다. [S0003](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md:177), [S0177](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md:181), [S0179](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md:189)

이 문구는 XPC 연결 객체의 취소다. Apple 문서는 이 API가 비동기적으로 연결과 미처리 메시지를 정리한다고 설명한다. USB 포트 분리나 펌웨어 리셋을 직접 실행했다는 기록으로 해석하지 않았다. [Apple xpc_connection_cancel 문서](https://developer.apple.com/documentation/xpc/xpc_connection_cancel%28_%3A%29)

이 구간의 remoted는 PID 146으로 상태 전환과 정리 로그를 계속 남겼고, 동일 조회에서 ReportCrash 메시지는 0건이었다. 로컬 remoted 프로세스가 충돌했다는 증거는 확보되지 않았다. XPC interruption 문구만으로 로컬 데몬의 충돌을 확정하지 않는다. 이 좁은 조회 범위의 기록 부재가 모든 프로세스·대상 장치의 재시작을 배제하는 것은 아니다.

**원인을 좁히는 추가 단서**

1. **단절 전 통신은 실제로 성립했다.** remoted는 00:14:42.225142에 handshake complete를 기록했다. 종료 통계는 약 0.307초 동안 수신 2,173바이트·송신 2,049바이트, 패킷 7/4개를 보고했다. 따라서 두 완료 오류의 0 bytes는 전체 USB 연결에서 데이터가 한 번도 오가지 않았다는 뜻이 아니다. [R0057](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md:111), [R0178](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md:151)
2. 이 짧은 TCP 연결 통계의 재전송·순서 뒤바뀜은 0이었다. 이는 해당 TCP 관찰의 결과이며 USB 하위 계층 재시도나 간헐적인 케이블 문제를 배제하지 않는다. C3·C4가 같은 통계를 반복 보고해 두 값을 합산하지 않았다. [R0178](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md:151), [R0185](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md:161)
3. `No listener for <private>` 안내 11건이 00:14:42.126582–.126619에 나타났다. 이는 최초 독점 점유 충돌 관찰보다 앞선다. 모든 서비스 탐색 오류를 이후 Chrome·ChatGPT 점유의 결과로 묶을 수 없다. 어떤 서비스인지는 비공개 처리돼 식별하지 못했다. [R0022](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md:95), [R0032](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md:99)
4. 장치 전체의 USB 경로와 그 아래 NCM 네트워크 인터페이스가 함께 종료됐다. 두 USB 완료 오류·개별 XPC 객체의 취소에서 최초 원인을 찾기보다, **부모 USB 장치가 사라진 이유**를 추적해야 한다는 근거가 강해졌다. 이는 물리 케이블 고장만을 확정하는 판정은 아니다.

**최종 판정과 남은 한계**

| 후보 설명 | 이번 자료의 판단 |
|---|---|
| 두 USB 완료 오류가 먼저 발생해 단절을 유발 | 확보한 순서에서는 포트 소실 후의 완료 결과다. 선행 원인으로 볼 근거 부족 |
| MobileDeviceUpdater의 XPC 취소가 USB를 먼저 끊음 | remoted의 링크 종료 수신·분리 상태 전환과 앱 취소가 모두 포트 소실 이후. 후속 정리라는 해석이 더 강함 |
| 앱 독점 접근 충돌이 모든 통신을 막음 | 특정 열기 실패는 있었지만 NCM 경로의 연결·데이터 교환도 성립. 전체 통신 불능으로 확장할 수 없음 |
| 케이블·포트 접촉, 대상 전원·재시작, 호스트 제어 경로 | 장치 소실과 양립하지만 이 자료만으로 서로 구분하지 못함 |

최초 단절의 원인을 확정하려면 그 순간의 포트 전기적 상태, 대상의 재시작·전원 기록, USB 제어 요청의 제출자 정보가 추가로 필요하다. 현재 보존 로그에는 이 구분에 필요한 직접 증거가 없다. 이번 작업은 로그 읽기·주소 마스킹·보고서 생성만 수행했으며 장치 요청, 앱 종료, 복원, 펌웨어 변경은 실행하지 않았다.

[선별 근거](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/SOURCE_EXCERPTS.md) · [분석 JSON](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/analysis.json) · [수집 명령·출처](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-teardown-analysis/PROVENANCE.json)
