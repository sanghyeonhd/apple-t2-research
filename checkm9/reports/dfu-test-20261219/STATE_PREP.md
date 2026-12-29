# T2 DFU 세션 상태 대비 (연결 전 준비 완료, 2026-12-19)

## 실행 (DFU 들어오면)
```
cd /Users/deniallee/Desktop/apple-t2-research/checkm9
.venv/bin/python t2_session_orchestrator.py
```
- 시작 상태 판별: PWND → post_pwn / PONGO → 성공 / DFU → 래더 / 그 외 → 재진입 안내
- 래더: palera1n → achilles → svc64_original → gaster_good → t2fix → checkra1n → gaster_main
- 매 스텝 뒤 `usb_state()` 로 상태 분기.

## 상태 매핑 (state coverage, `t2_state_simulation.py`)
| 상태 | 의미 | 대응 |
|---|---|---|
| PWND | 05ac:1227 serial 에 PWND:[ | post_pwn: checkm9 t2 run (heap fix + sigcheck) |
| PONGO | 05ac:4141 PongoOS | 성공 |
| DFU | 05ac:1227 CPID:8012, PWND 없음 | 다음 방법 |
| IBRIDGE | 05ac:8600 | 정지→사용자 DFU 재진입 |
| ABSENT | 05ac 없음 | 정지→사용자 DFU 재진입 |
| OTHER | 다른 05ac PID | 정지 |

## 상태 전이 시뮬레이션 (200k 세션, `state-simulation-result.txt`)
- 세션당 성공 확률 **76.3%**, DFU 유실 20.9%, 래더 소진 2.8%
- 단계별 기여: palera1n 40.0% → achilles +20.2% (cum 60.2) → svc64 +7.4% (67.5)
  → gaster_good +3.9% (71.5) → t2fix +2.7% (74.2) → checkra1n +1.6% (75.8)
  → gaster_main +0.4% (76.2)
- 가정: 스텝 성공률은 `simulate_t2_priority.py` Beta 값을, 실패 후 DFU 유지율은
  로그 관측값 (palera1n .80, achilles .97, svc64 .90, good .90, t2fix .90,
  checkra1n .50, main .90).

## 이번에 새로 준비한 것
1. **svc64 원조 T2 payload variant 구현**
   - `checkm9/t2/checkm8.py: payload(0x8012)` 에 `CHECKM9_T2_PAYLOAD_VARIANT=original` 분기.
   - callbacks `0x18001C610 + 0x2000000`, `0x18001C000`; `disable_wxn` blob;
     `struct <1024sQ504x2Q496s32x>` (hack 변형과 동일 길이 2336).
   - 기본 hack 변형은 그대로.
2. **t8012_heap_fix 연결**: `flow.run()` 이 pwn 성공 후 `t8012_heap_fix.fix_heap()` 를
   호출하고, 이어서 `ensure_sigcheck()` 진행 (SystemExit 포함 실패는 로그 후 계속).
   `flow.run(heap_fix=False)` 로 끌 수 있음. 테스트 69개 OK.
3. **오케스트레이터** `checkm9/t2_session_orchestrator.py` — 위 래더/상태분기 구현.
   (현재 장치 없음 확인: "not in DFU; please re-enter DFU first" 로 정상 종료)
4. 준비된 각 방법 파일:
   - palera1n v2.4 + HoolockLinux Pongo.bin
   - achilles-build/retry_until_pwned.py (30회 루프)
   - checkm9 svc64 variant (env)
   - gaster-good/gaster-good-iokit, gaster-build/gaster-libusb-t2fix, gaster-iokit
   - /Applications/checkra1n.app CLI

## 가상 DFU (로컬 테스트, 하드웨어 미접촉) — 성공
- `tests/test_t2_virtual_dfu.py`: `t2_session_orchestrator.py` 의 진짜 main()/분기 로직을
  가짜 usb_state + 가짜 step 으로 end-to-end 실행. 5 케이스 통과:
   * DFU→palera1n DFU→achilles DFU→svc64_original PWND→post_pwn (성공, rc 0)
   * DFU→palera1n DFU→achilles PONGO (성공)
   * DFU→palera1n IBRIDGE (rc2 정지)
   * PWND 시작 → 바로 post_pwn
   * ABSENT 시작 → step 없이 rc2
- `run_virtual_dfu_success.py` 데모: `VIRTUAL DFU: SUCCESS calls=['palera1n','achilles','svc64_original','post_pwn']` (RC 0)
  → `virtual-dfu-success.log`
- 전체 테스트 76개 OK.

## 로컬 맥의 T2 는 같은 환경이 아님 (중요)
- 로컬 MacBookPro15,1 의 T2 firmware 23P3120 = bridgeOS 10.3 (2026-02, AppleWiki/ipsw.me).
  target 의 DFU SRTG `iBoot-3401.0.0.1.16` 은 bridgeOS 4/5 세대 (2019).
  → "2019년 같은 T2 칩" 이라도 부트로더/iBoot가 달라 checkm8 payload 설정이 맞지 않음.
  우리가 가진 T2 payload 설정은 iBoot-3401.0.0.1.16 전용.
- 또한 로컬 T2 를 DFU 로 넣으려면 다른 Mac + 케이블 + 물리 버튼 조합이 필요하고,
  이 호스트 자신을 DFU 로 넣으면 이 세션이 끊김.  ⇒ 로컬 self-DFU 는 시도하지 않음.
- 백업: Time Machine 대상 없음, Data 볼륨 343GB/372GB 사용·여유 12GB → 전체 백업 불가.
  시스템 상태 변경을 하지 않았으므로 백업도 불필요. (실제 T2 DFU 는 외부 Mac 의
  Apple Configurator/Finder 복원 루트가 있어야 함.)
- 로컬 T2 공격은 하지 않았음 (하드웨어 무변경).

## 실제 하드웨어 테스트 가능성 조사 (2026-12-19 14:16)
- USB 현재: 05ac 장치 없음 → 실제 HIL 테스트 불가 상태.
- 로컬 호스트 T2: firmware 23P3120 (bridgeOS 10.3), read-only probe 재확인.
  target iBoot-3401.0.0.1.16 설정과 불일치 → exploit config 적용 불가.
- QEMU/T8012 에뮬레이터 없음(검색상) → 소프트웨어 에뮬레이터로는 exploit 타이밍 검증 불가.
- apple-t2-xpc 진단 도구는 SIP disable/부팅인자 변경 필요 → "harmless" 범위 밖이라 제외.
- 유일한 호환 실물 하드웨어 = 외부 MacBookPro (CPID 8012, iBoot-3401.0.0.1.16).
- 추가: `t2_session_orchestrator.py --probe` (read-only HIL preflight) —
  USB state 분류 + 래더 계획만 출력, 아무 exploit 도 하지 않음.
  현재 결과: state=ABSENT, rc=2, ladder printed. 테스트 76 OK.
- DFU 들어오면 `--probe` 로 실제 state 분류기를 하드웨어로 검증한 뒤 래더 실행.

## 원격 DFU (USB-PD VDM) 시도 — Intel host 결과
- 공개 도구 macvdmtool (AsahiLinux, hack-different) 를 받아 빌드:
  `/Users/deniallee/Desktop/apple-t2-research/macvdmtool-src/macvdmtool`
  - 공식: "Apple Silicon to Apple Silicon" / README: "Intel Mac 가능하지만 추가 패칭 필요"
- sudo 없이: "Found ... AppleHPMIECS" → IOCreatePlugInInterfaceForService failed.
- 관리자 권한(osascript prompt)으로: Found AppleHPMIECS
  (경로: .../NHI0/AppleThunderboltHAL/AppleThunderboltNHIType3/IOThunderboltController/
   IOThunderboltPort/IOThunderboltSwitchType3/IOThunderboltIECSNub/AppleHPMIECS)
  Connection: Source, Status: APP → Unlocking... Failed → Trying to reset... OK →
  Unlocking... Failed → **Failed to unlock device (255)**.
- 로컬 ioreg: AppleHPM 은 Thunderbolt switch 아래 (RID 0/1), 로컬 USB-C 포트용 HPM controller
  node 는 없음. Intel T2 Mac 은 USB-C PD 를 T2 쪽이 관리 → Intel host 에서는 VDM 경로 불가.
- 결론: 이 Intel Mac 에서 원격 DFU(VDM)는 불가. Apple Silicon Mac + macvdmtool(dfu),
  또는 물리 DFU 키 조합 필요.

## 원격 DFU 추가 시도 (Intel T2 host)
- macvdmtool 변형: unlock 실패해도 DBMa 시도 → It still "Failed to enter DBMa mode (255)".
- RID1 controller + chip addr 1 선택 → "Connection: None" (그 포트엔 연결 없음).
- 커뮤니티: 2021 asahi-dev 로그에서도 MacBookAir8,1(T2) 에서 unlock/DBMa 실패 언급.
  restorekit 소스: host_can_trigger_dfu() = macOS && aarch64 (Apple Silicon 만).
  → Intel T2 host 에서 원격 DFU 는 공개 도구/커뮤니티 모두 불가.
- 현재 USB: 05ac 없음, libusb 전체 0 장치. /dev/cu.* 에 USB serial 없음.
- 남은 원격 방법: 하드웨어 VDM sender (AsahiLinux vdmtool on Arduino / USBHub3c 등) 또는
  Apple Silicon host.
