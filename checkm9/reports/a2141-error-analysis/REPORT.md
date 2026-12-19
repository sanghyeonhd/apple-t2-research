# A2141 USB·DFU 복원 오류 18건 분석

**2026년 12월 19일 00:24:45 KST에 해당 펌웨어 복원은 성공했다. checkm9의 오류 18건은 실패한 복원 18회를 뜻하지 않는다.** Apple 업데이터 원본은 DFU, Recovery, RestoreOS 각 단계의 성공과 최종 `Restore completed, status: 0`을 모두 기록했다. 업데이터가 보고한 실제 복원 경과 시간은 112초다. [A2003](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:335), [A2186](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:387), [A2955](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:459), [A2959](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:471), [A2960](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:475)

초기 준비·다운로드 구간에서는 DFU 연결이 끊겼다가 다시 나타났고, 호스트 전원 상태도 여러 차례 바뀌었다. 이것은 확인된 문제다. 반면 00:22:57과 00:23:08의 연결 해제는 업데이터가 명시한 정상 단계 전환이다. 케이블 불량·포트 불량·전원 공급 중단 중 무엇이 최초 단절을 일으켰는지는 현재 증거로 확정할 수 없다.

**검토한 자료와 판정 범위**

- [기존 전체 checkm9 JSON](/Users/deniallee/Desktop/reverse/checkm9/reports/verified-live/report.json): 최근 24시간에서 선별한 140개 메시지 중 오류 18개. 수집은 완료됐고 이벤트 잘림은 없다. 모든 오류는 12월 19일 00:14:42–00:24:58에 집중돼 있다.
- 로컬 Apple `iBridgeUpdater.log`: 2,965행. 이번 분석에서 원본을 다시 읽어 최종 결과와 단계 전환을 직접 확인했다. 공유용 사본에는 필요한 행만 가렸다. [선별 근거](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md)
- `/usr/bin/pmset -g log`: 같은 날 00:10–00:29의 호스트 AC/Batt 표시 38행을 추출했다. 대상 Mac의 전원 상태를 기록한 자료는 아니다.
- [당시 USB·DFU 진단 기록](/Users/deniallee/Desktop/reverse/USB_DFU_DIAGNOSTICS.md:3)과 [저장된 복원 결과](/Users/deniallee/Desktop/reverse/evidence/DFU_RESTORE_20261219.json): Finder 화면, 사용자 확인, 다운로드·재시도 경위를 보완한다. 이 항목은 당시 관찰 기록이며 이번에 화면을 다시 관찰한 것은 아니다.

복원 대상이 A2141이라는 근거는 당시 사용자의 기기 확인과 해당 연결·복원 작업의 연속성이다. Finder는 이름을 `Mac`으로 표시했고 기존 보고서의 장치 식별자는 가려져 있다. 특히 복원 전후 서비스 조회 오류까지 모두 동일 A2141에서 나왔다고 독립적으로 입증할 수는 없다. 호스트 자신의 T2는 별도 장치다.

**오류 종류별 해석**

| 분류 | 건수 | 이 작업에서의 의미 |
|---|---:|---|
| `productID` 조회 실패 | 8 | DFU 6건, Recovery 2건. 연결·해제 시점에 발생했고 이후 장치 인식 또는 다음 단계 진행이 확인됨 |
| 원격 복원 서비스 조회 실패 | 4 | 복원 전 1건, 최종 성공 뒤 3건. 화면 공유 설정이나 인터넷 서버 접속 실패를 뜻한다고 볼 근거 없음 |
| 보드·일련번호·IORegistry probe 조회 실패 | 3 | 복원 준비 시 메타데이터 조회 실패. 이후 보드 설정을 얻고 복원을 완료함 |
| Recovery OS variant 없음 | 1 | 업데이터가 해당 설치를 생략하고 계속한다고 명시 |
| RestoreLogo URL 없음 | 1 | manifest에 없는 리소스를 건너뛴 기록과 일치 |
| BootArgs 반환값 없음 | 1 | RestoreOS 속성 조회 실패 후에도 복원은 계속되어 성공 |
| **합계** | **18** | **메시지 단위 집계이며 실패 작업 횟수가 아님** |

이 18개 메시지에는 checkm9가 추출한 숫자 오류 코드가 없다. 아래에서 별도로 설명하는 USB 오류 6건은 Apple 업데이터 파일에서 추가로 발견한 것이며 원래 18건에 포함되지 않는다.

**시간순 연결·복원 경과**

모든 시각은 KST(+09:00)다. 통합 로그에는 시계 보정 경고가 있어, 밀리초 차이만으로 원인을 추론하지 않고 업데이터의 상태 전환과 최종 결과를 함께 확인했다.

| 시각 | 확인된 사건 | 판단 및 근거 |
|---|---|---|
| 00:14:42 | 복원 서비스 조회 실패 후 지원·복원 가능 판정 | 초기 서비스 조회 실패이며 최종 실패 판정이 아님. [U010](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:47), [U011](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:51) |
| 00:15:51 | 외부 DFU 장치 연결, 제품 ID 조회 실패 후 지원 판정 | DFU 인식은 성립. [U012](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:55), [U015](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:67), [U018](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:79) |
| 00:17:35 이후 | Finder 다운로드 시작, 당시 742.7 MB 중 44% 관찰 | 당시 진단 기록에 근거. 이때의 다운로드와 이후 실제 펌웨어 설치를 구분 |
| 00:18:39 | DFU 장치 연결 해제 | 첫 번째 확인된 연결 단절. 이후 복원 성공 로그의 단계 전환보다 앞선 사건. [U020](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:87), [U032](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:95) |
| 00:19:24 | IPSW 다운로드 파일 저장·CRC 검사 통과 | 당시 기록상 다운로드는 완료. CRC만으로 기기 설치를 증명하지 않음 |
| 00:19:48 | DFU 재연결 | 약 68초 뒤 재인식. 당시 Finder 관찰상 설치는 자동 재개되지 않아 이후 재시도. [U033](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:99), [U040](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:107) |
| 00:22:00 | DFU 연결 해제 뒤 같은 초 재연결 | 짧은 연결 변화는 확인. 복원 상태 머신 시작 전이므로 원인은 미확인. [U041](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:111), [U054](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:123), [U061](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:131) |
| 00:22:53 | DFU→Recovery→RestoreOS 상태 머신 시작 | 이 시점부터 실제 복원 단계가 기록됨. [U063](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:139) |
| 00:22:57 → 00:23:00 | DFU 단계 성공, 전환 중 연결 해제, Recovery 연결 | 예상된 단계 전환. [A2003](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:335), [A2008](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:347), [A2009](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:351) |
| 00:23:01–00:23:04 | USB 요청 오류 6건 | 세부 요청 오류는 실제 존재. 이후 같은 Recovery 단계가 성공하므로 전체 실패의 근거는 아님 |
| 00:23:07 → 00:23:10 | Recovery 성공, 전환 중 연결 해제, RestoreOS 연결 | 예상된 단계 전환. [A2186](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:387), [A2191](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:399), [A2192](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:403) |
| **00:24:45** | **RestoreOS 성공, 최종 status 0** | **펌웨어 복원 완료.** [A2955](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:459), [A2959](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:471) |
| 00:24:47 | RestoreOS 연결 해제 | 성공 이후의 해제. 실패 중단으로 분류할 근거 없음. [U125](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:231), [U128](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:235) |
| 00:24:58 | 복원 서비스 조회 실패 3건과 지원·복원 가능 판정 | 완료 이후 발견·조회 구간. 별도 복원 실패 3회가 아님. [U130](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:243), [U134](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:247), [U135](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:251), [U136](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:255) |
| 00:27경 | 사용자가 지구본·Wi-Fi·인터넷 복구 진행 확인 | 당시 관찰 기록. DFU 펌웨어 복원 이후 진행과 부합 |

52개의 `disconnection` 메시지는 5개 근접 시간 구간에 각각 12·12·12·12·4개씩 모여 있다. 여러 프로세스가 같은 시점의 콜백을 중복 기록하므로 **52번 케이블을 뽑았다는 뜻이 아니다.** 이는 메시지를 시간으로 묶은 관찰이며 물리적인 탈착 횟수나 동일 기기의 증명은 아니다. 세부 인덱스는 [analysis.json](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/analysis.json)에 남겼다.

**18건 개별 판정**

원문 전체, 프로세스, 원본 행 번호는 [ERRORS_18.csv](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/ERRORS_18.csv)에 보존했다. U 번호는 기존 JSON의 0부터 시작하는 이벤트 인덱스이며, A 번호는 업데이터 원본 행 번호다. 아래 판정은 이 복원 작업의 후속 결과를 확인한 결론으로, 같은 문구가 다른 작업에서도 항상 무해하다는 뜻은 아니다.

| ID | 시각 | 발생 위치 | 해석 | 근거 |
|---|---|---|---|---|
| E01 | 00:14:42.290 | 복원 서비스 조회 | 복원 시작 전 서비스 조회 실패. 직후 지원·복원 가능한 장치라고 판정해 계속했다. 이 메시지 하나로 A2141 또는 복원 실패를 확정할 수 없다. | [U009](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:43), [U010](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:47), [U011](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:51) |
| E02 | 00:15:51.384 | DFU 연결 직후 조회 | DFU 연결 직후 productID 조회에 실패했지만 이후 지원·복원 가능한 장치로 판정됐다. USB 연결 자체의 실패와 구분한다. | [U012](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:55), [U015](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:67), [U018](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:79) |
| E03 | 00:18:39.966 | 첫 DFU 연결 해제 중 조회 | 00:18:39 연결 해제 콜백 구간의 조회 실패. 최초 연결 단절은 확인되며 약 68초 뒤 다시 인식됐다. 단절 원인은 미확인이다. | [U020](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:87), [U026](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:91), [U032](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:95), [U033](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:99) |
| E04 | 00:19:48.192 | DFU 재연결 직후 조회 | 재연결 직후 productID 조회가 실패했지만 같은 구간에서 지원·복원 가능한 장치로 판정됐다. | [U033](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:99), [U036](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:103), [U040](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:107) |
| E05 | 00:22:00.316 | 짧은 DFU 연결 해제 중 조회 | 00:22:00 DFU 연결 해제 구간. 같은 초에 재연결됐다. 실제 복원 상태 머신 시작 전이므로 정상 복원 단계 전환이라고 단정하지 않는다. | [U041](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:111), [U047](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:115), [U053](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:119), [U054](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:123) |
| E06 | 00:22:00.667 | 짧은 DFU 재연결 직후 조회 | 같은 초 재연결 후 조회 실패. 뒤이어 지원·복원 가능 판정과 실제 복원 시작이 기록됐다. | [U054](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:123), [U057](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:127), [U061](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:131), [U063](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:139) |
| E07 | 00:22:53.234 | 보드 정보 조회 | 직전 NULL device map 메시지와 함께 초기 보드 조회가 실패했다. RestoreOS에서는 j152fap 값이 반환됐다. 보드 고장 증거가 아니다. | [U064](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:143), [U065](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:147), [A0006](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:279), [A0007](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:283), [A2306](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:427) |
| E08 | 00:22:53.234 | 일련번호 조회 | DFU 단계 일련번호 조회 실패. 전체 복원은 계속되어 성공했다. 일련번호 손상이나 비정상 기기라는 판단은 불가능하다. | [U066](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:151), [A0008](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:287), [A2959](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:471) |
| E09 | 00:22:53.239 | IORegistry probe 조회 | 해당 USB 위치의 PSDProbe를 찾지 못했다. 의미가 확인되지 않은 내부 probe 실패로, 물리 포트 불량이나 권한 부족을 확정할 수 없다. | [U067](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:155), [A0009](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:291), [A2959](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:471) |
| E10 | 00:22:53.300 | Recovery OS variant 선택 | 번들에서 recovery variant를 찾지 못했으나 업데이터가 해당 설치를 생략하고 계속한다고 명시했다. 최종 복원 성공과 별개로 판단해야 한다. | [U068](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:159), [A0033](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:307), [A0038](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:315), [A0039](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:319), [A2959](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:471) |
| E11 | 00:22:57.464 | DFU→Recovery 전환 중 조회 | DFU 단계 성공 직후 연결 해제 중 조회 실패. 원본은 transition 중 단절이라고 명시하며 이후 Recovery로 연결됐다. | [U077](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:171), [A2003](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:335), [A2008](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:347), [A2009](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:351) |
| E12 | 00:23:00.992 | Recovery 연결 직후 조회 | Recovery 연결 직후 productID 조회 실패. 뒤이어 지원·복원 가능 판정 및 Recovery 단계 성공이 기록됐다. | [U084](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:179), [U092](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:187), [U096](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:191), [A2186](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:387) |
| E13 | 00:23:01.060 | RestoreLogo 리소스 조회 | manifest에 RestoreLogo 항목이 없어 건너뛴 기록과 일치한다. 해당 리소스 URL 조회 실패가 다운로드나 전체 복원 실패를 뜻하지 않는다. | [U102](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:195), [A0089](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:323), [A0149](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:327), [A2152](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:375), [A2186](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:387) |
| E14 | 00:23:08.101 | Recovery→RestoreOS 전환 중 조회 | Recovery 단계 성공 후 연결 해제 중 조회 실패. 원본에 transition 기록과 RestoreOS 재연결이 있다. | [U117](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:203), [A2186](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:387), [A2191](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:399), [A2192](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:403) |
| E15 | 00:23:12.234 | RestoreOS 속성 조회 | BootArgs에 반환값이 없다는 메시지 바로 뒤의 속성 조회 실패. 복원 서비스 연결은 성립했으며 전체 복원도 성공했다. | [U123](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:223), [A2302](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:419), [A2307](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:431), [A2308](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:435), [A2959](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:471) |
| E16 | 00:24:58.526 | 복원 완료 뒤 서비스 조회 | 최종 성공 후 약 13초 뒤의 서비스 조회 실패. 이어 지원·복원 가능한 장치 판정이 있다. 완료된 복원의 실패로 역산할 수 없다. | [U129](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:239), [U130](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:243), [U136](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:255), [A2959](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:471) |
| E17 | 00:24:58.527 | 복원 완료 뒤 서비스 조회 | 같은 시각의 서비스 조회 실패 반복 기록. 식별자가 가려져 동일 기기·동일 요청 여부는 확정하지 못한다. | [U134](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:247), [U136](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:255), [A2959](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:471) |
| E18 | 00:24:58.528 | 복원 완료 뒤 서비스 조회 | 같은 시각의 세 번째 서비스 조회 실패 기록. 별도의 복원 실패 횟수로 세지 않는다. | [U135](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:251), [U136](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:255), [A2959](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:471) |

**추가로 확인한 USB 요청 오류 6건**

| 업데이터 원본 행 | 시각 | 코드 | 로컬 Apple SDK 정의 |
|---|---|---|---|
| 2018, 2108, 2128, 2146, 2171 | 00:23:01–00:23:04 | `-536854449` / `0xe000404f` | `kIOUSBPipeStalled` — USB 파이프가 STALL 상태를 반환 |
| 2113 | 00:23:01.0225 | `-536870195` / `0xe00002cd` | `kIOReturnNotOpen` — 장치가 열린 상태가 아님 |

코드 이름은 설치된 Apple SDK의 `USB.h:390`, `IOReturn.h:115`와 대조했다. [정의와 원본 발췌](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md)에 위치를 남겼다. 요청 오류가 실제 있었다는 것은 확인되지만, 이 숫자만으로 케이블 단선이나 포트 고장을 판단할 수 없다. 원본은 00:23:07에 Recovery 단계 성공을 기록한다. 따라서 이 세션에서는 해당 오류들이 전체 복원을 중단시키지 않았다. 어떤 내부 요청의 의도였는지, 자동 재시도로 해소됐는지 또는 선택적 조회였는지까지는 확인하지 않았다. [A2018](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:355), [A2113](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:363), [A2171](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:379), [A2186](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md:387)

**전원 기록과 원인 판단**

호스트 기록에는 00:17:33 AC, 00:18:14 배터리, 00:18:15 AC가 보인다. 이어 00:19:04–00:19:29와 00:22:18–00:22:39에 AC/Batt 표시가 여러 차례 바뀐다. 따라서 “두 Mac에 충전기를 연결했다”는 당시 사용자 확인과 별개로, 호스트가 기록한 전원 공급 상태는 일정하지 않았다. [38개 전원 관찰 행](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/SOURCE_EXCERPTS.md)

다만 최초 USB 연결 해제인 00:18:39와 정확히 일치하는 전원 소실 기록은 이 발췌에 없다. 00:19경 호스트 배터리는 약 61%로 표시됐고, 대상 A2141의 전원 로그도 없다. AC/Batt 전환만으로 두 기기 중 하나가 꺼졌다거나 특정 충전기·케이블이 불량이었다고 결론 내릴 수 없다. 연결 구성 변경, 충전기·포트 상태, USB-C 전원 협상 중 무엇이 원인이었는지는 미확인이다.

| 질문 | 결론 | 확실성 |
|---|---|---|
| 실제 USB 연결이 끊겼는가? | 준비·다운로드 구간 00:18:39에 연결 해제, 00:19:48에 재인식이 기록됨 | 높음 |
| 복원 재시도가 필요했는가? | 당시 Finder 관찰상 재연결 뒤 설치가 자동 재개되지 않았고 00:22에 재시도함 | 당시 진단 기록에 의존 |
| 복원 중 연결 해제가 모두 장애인가? | DFU→Recovery와 Recovery→RestoreOS 해제는 명시된 단계 전환 | 높음 |
| 케이블·포트·충전기 중 어느 것이 원인인가? | 현재 자료로 특정 불가 | 미확인 |
| 장치 보드나 T2가 고장 났는가? | 해당 조회 실패만으로 판단 불가. 이 세션의 펌웨어 복원은 완료됨 | 고장 여부 미확인 |
| 최종 펌웨어 복원이 실패했는가? | 최종 status 0으로 성공 | 높음 |
| 더 오래전 모든 A2141 시도도 성공했는가? | 이번 18건으로는 알 수 없음. 날짜 미상의 이전 시도와 별개 | 미확인 |

**checkm9 보고서를 읽을 때 보완할 점**

1. 오류 표시는 개별 메시지의 실패 표현과 로그 레벨에 따른 분류다. 원래 Apple 로그 레벨은 이 JSON에 별도 보존되지 않았으며, 이 18건 모두 실패 표현을 포함한다. 복원 세션의 최종 결과를 자동 판정한 숫자가 아니다. [현재 분류 코드](/Users/deniallee/Desktop/reverse/checkm9/checkm9/logs.py:46)
2. 기본 수집은 통합 로그를 대상으로 하므로 `iBridgeUpdater.log`의 최종 성공 행이 최초 보고서에 빠져 있었다. 이번에는 해당 원본을 추가 대조했다. `collection: complete`는 지정한 수집 명령의 완료를 뜻하며 모든 Apple 로그를 확보했다는 뜻이 아니다.
3. 첫 9개 이벤트는 AppKit의 앱 창·상태 복원 기록이다. DFU 펌웨어 복원 단계로 계산하면 안 된다. 연결 해제 52건도 중복 관찰을 나누어 해석해야 한다.
4. 시계 보정 경고와 장치 식별 정보의 마스킹 때문에 시각만으로 장치 귀속 또는 인과관계를 확정하지 않았다. 현재 USB 스냅샷도 과거 기기 동일성의 증거로 사용하지 않았다.

기존 생성 보고서의 오류 수를 임의로 0으로 바꾸지 않았다. 이번 분석은 원본 메시지를 유지한 상태에서 단계·최종 결과를 보완한 별도 보고서다.

**복원 이후 상태와 필요한 조치**

이 기록만으로 펌웨어 복원을 다시 수행할 이유는 확인되지 않는다. T2 Mac의 공식 절차는 펌웨어 복원 후 인터넷 복구로 진입하고 그곳에서 macOS 설치를 진행하는 순서다. 당시 지구본 화면은 이 흐름과 부합한다. 펌웨어 복원 성공은 macOS 설치 완료, 활성화 완료, 원격 화면 공유 설정 완료를 의미하지 않는다. [Apple 공식 복원 안내](https://support.apple.com/ko-kr/108900)

향후 공식 복원에서 다시 연결 문제가 발생할 경우에는 두 Mac의 전원 연결, 데이터와 충전을 지원하는 USB-C 케이블의 직접 연결, 대상 DFU 포트를 우선 확인하는 것이 적절하다. 케이블이나 포트는 한 번에 하나씩 바꾸어 확인해야 원인을 구분할 수 있다. 앞의 연결 조건은 [Apple 안내](https://support.apple.com/ko-kr/108900)에 따른다.

**재검증 및 원본 보존**

오류 18건의 합계, 연결 해제 메시지 52건의 5개 시간 구간, 추가 USB 오류의 코드별 5+1건, 단계별 성공 문구, 최종 status 0을 원본과 대조했다. 기존 JSON, 업데이터 원본, 당시 진단 문서, 저장된 복원 결과의 SHA-256을 읽기 전후 비교해 변경되지 않았음을 확인했다. [검증·출처 기록](/Users/deniallee/Desktop/reverse/checkm9/reports/a2141-error-analysis/PROVENANCE.json)

이번 작업은 로그 읽기와 분석 파일 생성만 수행했다. 장치 복원·디스크 삭제·펌웨어 변경은 수행하지 않았다. 계정 정보·일련번호·ECID·인증 토큰을 보고서에 추가하지 않았다.
