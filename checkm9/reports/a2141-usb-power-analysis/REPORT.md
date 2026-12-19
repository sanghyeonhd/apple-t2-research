# A2141 USB 요청 오류 6건과 연결·전원 분석

**추가 6건은 케이블 단선이나 전원 차단을 나타내는 오류로 확인되지 않았다. 5건은 복원 환경값 조회의 STALL 반환이고, 1건은 인터페이스 설정 중 NotOpen이며 Apple 업데이터가 직접 “expected, not fatal”이라고 기록했다.** 초기 USB 연결 소실은 별도로 확인되지만, 그것이 케이블·포트·대상 전원 중 무엇 때문이었는지는 현재 자료로 특정할 수 없다. [A2018](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:31), [A2021](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:35), [A2113](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:55), [A2116](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:59)

새로 확보한 커널 기록에서는 **USB 장치에 대한 앱 간 독점 접근 충돌 9건**도 발견됐다. 전원 상태 변동과 함께 별도 점검 대상이지만, 최초 연결 소실이나 아래 6건을 일으킨 직접 원인이라는 증거는 없다. 최종 펌웨어 복원은 00:24:45에 `status: 0`으로 성공했다. [K0042](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:205), [K0070](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:221), [K0089](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:265), [K0090](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:269), [A2959](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:171)

**이번에 추가 확인한 범위**

| 자료 | 시간 범위 / 양 | 수집 상태 |
|---|---|---|
| Apple iBridge 업데이터 원본 | 2,965행에서 6건과 전후 단계 발췌 | 원본 해시 일치 |
| 커널 USB 통합 로그 | 12월 19일 00:17:00–00:25:30, 185건 | 완료, 파싱 오류·잘림 없음 |
| powerd 통합 로그 | 같은 구간, 1,854건 | 완료, 파싱 오류·잘림 없음 |
| pmset 전원 기록 | 00:17:00–00:25:59, 203행 | 완료 |
| USB-C 전력 협상·전압 관련 추가 조회 | HPM / VBUS / PD / 과전류·저전압 조건, 0건 | 조회 완료, 조건에 맞는 보존 기록 없음 |

이하 시각은 KST(+09:00)다. 0건은 해당 보존 로그·조회 조건에서 확보된 메시지가 없다는 뜻이다. 대상 A2141 내부 전원 로그나 포트 전압 실측값은 확보되지 않았다. [수집 조건·출처](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/PROVENANCE.json)

**6건의 개별 의미**

| ID | 시각 | 실패한 작업 | 오류와 후속 결과 | 근거 |
|---|---|---|---|---|
| USB01 | 00:23:01.0064 | 환경값 `anid` 조회 | STALL. 업데이터가 해당 값이 없다는 처리로 계속 진행. 값이 실제로 없었는지 또는 조회가 지원되지 않았는지는 이 실패만으로 확정 불가 | [A2018](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:31), [A2021](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:35), [A2022](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:39) |
| USB02 | 00:23:01.0223 | 환경값 `ota-uuid` 조회 | STALL. 환경변수 복사 실패가 뒤따름. 이후 빌드 정보 조회와 복원이 계속됨 | [A2108](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:43), [A2111](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:47), [A2112](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:51), [A2117](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:63) |
| USB03 | 00:23:01.0225 | USB 인터페이스 alternate setting 설정 | NotOpen. **로그가 예상된 비치명적 오류라고 명시**. 직후 iBoot 빌드 정보를 읽음 | [A2113](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:55), [A2116](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:59), [A2117](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:63), [A2118](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:67) |
| USB04 | 00:23:01.0321 | 환경값 `radio-error` 조회 | STALL. 뒤에 `radio-error not set` 기록. 이 이름만으로 무선 하드웨어 고장을 의미하지 않음 | [A2128](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:75), [A2131](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:79), [A2132](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:83) |
| USB05 | 00:23:01.0430 | 환경값 `boot-stage` 조회 | STALL. 현재 부팅 단계 값의 조회 실패이며, 부팅 자체 실패의 최종 판정은 아님. 이어 복원 작업이 진행됨 | [A2146](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:87), [A2149](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:91), [A2166](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:103) |
| USB06 | 00:23:04.4879 | 환경값 `ramdisk-delay` 조회 | STALL. 이후 다음 복원 작업과 00:23:07 Recovery 성공이 확인됨 | [A2171](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:107), [A2174](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:111), [A2175](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:115), [A2186](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:127) |

5건의 STALL은 기존 API에서 `-536854449 / 0xe000404f / kIOUSBPipeStalled`로 반환됐다. 커널 USBHost 기록에는 같은 포트의 해당 순서에 `0xe0005000 (pipe stalled)`가 5건 있고, 로컬 SDK는 이를 `kUSBHostReturnPipeStalled`로 정의한다. 서로 다른 코드 값만 보고 별개의 케이블 고장 10건으로 합산하면 안 된다. 시각·순서가 대응하지만 공유 요청 ID는 없어 개별 대응은 상관관계로 기록했다. [K0072](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:229), [K0073](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:233), [K0075](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:241), [K0076](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:245), [K0077](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:249)

NotOpen은 `-536870195 / 0xe00002cd / kIOReturnNotOpen`이다. 이는 열린 장치 접근 상태와 관련된 반환값이며 `NoPower`, `NoDevice`, `Timeout`, CRC 오류와 같은 값이 아니다. 6건의 원문에는 전송 대기시간 옵션도 있지만, 그 설정값을 실제로 60초 대기한 시간 초과라고 해석할 수 없다. 코드의 의미는 [설치된 Apple SDK 발췌](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md)로 검증했다.

**6건과 실제 연결 소실은 시점이 다르다**

| 사건 | 커널 관찰 | 업데이터 결과 / 해석 |
|---|---|---|
| 00:18:39.964 | DFU 포트 `HS03@14300000`의 `hardware connection lost` | 준비·다운로드 구간의 실제 USB 링크 소실. 약 68초 뒤 같은 위치에서 DFU가 다시 열거됨. [K0000](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:181), [K0003](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:189) |
| 00:22:00.315 | 같은 포트의 `hardware connection lost` | 약 69ms 뒤 다시 열거됨. 수동 재연결·대상 재시작·접촉 문제 중 원인은 미확인. [K0021](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:193), [K0024](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:201) |
| 00:22:57.463 | DFU 장치 제거 이유가 **`reset API call`** | 직전 DFU 성공과 단계 전환 기록에 부합. 소프트웨어가 요청한 재설정임을 커널에서도 확인. [K0043](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:209), [A2003](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:7), [A2008](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:19) |
| 00:23:01–00:23:04 | 환경값 조회 STALL 5건, 별도 NotOpen 1건 | 이 구간의 수집된 커널 기록에는 해당 포트의 연결 해제·재열거가 없음. 6번 케이블이 끊긴 사건이 아님 |
| 00:23:08.098 | Recovery 포트의 `hardware connection lost` | 앞서 Recovery 성공, 이어 전환·RestoreOS 연결이 기록돼 정상 단계 전환으로 해석. [K0078](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:253), [A2186](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:127), [A2191](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:139), [A2192](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:143) |
| 00:24:47 | 전송 오류 4건과 T2 연결 소실 | 이미 00:24:45 최종 성공 후. 앞의 6건이나 초기 실패와 섞어 세지 않음. [K0115](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:273), [K0117](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:277), [K0120](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:281), [K0122](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:289), [K0121](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:285), [A2959](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:171) |

`hardware connection lost`는 포트가 연결 소실을 감지했다는 기록이다. 정상적인 대상 재시작에서도 같은 문구가 나타나는 것이 이 세션에서 확인된다. 따라서 해당 문구만으로 사람이 케이블을 뽑았거나 케이블이 불량이었다고 확정할 수 없다.

**전원과의 시간 대조**

이전 분석의 38행은 pmset 전원 상태 요약 발췌이고, 이번 34건은 powerd의 전원 소스 변경 메시지만 센 것이다. 서로 다른 종류의 기록이므로 같은 횟수로 비교하지 않는다.

이번에는 pmset의 요약뿐 아니라 powerd의 직접적인 `Power Source change` 메시지를 대조했다. 조회 구간에 34건이 있었고, 마지막 변경은 00:22:39.831의 배터리 전환이다. 00:23:40에는 배터리 55%, 00:24:40에는 54%·Batt로 기록됐다. **호스트는 실제 복원 후반을 배터리 상태로 수행한 것으로 기록돼 있다.** 당시 충전기를 연결했다는 확인과 운영체제가 관찰한 실제 공급 상태를 구분해야 한다. [P1725](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:451), [P1796](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:455), [P1822](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:459)

| 비교 대상 | 직전·직후 전원 기록 | 판단 |
|---|---|---|
| 최초 연결 소실 00:18:39.964 | 00:18:15.816에 AC로 전환. **00:18:39.820에 배터리 62%·Source:AC 직접 기록**. 다음 Batt 전환은 00:19:04.874 | 같은 초의 관찰은 AC다. 호스트 AC 상실이 곧바로 단절을 일으켰다는 가설을 뒷받침하지 않음. [P0225](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:319), [P0420](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:323), [P0508](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:327), [K0000](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:181) |
| 짧은 연결 소실 00:22:00.315 | 직전 00:19:29.845부터 Batt로 기록. 다음 AC 전환은 약 19초 뒤인 00:22:18.975 | 단절과 동시 발생한 AC/Batt 전환이 확인되지 않음. [P1058](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:383), [P1161](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:387), [K0021](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:193) |
| USB 오류 6건 00:23:01–00:23:04 | 마지막 Batt 전환에서 약 21–25초 뒤. 이 구간에 새 전원 소스 전환은 없음 | 즉시 전원 전환과 맞물린 오류로 보기 어려움. 대상 Mac 자체의 전원은 별도 미확인. [P1725](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:451), [K0072](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:229), [K0077](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:249) |

호스트가 배터리를 사용했다는 사실은 방전·전원 차단을 뜻하지 않는다. 해당 pmset 구간에서 실제 시스템 Sleep/Wake/Shutdown 사건은 발견되지 않았고, 복원과 잠자기 방지 관련 기록이 남아 있다. `PowerChime`의 DisplayWake나 앱의 잠자기 방지 요청은 시스템이 실제 잠들었다는 증거로 세지 않았다. [M0167](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:481), [M0188](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:485), [M0195](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:489), [M0202](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:493)

호스트의 AC 상태는 대상 A2141의 전원 상태나 연결 포트 VBUS 전압을 측정한 것이 아니다. 전력 협상 관련 추가 조회에서도 이를 판단할 메시지를 확보하지 못했다. 충전기·전원 케이블·대상 전원 문제를 배제할 수는 없지만, 현재 로그로 원인이라고 확정할 수 없다.

**새로 확인된 소프트웨어 접근 경합**

커널은 `provider is already opened for exclusive access`를 9회 기록했다. 한 프로세스가 장치를 배타적으로 열어 둔 상태에서 다른 프로세스의 열기 시도가 거절됐다는 직접적인 증거다.

| 시각 | 기록된 충돌 | 건수 | 근거 |
|---|---|---:|---|
| 00:22:00.647 | Chrome이 열어 둔 DFU 장치에 ChatGPT가 접근 실패 | 1 | [K0042](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:205) |
| 00:23:00.980 | Chrome이 열어 둔 Recovery 장치에 ChatGPT가 접근 실패 | 2 | [K0070](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:221), [K0071](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:225) |
| 00:23:09.661 | T2 장치에서 Chrome·ChatGPT·usbmuxd의 접근 충돌 | 3 | [K0088](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:261), [K0089](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:265), [K0090](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:269) |
| 00:24:53.949–00:24:54.018 | 복원 완료 뒤 같은 장치 경로의 접근 충돌 | 3 | [K0157](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:297), [K0160](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:301), [K0161](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md:305) |

앱 이름만으로 어떤 브라우저 탭이나 앱 기능이 요청했는지는 알 수 없다. 이것은 확인된 접근 경합이며 케이블 불량과 다른 종류의 문제다. 하지만 최초 단절은 00:18:39로, 위 최초 충돌 기록보다 앞선다. 또한 USB03의 NotOpen은 업데이터가 자체적으로 예상된 비치명적 오류라고 기록한다. 따라서 9건의 경합을 최초 단절이나 USB03의 원인으로 연결할 근거는 부족하다. 관련 앱은 이번 분석에서 종료하거나 변경하지 않았다.

**원인별 최종 판정**

| 후보 | 현재 근거 | 결론 |
|---|---|---|
| 케이블 또는 포트 접촉 문제 | 초기 USB 링크 소실 두 구간 | 가능성은 있으나 확정 불가. 케이블 교체 전후 비교나 물리 측정 없음 |
| 호스트 AC 전원 상실 | 34건의 소스 변경은 확인. 최초 단절과 같은 초에는 AC·62%, 이후 6건에도 동시 전환 없음 | 전원 상태 변동은 실제이나 해당 단절·오류와의 직접 인과관계는 확인되지 않음 |
| 대상 A2141 전원 문제 | 대상 내부 전원 기록·VBUS 실측 없음 | 미확인 |
| 상태값 조회·인터페이스 초기화의 비치명적 오류 | 5건 조회 STALL, 1건 expected/nonfatal, 이후 단계 성공 | 6건을 설명하는 직접적인 로그 근거가 가장 충분함 |
| 앱 사이의 USB 독점 접근 충돌 | 커널에서 9건 명시 | 별도 문제로 확인. 최초 단절 및 6건과의 인과관계는 미확인 |

이번 커널 발췌에는 CRC·과전류·저전압을 직접 명시한 오류가 없지만, 이러한 메시지가 없다는 것만으로 케이블의 전기적 품질을 보증할 수 없다. 성공한 복원 한 번도 간헐적 접촉 문제를 완전히 배제하지는 않는다.

**다음 진단에서 구분할 항목**

이미 성공한 복원을 이 6건 때문에 반복할 근거는 없다. 다시 연결 문제를 확인해야 한다면 데이터 케이블, 호스트 전원, 대상 전원을 각각 구분해 기록하고 한 번에 하나만 바꿔 비교하는 편이 원인을 찾는 데 도움이 된다. 공식 작업 전에는 USB 장치에 접근하는 다른 진단 앱이나 브라우저 기능의 사용을 중단해 경합을 줄이는 것도 확인할 가치가 있다. 현재 사용 중인 앱을 자동 종료하지 않았다.

두 Mac 각각의 전원 공급, 데이터와 충전을 지원하는 USB-C 케이블의 직접 연결, 대상 DFU 포트 사용은 [Apple 공식 안내](https://support.apple.com/ko-kr/108900)에 따른 조건이다. 물리적으로 충전기를 꽂았는지와 함께 호스트가 실제 AC 상태를 유지하는지도 확인해야 한다. 이 분석은 로그 조회만 수행했으며 복원·초기화·USB 요청 재전송은 실행하지 않았다.

[6건과 시간 대조 JSON](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/analysis.json) · [선별 원문 근거](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/SOURCE_EXCERPTS.md) · [수집 범위·원본 해시](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-usb-power-analysis/PROVENANCE.json)
