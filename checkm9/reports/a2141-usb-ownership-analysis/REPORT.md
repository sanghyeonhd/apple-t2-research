# A2141 USB 독점 접근 충돌과 복원 영향

**기존 9건에서 해당 순간의 점유자와 접근이 거절된 요청자를 모두 확인했다. 이 중 ChatGPT 점유 때문에 Apple usbmuxd의 USB 열기가 실패한 1건은 서비스 자체의 자동 재시도 로그로도 확인됐다.** 약 225ms 뒤 usbmuxd의 장치 구성 설정, 약 509ms 뒤 장치 연결, 약 517ms 뒤 RestoreOS 연결이 이어졌다. 최종 복원은 status 0으로 성공했다. [N0219](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:99), [M018](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:169), [N0220](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:103), [M019](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:173), [A2192](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:239), [A2959](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:251)

특정 USB 열기 호출이 일시적으로 막힌 영향은 확인된다. 복원 실패나 물리적인 USB 연결 소실을 일으켰다는 인과관계는 확인되지 않는다. 성공한 모든 open/close 기록은 확보되지 않아 **정확한 점유 시작·해제 시각이나 연속 점유 시간은 알 수 없다.** 위 시간 간격도 관찰 사이의 차이이며 충돌만으로 발생한 지연 시간이 아니다.

조회 시작을 00:14:30으로 넓히면서 DFU 진입 전 충돌 3건을 추가 발견했다. 기존 9건은 00:17:00 이후 조회 결과였으며, 이번 확대 범위에서는 총 12건이다. 기존 9건과 추가 3건을 구분했다.

**읽는 방법**

`ChatGPT ... failed to open ... already opened ... Google Chrome`은 Chrome이 점유하고 있어 ChatGPT의 열기 요청이 거절됐다는 뜻이다. 이 시각은 점유를 관찰한 시각이며 소유권을 취득한 시각이 아니다. PID도 당시 기록의 프로세스 번호이며 현재 같은 PID를 과거 소유자로 간주하지 않았다.

장치가 DFU·Recovery·T2로 다시 인식될 때 USB 장치 번호가 바뀐다. 같은 포트에서 다시 나타났다고 이전 연결 객체의 점유가 그대로 이어졌다고 볼 수 없다. Apple IOUSBHost 문서도 이미 독점적으로 열린 장치나 인터페이스에 대한 초기화가 실패할 수 있다고 설명한다. 이 API 접근 충돌과 전기적인 링크 소실을 구분했다. [Apple IOUSBHostObject 문서](https://developer.apple.com/documentation/iousbhost/iousbhostobject/initwithioservice%3Aoptions%3Aqueue%3Aerror%3Ainteresthandler%3A)

**기존 9건: 당시 점유자와 실패한 요청자**

모든 시각은 2026년 12월 19일 KST(+09:00), USB 위치는 14300000이다. 복원 대상 A2141 귀속은 당시 사용자 확인과 단계 연속성에 근거하며 고유 식별자는 가려져 있다.

| ID | 시각 | 모드 | 당시 점유자 (PID) | 열기에 실패한 요청자 | 근거 |
|---|---|---|---|---|---|
| C01 | 00:22:00.647033 | DFU | Google Chrome (15648) | ChatGPT | [N0171](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:59) |
| C02 | 00:23:00.980437 | Recovery | Google Chrome (15648) | ChatGPT | [N0199](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:71) |
| C03 | 00:23:00.980800 | Recovery | Google Chrome (15648) | ChatGPT | [N0200](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:75) |
| C04 | 00:23:09.661101 | T2 | Google Chrome (15648) | ChatGPT | [N0217](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:91) |
| C05 | 00:23:09.661539 | T2 | ChatGPT (1839) | Google Chrome | [N0218](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:95) |
| C06 | 00:23:09.661674 | T2 | ChatGPT (1839) | usbmuxd | [N0219](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:99) |
| C07 | 00:24:53.949897 | T2 | ChatGPT (1839) | Google Chrome | [N0286](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:115) |
| C08 | 00:24:54.018468 | T2 | usbmuxd (172) | Google Chrome | [N0289](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:123) |
| C09 | 00:24:54.018515 | T2 | usbmuxd (172) | ChatGPT | [N0290](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:127) |

점유자로 기록된 메시지는 Chrome 4건, ChatGPT 3건, usbmuxd 2건이다. 실패한 요청자는 ChatGPT 5건, Chrome 3건, usbmuxd 1건이다. 이는 메시지 수이며 점유 횟수나 지속 시간의 순위가 아니다.

**프로세스별 확인 범위**

| 프로세스 | 직접 확인한 점유 시점 | 추가로 확인한 활동 | 미확인 사항 |
|---|---|---|---|
| Chrome, PID 15648 | 00:22:00.647033; 00:23:00.980437/.980800; 00:23:09.661101 | DFU·Recovery·새 T2 연결에서 각각 점유자로 관찰 | 관찰 사이의 연속 점유 여부, 탭·확장 기능 |
| ChatGPT, PID 1839 | 00:23:09.661539/.661674; 00:24:53.949897 | Chrome과 usbmuxd의 열기를 막은 점유자로 관찰 | 취득·해제 시각, 앱 내부 기능 |
| usbmuxd, PID 172 | 00:24:54.018468/.018515 | 00:23:09.886296에 구성 설정; 00:24:54.013443/.018570에도 구성 설정 | 00:23:09의 정확한 독점 취득 시각과 연속 점유 길이 |
| AMPDevicesAgent | 이 9건에서 독점 소유자로 표시되지 않음 | 00:23:01.033155 인터페이스 설정 요청의 발신자로 커널에 표시 | 해당 요청만으로 모든 장치·인터페이스 소유권을 재구성할 수 없음 |

usbmuxd의 구성 설정 기록은 그 순간 제어 접근이 진행됐다는 증거다. 독점 소유자 이름이 명시된 오류 메시지와는 증거 형식을 구분했다. Chrome·ChatGPT 앱 자체의 USB 관련 보존 메시지는 이번 조회에서 0건이었지만 커널이 두 프로세스의 접근을 직접 기록했다. 어떤 탭·확장·앱 기능이 수행했는지는 식별되지 않았다.

**00:23:09: Apple 서비스에 대한 직접적인 영향**

| 시각 | 관찰 | 해석 |
|---|---|---|
| 00:23:09.653962 | T2가 USB 장치 번호 14로 열거됨 | 새로운 연결 상태. [N0208](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:87) |
| 00:23:09.661101 | Chrome 점유, ChatGPT 실패 | Chrome 점유 관찰. [N0217](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:91) |
| 00:23:09.661539 | ChatGPT 점유, Chrome 실패 | 약 0.438ms 뒤 관찰에서는 점유자가 다름. 연속 소유 시간은 아님. [N0218](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:95) |
| 00:23:09.661674 | ChatGPT 점유, usbmuxd 실패 | Apple 서비스의 열기 호출이 실제 거절됨. [N0219](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:99) |
| 00:23:09.661713 | usbmuxd가 ExclusiveAccess 및 retrying 기록 | 자동 재시도 확인. retries left: 10은 남은 횟수이며 실제 실패 10회가 아님. [M018](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:169) |
| 00:23:09.886296 | usbmuxd가 configuration 1 설정 | 실패 기록 약 225ms 뒤 제어 작업 진행. [N0220](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:103) |
| 00:23:10.170999 | usbmuxd의 device connected | 실패 기록 약 509ms 뒤 연결 관찰. [M019](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:173) |
| 00:23:10.1791 | 업데이터 RestoreOS 연결, 복원 계속 | 실패 기록 약 517ms 뒤 다음 단계 연결. [A2192](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:239), [A2194](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:243) |
| 00:24:45.5698 | Restore completed, status: 0 | 최종 복원 성공. [A2959](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:251) |

이 구간은 독점 접근 때문에 실패하고 재시도했다는 직접 기록이 있다. 다만 경합 없는 비교 실행과 완전한 open/close 이력이 없어 225ms·509ms·517ms 중 얼마가 충돌 때문인지는 측정할 수 없다. 기존 통합 로그의 시계 보정 경고도 고려해 미세한 시간 차이만으로 인과관계를 확정하지 않았다.

**00:24:53–00:24:54: 복원 완료 뒤 경합**

복원 성공 약 8초 뒤 T2가 다시 인식됐다. 00:24:53.949897에는 ChatGPT가 점유해 Chrome이 실패했고, 이후 usbmuxd의 구성 설정이 기록됐다. 00:24:54.018468/.018515에는 usbmuxd가 점유해 Chrome과 ChatGPT가 실패했다. 점유자 관찰 사이 약 68.6ms는 ChatGPT의 총 점유 시간이 아니다. [N0254](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:111), [N0286](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:115), [N0287](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:119), [N0289](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:123), [N0290](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:127), [N0291](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:131)

뒤이어 usbmuxd의 일반 장치 서비스 연결 거절도 있었지만 이미 완료된 펌웨어 복원을 실패로 바꾸는 결과는 아니다. 독점 열기 실패, 서비스 연결 거절, 실제 링크 소실은 서로 다른 관찰로 남겼다. [M027](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:193), [M032](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:197), [M034](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:205)

**추가 발견한 DFU 이전 3건**

당시 T2가 이후 A2141과 같은 물리 기기인지는 마스킹된 자료만으로 독립 확인할 수 없다. 이 3건을 기존 9건과 별도로 보존했다.

| ID | 시각 | 당시 점유자 | 열기에 실패한 요청자 | 근거 |
|---|---|---|---|---|
| X01 | 00:14:42.141773 | ChatGPT | Google Chrome | [N0032](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:15) |
| X02 | 00:14:42.143488 | Google Chrome | ChatGPT | [N0033](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:19) |
| X03 | 00:14:42.146889 | Google Chrome | usbmuxd | [N0034](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:23) |

00:14:42.147152에는 usbmuxd 자체에도 Chrome 점유와 대응하는 독점 접근 실패가 기록됐다. 이후 장치 등록과 일반 서비스 연결 거절이 있었고 약 284ms 뒤 커널이 링크 소실을 감지했다. 접근 실패가 먼저 있었다는 사실은 확인되지만 경합이 물리 연결을 끊었다는 기록은 없다. [M000](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:137), [M001](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:141), [M007](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:145), [N0035](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:27)

이전 분석에서 확인된 최초 충돌 시각은 00:22:00이었지만 이는 조회 시작이 00:17:00이었던 범위의 결과다. 이번에 앞선 3건을 보완했다. 초기 T2 연결 객체는 00:14:42에 종료됐고 DFU는 00:15:51에 새로 인식됐다. 앞선 앱 점유가 00:18:39 DFU 단절까지 계속됐다고 연결할 근거는 없다. [N0035](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:27), [N0111](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:39), [N0129](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:43)

**오류·연결 소실에 대한 판정**

| 사건 | 대조 결과 | 결론 |
|---|---|---|
| usbmuxd의 USB 열기 | 기존 9건 중 1건, 확대 범위에서는 2건이 서비스 자체 기록과 대응 | 독점 점유가 해당 열기를 실제 막은 영향 확인 |
| 조회 STALL 5건 | 직전 Chrome 소유자 관찰은 있지만 요청과 연결할 공유 호출 ID가 없고 오류 종류도 다름 | 경합이 STALL의 원인인지 미확인 |
| 인터페이스 NotOpen 1건 | 발신자는 AMPDevicesAgent, 업데이터는 expected/nonfatal 명시 | Chrome·ChatGPT 점유가 직접 원인이라는 근거 없음. [N0203](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:79), [A2113](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:219), [A2116](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:223) |
| 00:18:39 DFU 소실 | 해당 순간의 소유자·강제 리셋 요청 기록 미확보 | 앱 점유·케이블·전원 중 원인 확정 불가 |
| 00:22:00 짧은 DFU 소실 | 소실 및 재인식 뒤 00:22:00.647에 충돌 기록 | 이 충돌 메시지가 앞선 단절을 유발했다고 증명하지 못함. 이전 점유 상태도 미확인. [N0150](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:51), [N0153](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:55), [N0171](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:59) |
| 00:22:57 DFU 해제 | 커널 reset API call, 업데이터 DFU 성공·전환 | 복원 단계 전환에 부합. 커널 문구에는 리셋 요청 PID가 없어 Chrome·ChatGPT로 귀속하지 않음. [N0172](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:63), [A2003](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:211), [A2008](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:215) |
| 00:23:08 Recovery 해제 | Recovery 성공 후 전환. 앱 충돌은 00:23:09의 새 T2 연결 후 발생 | 뒤의 충돌이 앞선 전환의 원인이라는 근거 없음. [A2186](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:231), [A2191](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:235), [N0207](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:83), [N0208](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md:87) |
| 최종 복원 | usbmuxd 재시도, RestoreOS 연결, 최종 status 0 | 일시 접근 실패는 있었으나 최종 실패·중단은 확인되지 않음 |

**향후 확인할 점**

공식 복원 중 USB 장치를 직접 여는 다른 앱·브라우저 기능을 줄이면 이번 접근 경합을 줄이는 데 도움이 된다. 다만 구체적인 탭·확장·앱 기능은 미확인이다. usbmuxd는 이번 복원 통신에 참여한 Apple 서비스이므로 경합을 줄이기 위해 강제로 중지할 대상으로 보지 않는다.

정확한 점유 시간을 검증하려면 향후 정상 진단에서 앱 측 open/close 성공·실패 시각과 해당 연결 객체, 복원 단계 시각을 함께 기록해야 한다. 이번에는 기존 로그만 읽었으며 앱 종료·USB 요청 전송·복원 재실행·로깅 설정 변경을 하지 않았다. 케이블·전원 원인은 앞선 보고서의 미확인 판정을 유지한다.

**수집·검증**

조회 범위는 2026-12-19 00:14:30–00:25:30이다. 커널 314건, usbmuxd 40건을 수집했고 앱 자체 USB 필터는 0건이었다. 모두 시간 제한·잘림·파싱 오류 없이 완료됐다. 원래 9건을 시각·원문으로 일대일 대조하고 앞선 3건을 분리했다. 기존 커널 자료, 업데이터 발췌, 원래 checkm9 JSON, 업데이터 원본의 해시를 검증했다.

[9건 CSV](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/CONFLICTS_9.csv) · [추가 3건 CSV](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/EARLIER_3.csv) · [분석 JSON](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/analysis.json) · [선별 근거](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/SOURCE_EXCERPTS.md) · [출처](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-ownership-analysis/PROVENANCE.json)

[앞선 USB·전원 분석](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/REPORT.md)
